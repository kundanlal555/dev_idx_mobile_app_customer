import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:permission_handler/permission_handler.dart';

import '../AppUtils/app_export_file.dart';
import 'Controller/video_call_controller.dart';
import 'call_kit_handle.dart';
import 'caller_directory.dart';

class CallHelper {
  CallHelper._();

  // Outgoing CallKit session UUIDs keyed by otherUserId. Populated by
  // `startCall` the moment we report the outgoing session to CallKit (before
  // the server ACK arrives); consumed by `VideoCallController.onCallInitiated`
  // via `takePendingUuidFor(otherUserId)` once the real server `call_id` is
  // known so the controller can transition the plugin session from
  // `connecting` → `connected` via setCallConnected when Jitsi joins.
  //
  // A 10s auto-cleanup timer removes stale entries if the server ACK never
  // arrives (user cancelled, network dropped) — prevents unbounded growth
  // across repeated failed call attempts.
  static final Map<int, String> _pendingOutgoingUuids = {};
  static final Map<int, Timer> _pendingOutgoingUuidTimers = {};

  static String? takePendingUuidFor(int otherUserId) {
    _pendingOutgoingUuidTimers.remove(otherUserId)?.cancel();
    return _pendingOutgoingUuids.remove(otherUserId);
  }

  static Future<void> startCall({
    required BuildContext context,
    required int chatId,
    required int otherUserId,
    required String otherUserName,
    String? otherUserAvatar,
    bool audioOnly = false,
    int? chatGroupId,
    List<int>? groupUserIds,
  }) async {
    // Block only when a real call is active (not a blind 2s timer — that
    // allowed a second incoming while the first overlay was still visible,
    // or blocked a second outgoing right after the first ended).
    if (isCallInProgress) {
      debugPrint('📞 CallHelper.startCall: line busy');
      return;
    }

    // final hasMicPermission = await _ensureMicrophonePermission();
    // if (!hasMicPermission) return;

    // Report the outgoing call to CallKit so iOS logs it in Phone → Recents.
    // iOS only writes calls to Recents if they are reported via CallKit; the
    // plugin's startCall is the cleanest entry point for this.
    //
    // Scope: iOS-only and 1:1-only. CallKit can't represent outgoing group
    // calls cleanly (it would log it as a call to a single handle), so group
    // calls keep today's behaviour (socket + Jitsi only, no Recents entry).
    final isGroupCall =
        chatGroupId != null ||
        (groupUserIds != null && groupUserIds.isNotEmpty);
    if (Platform.isIOS && !isGroupCall) {
      // Pre-call UUID — the server-assigned call_id isn't available yet
      // (socket ACK pending). Uses a distinct prefix (`ffffffff-…`) so it
      // cannot collide with the `00000000-…` template used by the incoming
      // path in CallNotificationService._callIdToUuid.
      final preCallUuid =
          'ffffffff-0000-4000-8000-${DateTime.now().millisecondsSinceEpoch.toRadixString(16).padLeft(12, '0').substring(0, 12)}';

      // Overwrite any stale entry for this user (rapid re-calls) and start a
      // 10s auto-cleanup — if VideoCallController.onCallInitiated never
      // claims the UUID, we drop it rather than leak across repeated calls.
      _pendingOutgoingUuidTimers.remove(otherUserId)?.cancel();
      _pendingOutgoingUuids[otherUserId] = preCallUuid;
      _pendingOutgoingUuidTimers[otherUserId] = Timer(
        const Duration(seconds: 10),
        () {
          _pendingOutgoingUuidTimers.remove(otherUserId);
          if (_pendingOutgoingUuids.remove(otherUserId) != null) {
            debugPrint(
              '📞 CallHelper.startCall: pending outgoing UUID for '
              'otherUserId=$otherUserId expired after 10s — cleaned up',
            );
          }
        },
      );

      final safeName =
          otherUserName.trim().isEmpty ? 'Unknown' : otherUserName.trim();

      // Write this user's identity to UserDefaults so when the user later
      // taps the OUTGOING entry in iPhone Phone → Recents, the tap-back
      // enrichment in AppDelegate.continueUserActivity and Dart
      // `_handleRecentsStartCall` can resolve `otherUserId` → `otherUserName`.
      //
      // Without this, tap-back on outgoing calls shows "Unknown" on the
      // ringing overlay. The Recents row itself shows the name because iOS
      // preserves `localizedCallerName` in its own display cache at
      // call-placement time, but NSUserActivity does not round-trip display
      // names on tap — only CXHandle.value and isVideo are delivered.
      //
      // Safe to call repeatedly for the same user (last-write-wins). No-op
      // on non-iOS (CallerDirectory guards internally on Platform.isIOS).
      // Fire-and-forget via unawaited — zero latency impact on call startup.
      unawaited(
        CallerDirectory.registerUser(
          userId: otherUserId,
          name: safeName,
          chatId: chatId,
        ),
      );

      final params = CallKitParams(
        id: preCallUuid,
        nameCaller: safeName,
        appName: 'IDX Client',
        // Digits-only handle so Phone Recents accepts `phoneNumber` CallKit taps.
        handle: iosCallKitSyntheticHandleForUserId(otherUserId),
        normalHandle: 1,
        type: audioOnly ? 0 : 1,
        extra: {
          'call_id': '',
          'room_name': '',
          'caller_id': otherUserId.toString(),
          'caller_name': safeName,
          'call_type': audioOnly ? 'audio' : 'video',
          'chat_id': chatId.toString(),
        },
        ios: IOSParams(
          iconName: 'CallKitLogo',
          // Matches incoming path: phoneNumber so Phone Recents enables callback.
          handleType: 'number',
          supportsVideo: !audioOnly,
          maximumCallGroups: 1,
          maximumCallsPerCallGroup: 1,
          supportsDTMF: false,
          supportsHolding: true,
          supportsGrouping: false,
          supportsUngrouping: false,
          audioSessionMode: 'voiceChat',
          audioSessionActive: true,
          audioSessionPreferredSampleRate: 44100.0,
          audioSessionPreferredIOBufferDuration: 0.005,
          // Match incoming-path behaviour: AppDelegate owns the audio session.
          configureAudioSession: false,
        ),
      );

      debugPrint(
        '📞 CallHelper.startCall: outgoing CallKit session '
        'startCall(uuid=$preCallUuid, to=$otherUserId, name=$safeName)',
      );
      // Pre-arm AVAudioSession to .playback BEFORE the plugin reports
      // CXStartCallAction. iOS activates the session at whatever
      // category is current when CallKit fulfills the action — if
      // audioplayers' setAudioContext(.playback) in _playRingtone
      // races in after activation, the category change is rejected
      // silently and ringback gets muted by the silent switch. Running
      // via a native method channel guarantees the category is set
      // synchronously on the iOS side before the action fires.
      try {
        await const MethodChannel(
          'com.idxClient/audio',
        ).invokeMethod('setRingbackCategory');
      } catch (_) {
        // Non-fatal: the Dart-side audioplayers setAudioContext is
        // still attempted in _playRingtone — this is belt-and-braces.
      }
      // Fire-and-forget: the UUID is already stashed in
      // `_pendingOutgoingUuids` so `VideoCallController.onCallInitiated`
      // can claim it when the socket ACK arrives, regardless of when the
      // plugin finishes. Awaiting would introduce a real async gap here
      // and block the synchronous `controller.configureCall` / overlay
      // show below, which must run before the navigator is torn down.
      unawaited(
        FlutterCallkitIncoming.startCall(params).catchError((Object e) {
          debugPrint(
            '📞 CallHelper.startCall: outgoing CallKit session failed '
            '(non-fatal): $e',
          );
          // CallKit refused the request — drop the pending UUID so
          // VideoCallController doesn't try to flip a session that
          // doesn't exist. Call still proceeds end-to-end via socket +
          // Jitsi; it just won't appear in Phone Recents for this call.
          _pendingOutgoingUuidTimers.remove(otherUserId)?.cancel();
          _pendingOutgoingUuids.remove(otherUserId);
        }),
      );
    } else if (Platform.isIOS && isGroupCall) {
      debugPrint(
        '📞 CallHelper.startCall: outgoing CallKit session skipped '
        '(group call)',
      );
    }

    // Use global VideoCallController directly — no VideoCallPage needed.

    final controller = Provider.of<VideoCallController>(
      navigatorGlobalKey.currentState!.context,
      listen: false,
    );
    controller.configureCall(
      chatId: chatId,
      otherUserId: otherUserId,
      otherUserName: otherUserName,
      otherUserAvatar: otherUserAvatar,
      audioOnly: audioOnly,
      isIncoming: false,
      chatGroupId: chatGroupId,
      groupUserIds: groupUserIds,
    );
  }

  static Future<bool> _ensureMicrophonePermission() async {
    PermissionStatus status = await Permission.microphone.status;

    if (status.isGranted) {
      return true;
    }

    status = await Permission.microphone.request();

    if (status.isGranted) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      _showPermissionDeniedDialog("Microphone");
      return false;
    }

    if (status.isDenied) {
      _showPermissionMessageDialog("Microphone");
      return false;
    }

    return false;
  }

  static void _showPermissionMessageDialog(String permission) {
    final ctx = navigatorGlobalKey.currentState?.context;
    if (ctx == null) return;

    showDialog(
      context: ctx,
      builder:
          (_) => AlertDialog(
            title: Text("$permission Permission Required"),
            content: Text("Please allow $permission access to make calls."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  static void _showPermissionDeniedDialog(String permission) {
    final ctx = navigatorGlobalKey.currentState?.context;
    if (ctx == null) return;

    showDialog(
      context: ctx,
      builder:
          (_) => AlertDialog(
            title: Text("$permission Permission Required"),
            content: Text(
              "Please allow $permission access to make calls. Go to Settings to enable it.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await openAppSettings();
                },
                child: const Text("Open Settings"),
              ),
            ],
          ),
    );
  }

  static void resetCallState() {}

  /// True while ringing, connecting, in Jitsi, or waiting for remote.
  static bool get isCallInProgress {
    final ctx = navigatorGlobalKey.currentState?.context;
    if (ctx == null) return false;
    try {
      final c = Provider.of<VideoCallController>(ctx, listen: false);
      debugPrint("CallHelper STATUS ${c.status}");
      return c.status == CallStatus.ringing ||
          c.status == CallStatus.connecting ||
          c.status == CallStatus.inCall ||
          c.status == CallStatus.waitingForRemote;
    } catch (_) {
      return false;
    }
  }
}

// class CallHelper {
//   CallHelper._();
//
//   static bool _isCallInProgress = false;
//
//   /// Start an outgoing call via socket
//   /// Prevents rapid clicks — only one call can be initiated at a time
//   /// Start a 1-to-1 or group call
//   static void startCall({
//     required BuildContext context,
//     required int chatId,
//     required int otherUserId,
//     required String otherUserName,
//     String? otherUserAvatar,
//     bool audioOnly = false,
//     int? chatGroupId,
//     List<int>? groupUserIds,
//   }) {
//     if (_isCallInProgress) return;
//     _isCallInProgress = true;
//     Future.delayed(const Duration(seconds: 2), () => _isCallInProgress = false);
//
//     navigatorGlobalKey.currentState?.pushNamed(
//       videoCallRoute,
//       arguments: {
//         "chatId": chatId,
//         "otherUserId": otherUserId,
//         "otherUserName": otherUserName,
//         "otherUserAvatar": otherUserAvatar,
//         "audioOnly": audioOnly,
//         "isIncoming": false,
//         "chatGroupId": chatGroupId,
//         "groupUserIds": groupUserIds,
//         "backButton":true
//       },
//     );
//   }
//
//   /// Reset call state — call when call screen is disposed
//   static void resetCallState() {
//     _isCallInProgress = false;
//   }
//
//   /// Check if a call is in progress
//   static bool get isCallInProgress => _isCallInProgress;
//
//   /// Show incoming call screen (called from ChatListeners.onCallIncoming)
//   static void showIncomingCall({required IncomingCallData callData}) {
//     final ctx = navigatorGlobalKey.currentContext;
//     if (ctx == null) return;
//
//     Navigator.pushNamed(
//       ctx,
//       videoCallRoute,
//       arguments: {
//         "otherUserId": callData.caller.id,
//         "otherUserName": callData.caller.fullName,
//         "chatId": callData.chatId,
//         "audioOnly": callData.callType == "audio"?true:false,
//         "isIncoming": true,
//         "callId": callData.callId,
//         "roomName": callData.roomName,
//         "backButton":true
//       },
//     );
//   }
//
//   static void _showPermissionDeniedDialog(String permission) {
//     final ctx = navigatorGlobalKey.currentState?.context;
//     if (ctx == null) return;
//     showDialog(
//       context: ctx,
//       builder: (_) => AlertDialog(
//         title: Text("$permission Permission Required"),
//         content: Text(
//           "Please allow $permission access to make calls. Go to Settings to enable it.",
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text("Cancel"),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(ctx);
//               openAppSettings();
//             },
//             child: const Text("Open Settings"),
//           ),
//         ],
//       ),
//     );
//   }
//
// }
