import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:alarm/utils/alarm_set.dart';
import 'package:app_links/app_links.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:idx_client_app/property_detail_Screen.dart';

import 'AppUtils/app_export_file.dart';
import 'reminder_alarm_scheduler.dart';
import 'ChatScreen/Controller/conversation_message_controller.dart';
import 'Model/callModel.dart';
import 'RequestedCallScreen/Controller/google_requested_call_controller.dart';
import 'RequestedCallScreen/Controller/google_set_location_controller.dart';
import 'RouteGenerate/route_generate.dart';
import 'SocketService/socket_service.dart';
import 'Theme/theme_mode.dart';

import 'VideoCallScreen/Controller/video_call_controller.dart';
import 'VideoCallScreen/call_helper.dart';
import 'VideoCallScreen/calling_overlay.dart';
import 'VideoCallScreen/jitsi_service.dart';
import 'call_coordinator.dart';
import 'call_notification_service.dart';
import 'env_config.dart';
import 'notification_helper.dart';

// TOP OF main.dart - Globals
// FCM background handler — runs even when app is killed

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  debugPrint('📞 FCM background handler fired');
  debugPrint('📞 FCM data: ${message.data}');
  debugPrint(
    '📞 FCM notification: ${message.notification?.title} / ${message.notification?.body}',
  );

  final data = message.data;

  // Cancel detection — mirror the foreground handler at
  // notification_helper.dart:166–187. Without this, a "stop ringing"
  // FCM that arrives while the app is killed/backgrounded would fall
  // through to the show-incoming path and start a fresh CallKit ring.
  const cancelValues = {
    'cancel',
    'cancelled',
    'canceled',
    'end',
    'ended',
    'hangup',
    'decline',
    'declined',
    'declined_elsewhere',
    'answered_elsewhere',
    'answered',
    'missed',
    'no_answer',
    'timeout',
    'call_cancel',
  };
  final isCancel = [
    data['type'],
    data['event'],
    data['action'],
  ].whereType<String>().any((v) => cancelValues.contains(v.toLowerCase()));

  if (isCancel) {
    final callId = int.tryParse(data['call_id']?.toString() ?? '');
    if (callId != null) {
      // Same UUID derivation as iOS Swift + call_notification_service.dart
      // — must stay in sync so the targeted end hits the right call.
      final hex = callId.toRadixString(16).padLeft(12, '0');
      final uuid = '00000000-0000-4000-8000-$hex';
      try {
        await FlutterCallkitIncoming.endCall(uuid);
        debugPrint('📞 FCM background cancel → endCall($uuid)');
      } catch (e) {
        debugPrint('📞 FCM background cancel endCall error: $e');
      }
    } else {
      try {
        await FlutterCallkitIncoming.endAllCalls();
        debugPrint('📞 FCM background cancel → endAllCalls (no call_id)');
      } catch (e) {
        debugPrint('📞 FCM background cancel endAllCalls error: $e');
      }
    }
    return;
  }

  final isCall =
      data['type'] == 'INCOMING_CALL' ||
      data['call_id'] != null ||
      data['room_name'] != null;

  if (isCall) {
    try {
      await CallNotificationService.showIncomingCallNotification(
        callId: int.tryParse(data['call_id']?.toString() ?? '0') ?? 0,
        callerName: data['caller_name'] ?? data['title'] ?? 'Unknown',
        roomName: data['room_name'] ?? '',
        callType: data['call_type'] ?? 'video',
        callerAvatar:
            (data['caller_avatar'] != null &&
                    data['caller_avatar'].toString().isNotEmpty)
                ? data['caller_avatar']
                : null,
        chatId: int.tryParse(data['chat_id']?.toString() ?? ''),
        callerId: int.tryParse(data['caller_id']?.toString() ?? ''),
      );
      debugPrint('📞 FCM background: CallKit notification shown');
    } catch (e) {
      debugPrint('📞 FCM background error: $e');
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Preflight: confirm `.env` values were loaded via --dart-define-from-file.
  // If someone runs raw `flutter run` without the flag, logs a loud banner
  // naming the missing keys and the three fixes. No throw — allows the rest
  // of the app to boot so the banner is actually seen instead of hidden by
  // an early crash.
  EnvConfig.assertConfigured();
  // Parallelize independent init calls for faster startup
  await Future.wait([Firebase.initializeApp(), PrefUtils.init()]);
  await FirebaseMessaging.instance.requestPermission();
  // Register FCM background handler — MUST be before requestPermission
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await NotificationService().init();
  await Alarm.init();
  _listenForAlarmRing();
  // Initialize AppLinks before runApp to catch terminated-state links
  final appLinks = AppLinks();
  Uri? initialLink;
  try {
    initialLink = await appLinks.getLatestLink();
    if (initialLink != null) {
      printLog("TERMINATED deep link:", initialLink.toString());
      await PrefUtils().saveDeepLink(initialLink.toString());
    }
  } catch (e) {
    printLog("Initial link error:", "$e");
  }

  runApp(MyApp(initialLink: initialLink, appLinks: appLinks));
  _initBackgroundServices();
}

// Ringing stream → open AlarmScreen + auto-stop after 5 minutes. The alarm
// package loops audio indefinitely until Alarm.stop(id), so without this
// timer the ringtone would play forever (or until force-quit). User tapping
// Stop on the notification or in AlarmScreen stops it earlier.
StreamSubscription<AlarmSet>? _alarmRingSubscription;
final Map<int, Timer> _alarmAutoStopTimers = {};

void _listenForAlarmRing() {
  _alarmRingSubscription?.cancel();
  _alarmRingSubscription = Alarm.ringing.listen((AlarmSet alarmSet) {
    for (final alarm in alarmSet.alarms) {
      debugPrint('⏰ alarm ringing id=${alarm.id}');

      _alarmAutoStopTimers.remove(alarm.id)?.cancel();
      _alarmAutoStopTimers[alarm.id] = Timer(const Duration(minutes: 5), () {
        _alarmAutoStopTimers.remove(alarm.id);
        Alarm.stop(alarm.id);
      });

      final navigator = navigatorGlobalKey.currentState;
      if (navigator == null) continue;

      // Dedupe: if AlarmScreen is already on top (e.g. the user tapped
      // the notification body and it routed there first), skip re-push.
      var onAlarmScreen = false;
      navigator.popUntil((route) {
        if (route.settings.name == alarmScreenRoute) onAlarmScreen = true;
        return true;
      });
      if (onAlarmScreen) continue;

      final payload =
          ReminderAlarmScheduler.parsePayload(alarm.payload) ??
          AlarmPayload(
            id: alarm.id,
            title: alarm.notificationSettings.title,
            body: alarm.notificationSettings.body,
          );
      navigator.pushNamed(alarmScreenRoute, arguments: payload);
    }
  });
}

Future<void> _initBackgroundServices() async {
  try {
    await NotificationService().init();
    await NotificationService().handleTerminatedNotification();
    await NotificationService().handleLocalNotificationLaunch();
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) deviceToken = token;
    printLog("FireBase Device Token", deviceToken);
  } catch (e) {
    printLog("Background init error:", e.toString());
  }
}

class MyApp extends StatefulWidget {
  final AppLinks appLinks;
  final Uri? initialLink;

  const MyApp({super.key, required this.appLinks, this.initialLink});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  bool _initialLinkHandled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initDeepLinks();
    CallNotificationService().init();
    CallCoordinator.instance.init();
    _setupGlobalCallHandler();
  }

  Future<void> _initDeepLinks() async {
    _linkSubscription ??= _appLinks.uriLinkStream.listen(
      (Uri uri) {
        PrefUtils().saveDeepLink(uri.toString());
        printLog("FOREGROUND deep link:", uri.toString());
        _handleDeepLink(uri);
      },
      onError: (error) {
        debugPrint('Deep link error: $error');
      },
    );
  }

  _handleDeepLink(Uri uri) {
    if (uri.path.startsWith('/register')) {
      final token = uri.queryParameters['token'] ?? '';
      final referralCode = uri.queryParameters['referralCode'] ?? '';

      return Navigator.pushNamedAndRemoveUntil(
        navigatorGlobalKey.currentState!.context,
        signupRoute,

        arguments: {"token": token, "referralCode": referralCode},
        (Route<dynamic> route) => false,
      );
    }

    if (uri.path.startsWith('/property')) {
      final propertyId = uri.pathSegments.length > 1 ? uri.pathSegments[1] : '';
      final token = uri.queryParameters['token'] ?? '';

      return Navigator.push(
        navigatorGlobalKey.currentState!.context,
        MaterialPageRoute(
          builder:
              (_) => PropertyDetailScreen(
                propertyId: propertyId,
                inviteToken: token,
              ),
        ),
      );
    }
  }

  void _setupGlobalCallHandler() {
    // Show CallKit full-screen notification for ALL incoming calls via socket
    SocketService.instance.onGlobalCallIncoming = (data) {
      try {
        printLog("_setupGlobalCallHandler", data.toString());
        final callData = IncomingCallData.fromJson(
          data is Map<String, dynamic> ? data : Map<String, dynamic>.from(data),
        );

        // Don't show incoming call if WE are the caller
        final currentUserId = PrefUtils().getUserModel()?.profile?.id;
        if (callData.caller.id == currentUserId) {
          debugPrint(
            '📞 Ignoring call:incoming — we are the caller (${callData.caller.id})',
          );
          return;
        }

        // Don't show if already on call screen
        if (CallHelper.isCallInProgress) {
          debugPrint('📞 Ignoring call:incoming — call already in progress');
          return;
        }

        // Show native call UI (full-screen on Android, CallKit on iOS)
        CallNotificationService.showIncomingCallNotification(
          callId: callData.callId,
          callerName: callData.caller.fullName,
          roomName: callData.roomName,
          callType: callData.callType,
          chatId: callData.chatId,
          callerId: callData.caller.id,
          callerAvatar: null,
        );
        // In-app [CallingOverlay] when Flutter is foreground (navigator
        // must be mounted; retries are inside [CallingOverlay.show]).

        WidgetsBinding.instance.addPostFrameCallback((_) {
          final ctx = navigatorGlobalKey.currentContext;
          if (ctx == null) return;
          try {
            Provider.of<VideoCallController>(
              ctx,
              listen: false,
            ).stageIncomingRingingFromSocket(callData);
          } catch (e) {
            debugPrint('📞 stageIncomingRingingFromSocket: $e');
          }
        });
      } catch (e) {
        debugPrint('📞 Global incoming call error: $e');
      }
    };

    SocketService.instance.onGlobalCallMissed = (data) {
      clearStatus();
    };
    SocketService.instance.onGlobalCallDeclined = (data) {
      clearStatus();
    };
    // Call ended/cancelled — dismiss CallKit ringing on callee side
    SocketService.instance.onGlobalCallEnded = (data) {
      (() async {
        debugPrint('📞 Call ended globally — dismissing CallKit + Jitsi');
        await CallNotificationService.markIosCallEndedForLateVoip(data);
        await CallNotificationService.endAllCalls(suppressDecline: true);
        clearStatus();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CallingOverlay.dismiss();
          final ctx = navigatorGlobalKey.currentContext;
          if (ctx == null) return;
          try {
            clearStatus();
            Provider.of<VideoCallController>(
              ctx,
              listen: false,
            ).clearStagedRingingIfNeeded();
          } catch (e) {
            debugPrint('📞 clearStagedRingingIfNeeded: $e');
          }
        });
      })();
    };

    // Call answered on another device — dismissal is already performed by
    // the raw socket handler in SocketService (call:answered_elsewhere →
    // CallNotificationService.endAllCalls). No extra work needed here; the
    // callback is kept as a no-op so diagnostics can attach if needed later.
    SocketService.instance.onGlobalCallAnsweredElsewhere = (data) {
      debugPrint('📞 Call answered elsewhere (global handler): $data');
    };
  }

  void clearStatus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = navigatorGlobalKey.currentContext;
      if (ctx == null) return;
      try {
        final c = Provider.of<VideoCallController>(ctx, listen: false);
        c.reset();
        c.clearStagedRingingIfNeeded();
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      printLog("key", "message");
      _initDeepLinks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConversationMessageController()),
        ChangeNotifierProvider.value(
          value: SocketService.instance, // Uses your existing singleton
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeModeController(),
          lazy: true,
        ),

        ChangeNotifierProvider(
          create: (_) => ChatMessageController(),
          lazy: true,
        ),

        ChangeNotifierProvider(
          create: (_) => RequestedCallController(),
          lazy: true,
        ),

        ChangeNotifierProvider(create: (_) => VideoCallController()),
        ChangeNotifierProvider(
          create: (_) => GoogleRequestedCallController(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => GoogleSetLocationController(),
          lazy: true,
        ),
      ],
      child: Consumer<ThemeModeController>(
        builder:
            (context, themeController, child) => MaterialApp(
              title: 'IDX Client',
              debugShowCheckedModeBanner: false,

              // darkTheme:  themeController.themeValue ? darkTheme : lightTheme,
              // themeMode:
              // ThemeMode.dark,

              // Always define both
              theme: lightTheme,
              // themeController.themeValue ? darkTheme :
              darkTheme: darkTheme,
              // darkTheme: themeController.themeValue ? darkTheme : lightTheme,
              // themeMode: ThemeMode.dark,
              themeMode:
                  themeController.index == 0
                      ? ThemeMode.light
                      : themeController.index == 1
                      ? ThemeMode.dark
                      : ThemeMode.system,

              navigatorKey: navigatorGlobalKey,
              onGenerateRoute: RouteGenerator.generateRoute,

              //
              // onGenerateRoute: (settings) {
              //
              //   // ✅ EXACT app_links pattern - parse route
              //   return _generateRoute(settings);
              // },
            ),
      ),
    );
  }
}
