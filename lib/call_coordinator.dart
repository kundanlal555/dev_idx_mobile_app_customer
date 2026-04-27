import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_callkit_incoming/entities/call_event.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:provider/provider.dart';

import 'AppUtils/app_export_file.dart';
import 'VideoCallScreen/Controller/video_call_controller.dart';
import 'VideoCallScreen/jitsi_service.dart';

/// Single place to coordinate CallKit accepts/recovery across:
/// - foreground accept (plugin event)
/// - background/lock-screen accept (native replay + audio session activation)
/// - terminated accept (native persisted payload + activeCalls())
///
/// This keeps the rest of the app simple: downstream code should only need
/// `VideoCallController.configureCall(...)`.
class CallCoordinator with WidgetsBindingObserver {
  CallCoordinator._();

  static final CallCoordinator instance = CallCoordinator._();

  static const MethodChannel _audioChannel = MethodChannel('com.idxClient/audio');

  bool _initialized = false;
  int? _lastHandledCallId;

  /// Recent CallKit accept timestamps — used to ignore spurious `actionCallDecline`
  /// right after a successful accept (plugin/native ordering).
  final Map<int, DateTime> _recentAccepts = <int, DateTime>{};

  StreamSubscription<CallEvent?>? _callkitSub;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    WidgetsBinding.instance.addObserver(this);

    // 1) Plugin events (foreground and sometimes background)
    _callkitSub = FlutterCallkitIncoming.onEvent.listen((event) {
      if (event == null) return;
      if (event.event == Event.actionCallAccept) {
        handlePluginAccept(event);
      }
    });

    // 2) Cold-start / terminated recovery
    await recoverPendingAccept(reason: 'init');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      recoverPendingAccept(reason: 'resumed');
    }
  }

  /// Called by `CallNotificationService` when it receives native method-channel
  /// callbacks like `onAudioSessionActivated` / `onLockScreenAccept`.
  void handleNativeAcceptArgs(Map<String, dynamic> args) {
    _handleAcceptIntent(_normalizeArgs(args), source: 'native');
  }

  /// Called when plugin fires `Event.actionCallAccept`.
  void handlePluginAccept(CallEvent event) {
    final extra = _parseExtraFromEvent(event);
    _handleAcceptIntent(extra, source: 'plugin');
  }

  Future<void> recoverPendingAccept({required String reason}) async {
    // Path A: iOS persisted accept payload (most reliable for terminated)
    if (Platform.isIOS) {
      try {
        final pending = await _audioChannel.invokeMethod('getPendingCallExtra');
        if (pending is Map && pending.isNotEmpty) {
          _handleAcceptIntent(
            _normalizeArgs(Map<String, dynamic>.from(pending)),
            source: 'userdefaults:$reason',
          );
          return;
        }
      } catch (_) {}
    }

    // Path B: plugin activeCalls() accepted flag
    try {
      final calls = await FlutterCallkitIncoming.activeCalls();
      if (calls is List && calls.isNotEmpty) {
        for (final call in calls) {
          if (call is! Map) continue;
          final isAccepted = call['accepted'] == true || call['isAccepted'] == true;
          if (!isAccepted) continue;
          final extra = call['extra'] as Map? ?? {};
          _handleAcceptIntent(
            _normalizeArgs(Map<String, dynamic>.from(extra)),
            source: 'activeCalls:$reason',
          );
          return;
        }
      }
    } catch (_) {}
  }

  Map<String, dynamic> _parseExtraFromEvent(CallEvent event) {
    try {
      final body = event.body;
      final extra = body?['extra'] as Map?;
      final map =
          extra?.map((k, v) => MapEntry(k.toString(), v?.toString())) ??
          <String, String>{};
      final id = body?['id'];
      if (id != null) {
        final u = id.toString();
        if (u.isNotEmpty) {
          if (!map.containsKey('uuid') || (map['uuid'] ?? '').isEmpty) {
            return {...map, 'uuid': u};
          }
        }
      }
      return map;
    } catch (_) {
      return {};
    }
  }

  Map<String, dynamic> _normalizeArgs(Map<String, dynamic> args) {
    // Ensure all expected keys exist and are strings where appropriate.
    final callId = args['call_id']?.toString() ?? args['id']?.toString() ?? '';
    return {
      'call_id': callId,
      'room_name': args['room_name']?.toString() ?? '',
      'caller_id': args['caller_id']?.toString() ?? '',
      'caller_name': args['caller_name']?.toString() ?? '',
      'call_type': args['call_type']?.toString() ?? 'video',
      'chat_id': args['chat_id']?.toString() ?? '',
      'uuid': args['uuid']?.toString() ?? args['id']?.toString() ?? '',
    };
  }

  void _handleAcceptIntent(Map<String, dynamic> extra, {required String source}) {
    final callId = int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
    if (callId <= 0) return;

    // Dedupe: multiple sources can fire for the same accept.
    if (_lastHandledCallId == callId) {
      debugPrint('📞 CallCoordinator: duplicate accept ignored (callId=$callId, source=$source)');
      return;
    }
    _lastHandledCallId = callId;
    _recentAccepts[callId] = DateTime.now();
    // Drop stale accept markers so the map does not grow forever.
    _recentAccepts.removeWhere(
      (k, t) => DateTime.now().difference(t) > const Duration(minutes: 2),
    );

    debugPrint('📞 CallCoordinator: accept intent (callId=$callId, source=$source)');

    _configureCallWithRetry(extra, attempt: 0);
  }

  /// `true` if this call was just accepted on CallKit and a stray `actionCallDecline`
  /// from plugin ordering should not hit the server.
  bool shouldSuppressDeclineFor(int callId) {
    if (callId <= 0) return false;
    final t = _recentAccepts[callId];
    if (t == null) return false;
    if (DateTime.now().difference(t) > const Duration(seconds: 20)) {
      _recentAccepts.remove(callId);
      return false;
    }
    return true;
  }

  void _configureCallWithRetry(Map<String, dynamic> extra, {required int attempt}) {
    final callId = int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
    if (callId <= 0) return;

    final ctx = navigatorGlobalKey.currentContext;
    if (ctx == null) {
      if (attempt < 25) {
        Future.delayed(const Duration(milliseconds: 350), () {
          // If another call was handled since scheduling, abort.
          if (_lastHandledCallId == callId) {
            _configureCallWithRetry(extra, attempt: attempt + 1);
          }
        });
      } else {
        debugPrint('📞 CallCoordinator: context still null, giving up (callId=$callId)');
      }
      return;
    }

    final controller = Provider.of<VideoCallController>(ctx, listen: false);
    final isSameConnectingCall =
        controller.callId == callId && controller.status == CallStatus.connecting;

    if (isSameConnectingCall || JitsiService().isInCall) {
      debugPrint('📞 CallCoordinator: already handling/joined, skipping (callId=$callId)');
      return;
    }

    controller.configureCall(
      callId: callId,
      roomName: extra['room_name']?.toString() ?? '',
      otherUserId: int.tryParse(extra['caller_id']?.toString() ?? '0'),
      otherUserName: extra['caller_name']?.toString() ?? '',
      chatId: int.tryParse(extra['chat_id']?.toString() ?? '0'),
      audioOnly: extra['call_type']?.toString() == 'audio',
      isIncoming: true,
    );
  }

  Future<void> disposeCoordinator() async {
    WidgetsBinding.instance.removeObserver(this);
    await _callkitSub?.cancel();
    _callkitSub = null;
    _initialized = false;
    _lastHandledCallId = null;
    _recentAccepts.clear();
  }
}

