import 'dart:async';
import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import '../../AppUtils/app_export_file.dart';
import '../../Model/callModel.dart' show CallInitiateResponse, IncomingCallData;
import '../../SocketService/socket_service.dart';
import '../../call_notification_service.dart';
import '../call_helper.dart';
import '../calling_overlay.dart';
import '../jitsi_service.dart';

/// Call state machine:
///   idle → ringing → connecting → waitingForRemote → inCall → ended
///                                                         ↘ error
///
/// - `connecting`       : we are mid-join to the Jitsi conference.
/// - `waitingForRemote` : local `conferenceJoined` fired — WE are in the room,
///                        but the other party has not joined yet.
/// - `inCall`           : first remote `participantJoined` received — the
///                        call is truly connected end-to-end.
///
/// [CallingOverlay] covers the ring / connect phase for both **incoming** and
/// **outgoing** calls. It is dismissed on `inCall` (remote joined), end,
/// missed, or `idle` / `error` after teardown.
enum CallStatus {
  idle,
  ringing,
  connecting,
  inCall,
  waitingForRemote,
  ended,
  error,
}

class VideoCallController extends ChangeNotifier {
  int? chatId;
  int? otherUserId;
  String? otherUserName;
  String? otherUserAvatar;
  bool? audioOnly;
  bool? isIncoming;
  int? chatGroupId;
  List<int>? groupUserIds;

  CallStatus _status = CallStatus.idle;

  CallStatus get status => _status;

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  int? _callId;

  int? get callId => _callId;

  String? _roomName;
  String? _jwt;
  String? _meetingUrl;

  bool get _isGroupCall => chatGroupId != null;
  bool _handlersRegistered = false;
  bool backButton = true;

  // UUID of the outgoing CallKit session created by CallHelper.startCall on
  // iOS (1:1 outgoing calls only). Claimed from CallHelper._pendingOutgoingUuids
  // when onCallInitiated fires with the server-assigned call_id, then used in
  // _onRemoteJoined to transition the plugin session from `connecting` →
  // `connected` so Phone → Recents logs a non-zero call duration.
  String? _outgoingCallKitUuid;

  /// Prevents duplicate `_joinJitsiRoom` from repeated `call:accept_success`.
  int? _acceptSuccessJoinStartedForCallId;

  // --- Ringtone (outgoing ringing) ---
  final AudioPlayer _ringtonePlayer = AudioPlayer();
  bool _isRinging = false;
  Timer? _ringTimer;
  Timer? _ringLoopTimer;

  // Remote-join timeout removed. The call now waits indefinitely for the
  // other party after local conferenceJoined — end signals come from the
  // server (call:ended), Jitsi (participantLeft / conferenceTerminated),
  // or the user (End button).
  void reset() {
    _status = CallStatus.idle;
  }

  void startRinging() {
    if (_isRinging) return;

    _isRinging = true;
    debugPrint('📞 Ring start');

    _playRingtone();

    // Auto stop after 60s — matches typical cellular ringback duration.
    // The previous 40s cap cut the caller off before most backend/callee
    // missed-call timers, so the caller heard silence while the callee
    // invitation was still valid on the other end.
    // Future.delayed(const Duration(seconds: 40), () {
    //   if (_isRinging) {
    //     debugPrint('📞 Ring timeout 60s');
    //     _stopRinging();
    //   }
    // });
    notifyListeners();
  }

  Future<void> _playRingtone() async {
    // iOS ringback goes through the native `playRingback` method channel
    // (AppDelegate owns an AVAudioPlayer with `.playback` category
    // directly). This avoids the audioplayers↔CallKit session race —
    // audioplayers' setCategory on an already-active session can fail
    // silently, leaving the ringback muted or never playing. Native path
    // uses the same `phone_to_phone.caf` file that CallKit plays for
    // incoming rings, so behavior is consistent across both directions.
    if (Platform.isIOS) {
      try {
        await const MethodChannel(
          'com.idxClient/audio',
        ).invokeMethod('playRingback');
      } catch (e) {
        debugPrint('📞 Ring error (native): $e');
      }
      return;
    }

    try {
      // Android path — audioplayers is reliable here; no session race.
      await _ringtonePlayer.setAudioContext(
        AudioContext(
          android: AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.notificationRingtone,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
        ),
      );
      await _ringtonePlayer.setSourceAsset('phone_to_phone.mp3');
      await _ringtonePlayer.setReleaseMode(ReleaseMode.loop);
      await _ringtonePlayer.setVolume(1.0);
      await _ringtonePlayer.resume();
    } catch (e) {
      debugPrint('📞 Ring error: $e');
    }
  }

  void _stopRinging() {
    if (!_isRinging) return;
    _isRinging = false;
    _ringLoopTimer?.cancel();
    _ringLoopTimer = null;
    _ringTimer?.cancel();
    _ringTimer = null;
    debugPrint('📞 Ring stop');

    if (Platform.isIOS) {
      // Native stop — matches the native playRingback path.
      const MethodChannel('com.idxClient/audio')
          .invokeMethod('stopRingback')
          .catchError((e) => debugPrint('📞 stopRingback error: $e'));
      return;
    }

    try {
      _ringtonePlayer.stop();
    } catch (_) {}
  }

  //
  // VideoCallController({
  //   this.chatId,
  //   this.otherUserId,
  //   required this.otherUserName,
  //   this.otherUserAvatar,
  //   this.audioOnly = false,
  //   this.isIncoming = false,
  //   this.chatGroupId,
  //   this.groupUserIds,
  //   required this.backButton,
  //   int? callId,
  //   String? roomName,
  //   String? jwt,
  //   String? meetingUrl,
  // }) : _callId = callId,
  //      _roomName = roomName,
  //      _jwt = jwt,
  //      _meetingUrl = meetingUrl {
  //   _registerGlobalCallHandlers();
  //   debugPrint(
  //     '📞 VideoCallController created: isIncoming=$isIncoming, callId=$_callId, room=$_roomName, jwt=${_jwt != null}, meetingUrl=$_meetingUrl',
  //   );
  // }
  //
  // VideoCallController.global()
  //     : chatId = null,
  //       otherUserId = null,
  //       otherUserName = '',
  //       otherUserAvatar = null,
  //       audioOnly = false,
  //       isIncoming = false,
  //       chatGroupId = null,
  //       groupUserIds = null,
  //       backButton = true,
  //       _callId = null,
  //       _roomName = null,
  //       _jwt = null,
  //       _meetingUrl = null {
  //
  // }

  void configureCall({
    int? chatId,
    int? otherUserId,
    required String otherUserName,
    String? otherUserAvatar,
    bool audioOnly = false,
    bool isIncoming = false,
    int? chatGroupId,
    List<int>? groupUserIds,
    bool backButton = true,
    int? callId,
    String? roomName,
    String? jwt,
    String? meetingUrl,
  }) {
    // Reset any stale state from previous call
    debugPrint(
      '📞 configureCall: resetting. JitsiService.isInCall=${JitsiService().isInCall}, _joinAttempted=$_joinAttempted, _status=$_status',
    );
    _resetCallState(endCallKit: false, resetSuppressDecline: false);

    // Force-reset Jitsi state UNCONDITIONALLY.
    //
    // The previous guard (`if (!isInCall) reset()`) had a silent failure mode:
    // if `conferenceTerminated` never fired on call #1 (e.g. the Jitsi SDK
    // dropped it, the app backgrounded mid-terminate, or the network flapped),
    // `_isInCall` stayed `true`. The guard then SKIPPED reset on call #2,
    // leaving stale callbacks registered — and `_joinJitsiRoom` further down
    // has `if (_isInCall) return;` which silently aborts call #2's join,
    // producing the "2nd call auto-disconnects" symptom.
    //
    // `reset()` clears `_isInCall`, the `_remoteParticipants` set, and nulls
    // all callbacks. `_joinJitsiRoom` re-registers fresh callbacks before
    // calling `joinMeeting`, so this is always safe to invoke at the start
    // of a new call configuration.
    JitsiService().reset();

    this.chatId = chatId;
    this.otherUserId = otherUserId;
    this.otherUserName = otherUserName;
    this.otherUserAvatar = otherUserAvatar;
    this.audioOnly = audioOnly;
    this.isIncoming = isIncoming;
    this.chatGroupId = chatGroupId;
    this.groupUserIds = groupUserIds;
    this.backButton = backButton;
    _callId = callId;
    _roomName = roomName;
    _jwt = jwt;
    _meetingUrl = meetingUrl;

    _registerGlobalCallHandlers();

    debugPrint(
      '📞 configureCall: isIncoming=$isIncoming, callId=$callId, '
      'room=$roomName, jwt=${jwt != null}, otherUser=$otherUserName',
    );
    if (isIncoming) {
      _status = CallStatus.connecting;
      notifyListeners();
      // On iOS, skip Flutter overlay if VoIP/CallKit is already the UI — otherwise
      // the overlay can appear on top after a touch when deferred work runs.
      final avatar = otherUserAvatar ?? "";
      final incomingCallId = _callId;
      unawaited(
        _showIncomingOverlayUnlessNativeCallKit(avatar, incomingCallId),
      );
      acceptCall();
    } else {
      _status = CallStatus.ringing;
      notifyListeners();
      CallingOverlay.show(otherUserAvatar ?? "");
      initiateCall();
    }
  }

  void setStatus(CallStatus value) {
    _status = value;
    notifyListeners();
  }

  /// Foreground socket `call:incoming` — show [CallingOverlay] while ringing.
  /// Accept still goes through [configureCall], which moves to [connecting].
  void stageIncomingRingingFromSocket(IncomingCallData data) {
    debugPrint('📞 AR D -4 stageIncomingRingingFromSocket');
    if (JitsiService().isInCall) return;
    debugPrint('📞 AR D -5 stageIncomingRingingFromSocket');
    if (_status == CallStatus.inCall ||
        _status == CallStatus.waitingForRemote ||
        _status == CallStatus.connecting) {
      return;
    }
    debugPrint('📞 AR D -6 stageIncomingRingingFromSocket');
    if (_status == CallStatus.ringing && _callId == data.callId) {
      return;
    }
    debugPrint('📞 AR D -7 stageIncomingRingingFromSocket');
    unawaited(_stageIncomingRingingFromSocketAfterNativeCheck(data));
  }

  Future<void> _stageIncomingRingingFromSocketAfterNativeCheck(
    IncomingCallData data,
  ) async {
    if (await CallNotificationService.shouldSkipCallingOverlayForActiveNativeCall(
      data.callId,
    )) {
      debugPrint(
        '📞 stageIncoming: skip CallingOverlay (native CallKit/VoIP for this call)',
      );
      return;
    }
    otherUserId = data.caller.id;
    otherUserName = data.caller.fullName;
    otherUserAvatar =
        data.caller.otherUserAvatar.isNotEmpty
            ? data.caller.otherUserAvatar
            : null;
    _callId = data.callId;
    _roomName = data.roomName;
    audioOnly = data.callType == 'audio';
    isIncoming = true;
    chatId = data.chatId;
    chatGroupId = data.isGroup ? data.chatGroupId : null;
    _status = CallStatus.ringing;
    notifyListeners();

    CallingOverlay.show(otherUserAvatar ?? "");
  }

  Future<void> _showIncomingOverlayUnlessNativeCallKit(
    String avatar,
    int? callId,
  ) async {
    if (callId != null &&
        callId > 0 &&
        await CallNotificationService.shouldSkipCallingOverlayForActiveNativeCall(
          callId,
        )) {
      debugPrint(
        '📞 configureCall: skip CallingOverlay (CallKit/VoIP already on screen)',
      );
      return;
    }
    CallingOverlay.show(avatar);
  }

  /// After `call:ended` while we were only in ringing preview (no Jitsi).
  void clearStagedRingingIfNeeded() {
    if (_status == CallStatus.ringing) {
      _resetCallState();
    }
  }

  void Function(dynamic)? _prevOnCallIncoming;
  void Function(dynamic)? _prevOnCallAcceptSuccess;
  void Function(dynamic)? _prevOnCallEnded;
  void Function(dynamic)? _prevOnCallDeclined;

  void _registerGlobalCallHandlers() {
    final s = SocketService.instance;

    // Only save previous handlers on the FIRST call.
    // On subsequent calls, _prev already holds main.dart's handlers.
    // Saving again would store the controller's OWN handlers as "previous",
    // causing infinite recursion in onCallIncoming → _prevOnCallIncoming.
    if (!_handlersRegistered) {
      _prevOnCallIncoming = s.onGlobalCallIncoming;
      _prevOnCallAcceptSuccess = s.onGlobalCallAcceptSuccess;
      _prevOnCallEnded = s.onGlobalCallEnded;
      _prevOnCallDeclined = s.onGlobalCallDeclined;
      _handlersRegistered = true;
    }

    // Ensure we receive call events even if the socket connects later.
    // Lock-screen accept can run before `socket` is non-null, so direct
    // `socket?.on(...)` listeners may never attach.
    s.onGlobalCallAcceptSuccess = onCallAcceptSuccess;
    s.onGlobalCallEnded = onCallEnded;
    s.onGlobalCallDeclined = onCallDeclined;
  }

  // ===== OUTGOING =====

  void initiateCall() {
    debugPrint(
      '📞 initiateCall: otherUserId=$otherUserId, audioOnly=$audioOnly',
    );

    if (otherUserId == null) {
      _status = CallStatus.error;
      _errorMessage = "No user to call";
      notifyListeners();
      return;
    }

    // Check socket connection before initiating
    if (!SocketService.instance.isConnected) {
      debugPrint('📞 initiateCall: socket not connected, retrying...');
      _status = CallStatus.connecting;
      notifyListeners();

      // Wait for socket to connect, then retry
      Future.delayed(const Duration(seconds: 3), () {
        if (SocketService.instance.isConnected) {
          _status = CallStatus.ringing;
          _doInitiateCall();
        } else {
          debugPrint('📞 initiateCall: socket still not connected after 3s');
          _status = CallStatus.error;
          _errorMessage = "No connection — please check your internet";
          _resetCallState();
          notifyListeners();
        }
      });
      return;
    }

    _status = CallStatus.ringing;
    notifyListeners();
    _doInitiateCall();
  }

  void _doInitiateCall() {
    // Direct socket listeners as backup
    SocketService.instance.socket?.on(
      'call:initiated',
      _handleCallInitiatedDirect,
    );
    SocketService.instance.socket?.on(
      'call:accepted',
      _handleCallAcceptedDirect,
    );
    SocketService.instance.socket?.on(
      'call:declined',
      _handleCallDeclinedDirect,
    );

    final userIds = groupUserIds ?? [otherUserId!];

    SocketService.instance.callInitiate(
      userIds: userIds,
      callType: audioOnly ?? false ? "audio" : "video",
      chatGroupId: chatGroupId,
    );
  }

  //   // Timeout: if call:initiated never arrives, show error
  //   Future.delayed(const Duration(seconds: 10), () {
  //     if (_status == CallStatus.ringing && _callId == null) {
  //       debugPrint('📞 initiateCall: 10s timeout — no response from server');
  //       _status = CallStatus.error;
  //       _errorMessage = "Call failed — server not responding";
  //       _resetCallState();
  //       notifyListeners();
  //     }
  //   });
  // }

  void _handleCallInitiatedDirect(dynamic data) {
    debugPrint('📞 _handleCallInitiatedDirect (backup): $data');
    SocketService.instance.socket?.off(
      'call:initiated',
      _handleCallInitiatedDirect,
    );

    // Accept call:initiated in ringing OR connecting (accepted before initiated)
    if (_status == CallStatus.ringing || _status == CallStatus.connecting) {
      onCallInitiated(data);
    }
  }

  void _handleCallAcceptedDirect(dynamic data) {
    debugPrint('📞 _handleCallAcceptedDirect (backup): $data');
    SocketService.instance.socket?.off(
      'call:accepted',
      _handleCallAcceptedDirect,
    );
    if (_status == CallStatus.ringing || _status == CallStatus.connecting) {
      onCallAccepted(data);
    }
  }

  void _handleAcceptSuccessDirect(dynamic data) {
    debugPrint('📞 _handleAcceptSuccessDirect (backup): $data');
    SocketService.instance.socket?.off(
      'call:accept_success',
      _handleAcceptSuccessDirect,
    );
    if (_status == CallStatus.connecting) {
      onCallAcceptSuccess(data);
    }
  }

  // ===== INCOMING =====

  void acceptCall() {
    if (_callId == null) {
      debugPrint('📞 acceptCall: ERROR - callId is null');
      return;
    }

    debugPrint(
      '📞 acceptCall: callId=$_callId, room=$_roomName, jwt=${_jwt != null}, meetingUrl=$_meetingUrl',
    );

    _status = CallStatus.connecting;
    notifyListeners();

    _doAcceptCall();
  }

  void _doAcceptCall() {
    // Direct socket listener as backup
    SocketService.instance.socket?.on(
      'call:accept_success',
      _handleAcceptSuccessDirect,
    );

    SocketService.instance.callAccept(callId: _callId!);

    //
    // // Timeout: if accept_success never arrives, show error
    // Future.delayed(const Duration(seconds: 8), () {
    //   if (_status == CallStatus.connecting && !_joinAttempted) {
    //     debugPrint('📞 acceptCall: 8s timeout — no accept_success');
    //     // Try joining with existing data as fallback
    //     if (_roomName != null && _roomName!.isNotEmpty) {
    //
    //     } else {
    //       _status = CallStatus.error;
    //       _errorMessage = "Failed to connect call";
    //       _resetCallState();
    //       notifyListeners();
    //     }
    //   }
    // });
  }

  void declineCall() {
    debugPrint('📞 declineCall: callId=$_callId');
    if (_callId != null) {
      SocketService.instance.callDecline(callId: _callId!);
    }
    _status = CallStatus.ended;
    _resetCallState();
    notifyListeners();
  }

  void leaveCall() {
    debugPrint('📞 leaveCall: callId=$_callId, status=$_status');
    if (_callId != null) {
      SocketService.instance.callEnd(callId: _callId!);
    } else {
      // callId not yet received (user cancelled before call:initiated arrived)
      // Register a ONE-SHOT listener directly on the socket that survives dispose
      _registerLateCancelOnSocket();
    }
    JitsiService().hangUp();
    _status = CallStatus.ended;
    _resetCallState();
    notifyListeners();
  }

  /// Register a self-cleaning socket listener that ends the call
  /// as soon as call:initiated arrives. This lives on the raw socket
  /// so it works even after the controller is disposed.
  static void _registerLateCancelOnSocket() {
    void handler(dynamic data) {
      SocketService.instance.socket?.off('call:initiated', handler);
      try {
        Map<String, dynamic>? json;
        if (data is Map<String, dynamic>)
          json = data;
        else if (data is Map)
          json = Map<String, dynamic>.from(data);
        else if (data is List && data.isNotEmpty && data.first is Map) {
          json = Map<String, dynamic>.from(data.first);
        }
        if (json != null) {
          final callId = json['call_id'];
          if (callId != null) {
            final id =
                callId is int ? callId : int.tryParse(callId.toString()) ?? 0;
            debugPrint('📞 Late cancel: ending call $id');
            SocketService.instance.callEnd(callId: id);
          }
        }
      } catch (_) {}
    }

    SocketService.instance.socket?.on('call:initiated', handler);
    // Auto-cleanup after 10 seconds if call:initiated never arrives
  }

  // ===== JITSI =====

  bool _joinAttempted = false;

  /// Called when the first remote participant joins the Jitsi conference.
  /// Single transition into [CallStatus.inCall] — the call is now connected
  /// end-to-end. The CallKit "connected" flip happens here (for outgoing),
  /// so the caller's CallKit UI doesn't prematurely claim connectedness
  /// while  we're alone in an empty room.
  void _onRemoteJoined() async {
    CallingOverlay.dismiss();

    if (_callId != null && isIncoming != true) {
      await CallNotificationService.setOutgoingCallConnected(_callId!);
      await CallNotificationService.hideCallkitIncoming(_callId!);
    }

    // Flip the plugin's outgoing CallKit session from `connecting` →
    // `connected` so iOS computes a non-zero duration for Phone Recents.
    // Only applies to 1:1 outgoing iOS calls where CallHelper.startCall
    // successfully created a session — guarded by _outgoingCallKitUuid.
    if (Platform.isIOS && _outgoingCallKitUuid != null) {
      try {
        FlutterCallkitIncoming.setCallConnected(_outgoingCallKitUuid!);
        debugPrint(
          '📞 VideoCallController: outgoing CallKit '
          'setCallConnected($_outgoingCallKitUuid)',
        );
      } catch (e) {
        debugPrint(
          '📞 VideoCallController: outgoing CallKit setCallConnected '
          'failed (non-fatal): $e',
        );
      }
    }

    _status = CallStatus.inCall;
    notifyListeners();
  }

  void _joinJitsiRoom({
    String? roomNameOverride,
    String? jwtOverride,
    String? meetingUrlOverride,
  }) {
    final roomToJoin = (roomNameOverride ?? _roomName) ?? '';
    if (roomToJoin.isEmpty) {
      debugPrint('📞 _joinJitsiRoom: ERROR - roomName is empty');
      return;
    }

    if (_joinAttempted || JitsiService().isInCall) {
      debugPrint('📞 _joinJitsiRoom: already joining/in call, skipping');
      return;
    }
    // If the call already ended/reset, don't try to join.
    if (_status == CallStatus.ended || _status == CallStatus.idle) {
      debugPrint(
        '📞 _joinJitsiRoom: call not active (status=$_status), skipping',
      );
      return;
    }
    _joinAttempted = true;

    try {
      final user = PrefUtils().getUserModel();
      final displayName =
          "${user?.profile?.firstName ?? ''} ${user?.profile?.lastName ?? ''}"
              .trim();

      debugPrint(
        '📞 _joinJitsiRoom: room=$roomToJoin, server=${meetingUrlOverride ?? _meetingUrl}, jwt=${(jwtOverride ?? _jwt) != null ? "present(${(jwtOverride ?? _jwt)!.length})" : "null"}, displayName=$displayName',
      );

      JitsiService().onCallJoined = (_) async {
        resetRingtop();
        // We locally joined the Jitsi conference. But the remote may not be
        // in the room yet — DO NOT transition to inCall here. Wait for
        // participantJoined (via onRemoteJoined). That's the true
        // "call is connected end-to-end" signal.
        debugPrint('📞 Jitsi: conferenceJoined → waitingForRemote');

        // If the remote somehow joined before us (race), skip straight to inCall.
        if (JitsiService().hasRemoteParticipant) {
          debugPrint('📞 Remote already present at local join → inCall');
          _onRemoteJoined();
          return;
        }

        final ctx = navigatorGlobalKey.currentContext;
        if (ctx == null) return;
        try {
          final c = Provider.of<VideoCallController>(ctx, listen: false);
          c.reset();
          c.clearStagedRingingIfNeeded();
        } catch (_) {}

        notifyListeners();
      };

      JitsiService().onRemoteJoined = (participantId) async {
        debugPrint('📞 Jitsi: onRemoteJoined($participantId) → inCall');
        _onRemoteJoined();
      };

      JitsiService().onRemoteLeft = (participantId) {
        // Remote hung up. Tear down defensively — socket `call:ended`
        // usually arrives alongside; this is the backup path via Jitsi.
        debugPrint('📞 Jitsi: onRemoteLeft($participantId)');
        if (_callId != null) {
          SocketService.instance.callEnd(callId: _callId!);
        }
      };

      JitsiService().onCallEnded = (_) {
        debugPrint('📞 Jitsi: conferenceTerminated');
        if (_callId != null) {
          SocketService.instance.callEnd(callId: _callId!);
        }
        _status = CallStatus.ended;
        _resetCallState();
        notifyListeners();
      };

      JitsiService().joinMeeting(
        roomName: roomToJoin,
        displayName: displayName,
        email: user?.profile?.email,
        avatarUrl: user?.profile?.imageFile?.fileUrl,
        jwt: jwtOverride ?? _jwt,
        meetingUrl: meetingUrlOverride ?? _meetingUrl,
        audioOnly: audioOnly ?? false,
      );
    } catch (e) {
      debugPrint('📞 _joinJitsiRoom: CRASH - $e');
      _status = CallStatus.error;
      _errorMessage = "Failed to join call: $e";
      notifyListeners();
    }
    // Pop VideoCallPage — Jitsi native UI is now on screen.
    final navigator = navigatorGlobalKey.currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  void onCallInitiated(dynamic data) {
    debugPrint('📞 onCallInitiated: isIncoming=$isIncoming, data=$data');
    if (isIncoming!) return;

    try {
      final json = _parseSocketData(data);
      if (json == null) return;

      final response = CallInitiateResponse.fromJson(json);
      _callId = response.callId;
      _roomName = response.roomName;
      _jwt = response.jwt;
      _meetingUrl = response.meetingUrl;

      // Claim the pre-call CallKit UUID that CallHelper.startCall stashed
      // for this outgoing 1:1 call. The plugin session was created before
      // the server ACK arrived; now that we have the real call_id we can
      // later flip the session to `connected` when Jitsi joins. Null is
      // fine — means no outgoing CallKit session exists (group call,
      // non-iOS, or plugin refused the request).
      if (Platform.isIOS && !isIncoming!) {
        _outgoingCallKitUuid = CallHelper.takePendingUuidFor(otherUserId ?? 0);
        debugPrint(
          '📞 VideoCallController: outgoing CallKit '
          'uuid=$_outgoingCallKitUuid for callId=$_callId',
        );
      }

      debugPrint(
        '📞 onCallInitiated: saved room=${response.roomName}, calleeAccepted=$_calleeAccepted',
      );
      printLog("_calleeAccepted", _calleeAccepted.toString());
      // If callee already accepted before we got room details, connect now
      if (_calleeAccepted) {
        _status = CallStatus.connecting;
        notifyListeners();
        // // Join ASAP with captured state (post-frame can run after resets)
        // final room = _roomName;
        // final jwt = _jwt;
        // final url = _meetingUrl;
        // Future.microtask(() => _joinJitsiRoom(
        //       roomNameOverride: room,
        //       jwtOverride: jwt,
        //       meetingUrlOverride: url,
        //     ));
      }
      // Otherwise stay on ringing — wait for onCallAccepted
    } catch (e) {
      debugPrint('📞 onCallInitiated: ERROR - $e');
      _status = CallStatus.error;
      _errorMessage = "Failed to connect call";
      notifyListeners();
    }
  }

  @override
  void onCallAcceptSuccess(dynamic data) {
    debugPrint('📞 onCallAcceptSuccess: data=$data');

    try {
      final json = _parseSocketData(data);
      if (json == null) return;

      final response = CallInitiateResponse.fromJson(json);
      _callId = response.callId != 0 ? response.callId : _callId;
      _roomName = response.roomName.isNotEmpty ? response.roomName : _roomName;
      _jwt = response.jwt ?? _jwt;
      _meetingUrl = response.meetingUrl ?? _meetingUrl;

      if (_callId != null && _callId! > 0) {
        if (_acceptSuccessJoinStartedForCallId == _callId) {
          debugPrint(
            '📞 onCallAcceptSuccess: duplicate join for callId=$_callId, skip',
          );
          return;
        }
        _acceptSuccessJoinStartedForCallId = _callId;
      }

      debugPrint(
        '📞 onCallAcceptSuccess: parsed room=$_roomName, jwt=${_jwt != null}, meetingUrl=$_meetingUrl',
      );

      if (_status == CallStatus.ringing || _status == CallStatus.idle) {
        _status = CallStatus.connecting;
        notifyListeners();
      }

      // Join ASAP with captured values (post-frame can run after resets/end events)
      final room = _roomName;
      final jwt = _jwt;
      final url = _meetingUrl;
      Future.microtask(
        () => _joinJitsiRoom(
          roomNameOverride: room,
          jwtOverride: jwt,
          meetingUrlOverride: url,
        ),
      );
    } catch (e) {
      debugPrint('📞 onCallAcceptSuccess: ERROR - $e');
    }
  }

  bool _calleeAccepted = false;

  @override
  void onCallAccepted(dynamic data) {
    debugPrint('📞 onCallAccepted (remote user accepted): $data');
    _calleeAccepted = true;

    // Always move to connecting
    _status = CallStatus.connecting;
    notifyListeners();
    // Callee answered — connect to Jitsi if room details are ready
    if (_roomName != null && _roomName!.isNotEmpty) {
      _stopRinging();
      WidgetsBinding.instance.addPostFrameCallback((_) => _joinJitsiRoom());
    } else {
      debugPrint(
        '📞 onCallAccepted: room not ready yet, will connect when call:initiated arrives',
      );
    }
    notifyListeners();
  }

  @override
  void onCallDeclined(dynamic data) {
    debugPrint('📞 onCallDeclined: $data');

    // Group call: one person declining should NOT end the call
    if (_isGroupCall) {
      debugPrint('📞 Group call: one participant declined, continuing...');
      return;
    }

    // 1-to-1 call: show "Call declined" and close
    JitsiService().hangUp();
    CallingOverlay.dismiss();
    _errorMessage = "Call declined";
    _status = CallStatus.error;
    notifyListeners();
    Future.delayed(const Duration(seconds: 2), () {
      _status = CallStatus.ended;
      _resetCallState();
      notifyListeners();
    });
  }

  @override
  void onCallEnded(dynamic data) {
    if (_status == CallStatus.ended || _status == CallStatus.idle) {
      debugPrint(
        '📞 onCallEnded: already idle/ended, ignoring duplicate event',
      );
      return;
    }
    // Parse reason from server: "ended", "declined", "no_answer", "cancelled"
    String reason = "ended";
    int duration = 0;
    try {
      final json = _parseSocketData(data);
      if (json != null) {
        reason = json['reason']?.toString() ?? 'ended';
        duration = int.tryParse(json['duration']?.toString() ?? '0') ?? 0;
      }
    } catch (_) {}

    // Group call: ignore individual "declined" / "no_answer" — only end on full "ended" / "cancelled"
    if (_isGroupCall && (reason == 'declined' || reason == 'no_answer')) {
      debugPrint('📞 Group call: participant $reason, continuing...');
      return;
    }

    JitsiService().hangUp();
    CallNotificationService.endAllCalls(suppressDecline: true);
    CallingOverlay.dismiss();
    switch (reason) {
      case 'no_answer':
        _errorMessage = "No answer";
        _status = CallStatus.error;
        notifyListeners();
        Future.delayed(const Duration(seconds: 2), () {
          _status = CallStatus.ended;
          _resetCallState();
          notifyListeners();
        });
        break;
      case 'cancelled':
        _status = CallStatus.ended;
        _resetCallState();
        notifyListeners();
        break;
      case 'declined':
        _errorMessage = "Call declined";
        _status = CallStatus.error;
        notifyListeners();
        Future.delayed(const Duration(seconds: 2), () {
          _status = CallStatus.ended;
          _resetCallState();
          notifyListeners();
        });
        break;
      default:
        _status = CallStatus.ended;
        _resetCallState();
        notifyListeners();
    }
  }

  @override
  void onCallMissed(dynamic data) {
    debugPrint('📞 onCallMissed: $data');
    CallingOverlay.dismiss();
    _errorMessage = "No answer";
    _status = CallStatus.error;
    notifyListeners();
    Future.delayed(const Duration(seconds: 2), () {
      _status = CallStatus.ended;
      _resetCallState();
      notifyListeners();
    });
  }

  @override
  void onCallParticipantLeft(dynamic data) {
    debugPrint('📞 onCallParticipantLeft: $data');
    try {
      final json = _parseSocketData(data);
      if (json != null) {
        final userId = json['user_id'];
        debugPrint('📞 Participant left: userId=$userId');

        // If the other user in a 1-to-1 call left, end the call
        if (otherUserId != null &&
            userId?.toString() == otherUserId.toString()) {
          debugPrint('📞 Other user left — ending call');
          JitsiService().hangUp();
          _status = CallStatus.ended;
          _resetCallState();
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  void onCallParticipantAdded(dynamic data) {
    debugPrint('📞 onCallParticipantAdded: $data');
    try {
      final json = _parseSocketData(data);
      if (json != null) {
        final addedUserIds = json['added_user_ids'];
        final addedBy = json['added_by'];
        debugPrint('📞 Participants added: $addedUserIds by $addedBy');
      }
    } catch (_) {}
  }

  // @override
  // void onCallIncoming(dynamic data) {
  //   // Not in a call — forward to main.dart's handler to show CallKit notification
  //   if (_status == CallStatus.idle || _status == CallStatus.ended) {
  //     debugPrint(
  //       '📞 onCallIncoming: not in a call, forwarding to main.dart handler',
  //     );
  //     _prevOnCallIncoming?.call(data);
  //     return;
  //   }

  //   debugPrint('📞 onCallIncoming: busy, auto-declining');
  //   try {
  //     final json = _parseSocketData(data);
  //     if (json != null) {
  //       final incomingCallId = json['call_id'];
  //       if (incomingCallId != null) {
  //         final id =
  //             incomingCallId is int
  //                 ? incomingCallId
  //                 : int.tryParse(incomingCallId.toString()) ?? 0;
  //         if (id > 0) {
  //           SocketService.instance.callDecline(callId: id);
  //           debugPrint('📞 Auto-declined incoming call $id (busy)');
  //         }
  //       }
  //     }
  //   } catch (r) {
  //     debugPrint('📞 Auto-declined incoming call error: $r');
  //   }
  // }

  // ===== Helper =====

  Map<String, dynamic>? _parseSocketData(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is List && data.isNotEmpty) {
      if (data.first is Map<String, dynamic>) return data.first;
      if (data.first is Map) return Map<String, dynamic>.from(data.first);
    }
    debugPrint('📞 _parseSocketData: unexpected type=${data.runtimeType}');
    return null;
  }

  void _handleCallDeclinedDirect(dynamic data) {
    debugPrint('📞 _handleCallDeclinedDirect (backup): $data');
    SocketService.instance.socket?.off(
      'call:declined',
      _handleCallDeclinedDirect,
    );
    if (_status == CallStatus.ringing || _status == CallStatus.connecting) {
      onCallDeclined(data);
    }
  }

  void _handleCallEndedDirect(dynamic data) {
    debugPrint('📞 _handleCallEndedDirect (backup): $data');

    if (_status != CallStatus.ended) {
      onCallEnded(data);
    }
  }

  @override
  void dispose() {
    debugPrint('📞 VideoCallController disposed, restoring previous handlers');
    // Clean up direct socket listeners
    SocketService.instance.socket?.off(
      'call:initiated',
      _handleCallInitiatedDirect,
    );
    SocketService.instance.socket?.off(
      'call:accepted',
      _handleCallAcceptedDirect,
    );
    SocketService.instance.socket?.off(
      'call:declined',
      _handleCallDeclinedDirect,
    );

    SocketService.instance.socket?.off(
      'call:accept_success',
      _handleAcceptSuccessDirect,
    );

    // Restore previous global handlers so main.dart's handlers work again
    final s = SocketService.instance;
    s.onGlobalCallIncoming = _prevOnCallIncoming;
    s.onGlobalCallAcceptSuccess = _prevOnCallAcceptSuccess;
    s.onGlobalCallEnded = _prevOnCallEnded;
    s.onGlobalCallDeclined = _prevOnCallDeclined;

    // If Jitsi is still active (user is in the native call UI),
    // keep onCallEnded alive so hangup/custom-button properly sends
    // call:end to the server. Only null out if Jitsi already ended.
    if (JitsiService().isInCall) {
      final savedCallId = _callId;
      JitsiService().onCallJoined = null;
      JitsiService().onRemoteJoined = null;
      JitsiService().onRemoteLeft = (_) {
        debugPrint('📞 Remote left (post-dispose): callId=$savedCallId');
        if (savedCallId != null) {
          SocketService.instance.callEnd(callId: savedCallId);
        }
      };
      JitsiService().onCallEnded = (_) {
        debugPrint('📞 Jitsi ended (post-dispose): callId=$savedCallId');
        if (savedCallId != null) {
          SocketService.instance.callEnd(callId: savedCallId);
        }
        JitsiService().reset();
        CallHelper.resetCallState();
        CallNotificationService.endAllCalls(suppressDecline: true);
      };
    } else {
      JitsiService().onCallJoined = null;
      JitsiService().onRemoteJoined = null;
      JitsiService().onRemoteLeft = null;
      JitsiService().onCallEnded = null;
      JitsiService().reset();
    }

    _resetCallState();
    _status = CallStatus.idle;
    super.dispose();
  }

  void _resetCallState({
    bool endCallKit = true,
    bool resetSuppressDecline = true,
  }) {
    _stopRinging();

    // Capture the outgoing CallKit UUID BEFORE we clear the field, so we
    // can explicitly terminate that specific CallKit session below. The
    // plugin's `endAllCalls` sweep is unreliable for outgoing sessions:
    // it iterates CXCallController.callObserver.calls and issues
    // CXEndCallAction per UUID, but the plugin's provider then does
    // `callManager.callWithUUID(uuid:)` and `action.fail()`s if the call
    // isn't in its internal `calls` array at that moment — which can
    // happen after `setCallConnected` puts the call into an
    // inconsistent plugin-internal state (the plugin requests a spurious
    // CXAnswerCallAction on outgoing UUIDs). Explicitly calling
    // `endCall(CallKitParams(id: uuid))` targets our UUID directly and
    // reliably tears down the session.
    final outgoingUuid = _outgoingCallKitUuid;
    final callIdToEnd = _callId;

    if (endCallKit &&
        callIdToEnd != null &&
        callIdToEnd > 0 &&
        Platform.isIOS) {
      CallNotificationService.endCallByCallId(callIdToEnd);
    }

    _callId = null;
    _roomName = null;
    _jwt = null;
    _meetingUrl = null;
    _outgoingCallKitUuid = null;
    _calleeAccepted = false;
    _joinAttempted = false;
    _errorMessage = null;
    _status = CallStatus.idle;
    _acceptSuccessJoinStartedForCallId = null;
    CallHelper.resetCallState();
    if (resetSuppressDecline) {
      CallNotificationService.resetSuppressDecline();
    }
    if (endCallKit) {
      // Precise end for our outgoing CallKit session first (see comment
      // above). Fire-and-forget; `_resetCallState` stays synchronous.
      if (Platform.isIOS && outgoingUuid != null) {
        try {
          FlutterCallkitIncoming.endCall(outgoingUuid);
          debugPrint(
            '📞 _resetCallState: outgoing CallKit endCall(uuid=$outgoingUuid)',
          );
        } catch (e) {
          debugPrint(
            '📞 _resetCallState: outgoing CallKit endCall failed '
            '(non-fatal): $e',
          );
        }
      }
      // End all CallKit/CXProvider sessions so iOS doesn't block
      // the next incoming call (maximumCallsPerCallGroup: 1).
      CallNotificationService.endAllCalls(suppressDecline: true);
    }
    debugPrint('📞 Call state reset → idle (endCallKit=$endCallKit)');
  }

  void resetRingtop() {
    _stopRinging();
  }
}
