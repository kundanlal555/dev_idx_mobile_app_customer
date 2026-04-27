// // import 'dart:io';
// //
// // import 'package:flutter_callkit_incoming/entities/android_params.dart';
// // import 'package:flutter_callkit_incoming/entities/call_event.dart';
// // import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
// // import 'package:flutter_callkit_incoming/entities/ios_params.dart';
// // import 'package:flutter_callkit_incoming/entities/notification_params.dart';
// // import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
// //
// // import 'AppUtils/app_export_file.dart';
// // import 'SocketService/socket_service.dart';
// //
// // class CallNotificationService {
// //   static final CallNotificationService _instance = CallNotificationService._();
// //   CallNotificationService._();
// //   factory CallNotificationService() => _instance;
// //
// //   // Store VoIP token for iOS
// //   static String? _voipToken;
// //   static String? get voipToken => _voipToken;
// //
// //   // Prevent duplicate call notifications (socket + FCM fire simultaneously)
// //   static int? _lastShownCallId;
// //   static DateTime? _lastShownTime;
// //
// //   // When true, suppress sending call:decline on CallKit dismiss
// //   static bool _suppressDecline = false;
// //   bool _isInitialized = false;
// //
// //   Future<void> init() async {
// //     // Prevent duplicate init — multiple listeners cause auto-accept issues
// //     if (_isInitialized) return;
// //     _isInitialized = true;
// //
// //     // Request notification permission (Android 13+)
// //     await FlutterCallkitIncoming.requestNotificationPermission({
// //       "rationaleMessagePermission":
// //       "Notification permission is required to receive calls.",
// //       "postNotificationMessageRequired":
// //       "Please allow notification permission from settings to receive calls.",
// //     });
// //
// //     // Request full screen intent permission (Android 14+)
// //     await FlutterCallkitIncoming.requestFullIntentPermission();
// //
// //     // Get VoIP token (iOS only) — send this to your backend for VoIP push
// //     if (Platform.isIOS) {
// //       try {
// //         _voipToken = await FlutterCallkitIncoming.getDevicePushTokenVoIP();
// //         debugPrint('📞 VoIP token: $_voipToken');
// //       } catch (e) {
// //         debugPrint('📞 VoIP token error: $e');
// //       }
// //     }
// //
// //     // Listen for CallKit events — SINGLE listener only
// //     FlutterCallkitIncoming.onEvent.listen((CallEvent? event) {
// //       if (event == null) return;
// //       debugPrint('📞 CallKit event: ${event.event}');
// //
// //       switch (event.event) {
// //       case Event.actionCallAccept:
// //       _handleAccept(event);
// //       break;
// //       case Event.actionCallDecline:
// //       _handleDecline(event);
// //       break;
// //       case Event.actionCallTimeout:
// //       _handleTimeout();
// //       break;
// //       case Event.actionCallEnded:
// //       _handleEnd();
// //       break;
// //         case Event.actionCallIncoming:
// //           _handleAccept(event);
// //         // Call notification shown — do nothing, just log
// //           debugPrint('📞 CallKit: incoming call displayed');
// //           break;
// //         case Event.actionCallStart:
// //         // Outgoing call started — do nothing
// //           debugPrint('📞 CallKit: outgoing call started');
// //           break;
// //         case Event.actionCallAccept:
// //           _onCallAccepted(event);
// //           break;
// //         case Event.actionCallDecline:
// //           _onCallDeclined(event);
// //           break;
// //         case Event.actionCallTimeout:
// //           _onCallTimeout(event);
// //           break;
// //         case Event.actionCallEnded:
// //           _onCallEnded(event);
// //           break;
// //         case Event.actionDidUpdateDevicePushTokenVoip:
// //           _voipToken = event.body['deviceTokenVoIP'] as String?;
// //           debugPrint('📞 VoIP token updated: $_voipToken');
// //           break;
// //         case Event.actionCallCallback:
// //           _onCallCallback(event);
// //           break;
// //         default:
// //           debugPrint('📞 CallKit: unhandled event ${event.event}');
// //           break;
// //       }
// //     });
// //   }
// //   void _handleAccept(CallEvent event) {
// //     final extra = _parseExtra(event);
// //     final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
// //
// //     // Prevent duplicate accept
// //     if (_lastAcceptedCallId == callId) {
// //       debugPrint('📞 Duplicate accept ignored: $callId');
// //       return;
// //     }
// //     _lastAcceptedCallId = callId;
// //
// //     final args = {
// //       "otherUserId": int.tryParse(extra['caller_id'] ?? ''),
// //       "otherUserName": extra['caller_name'],
// //       "chatId": int.tryParse(extra['chat_id'] ?? ''),
// //       "audioOnly": extra['call_type'] == 'audio',
// //       "isIncoming": true,
// //       "callId": callId,
// //       "roomName": extra['room_name'],
// //       "backButton": false,
// //     };
// //
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       final navigator = navigatorGlobalKey.currentState;
// //       if (navigator != null) {
// //         navigator.pushNamed(videoCallRoute, arguments: args);
// //       }
// //     });
// //   }
// //
// //   void _handleDecline(CallEvent event) {
// //     if (_suppressDecline) {
// //       _suppressDecline = false;
// //       return;
// //     }
// //
// //     final extra = _parseExtra(event);
// //     final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
// //
// //     if (callId > 0) {
// //       SocketService.instance.callDecline(callId: callId);
// //     }
// //   }
// //
// //   void _handleTimeout() {
// //     _suppressDecline = true;
// //     FlutterCallkitIncoming.endAllCalls();
// //   }
// //
// //   void _handleEnd() {
// //     // Clean state
// //     FlutterCallkitIncoming.endAllCalls();
// //   }
// //
// //   void _handleCallback(CallEvent event) {
// //     // TODO: Callback implementation
// //     debugPrint('📞 Call back requested');
// //   }
// //
// //
// //
// //
// //
// //   /// Show incoming call UI via CallKit.
// //   /// Works in foreground (via socket), background (via FCM), killed (via VoIP push).
// //   static Future<void> showIncomingCallNotification({
// //     required int callId,
// //     required String c
// //
// //     allerName,
// //     required String roomName,
// //     String callType = "video",
// //     String? callerAvatar,
// //     int? chatId,
// //     int? callerId,
// //   }) async {
// //     _suppressDecline = false;
// //     debugPrint(
// //         '📞 showIncomingCallNotification: callId=$callId, caller=$callerName');
// //
// //     // Deduplicate: socket + FCM both fire in foreground — skip if same callId within 5s
// //     final now = DateTime.now();
// //     if (_lastShownCallId == callId &&
// //         _lastShownTime != null &&
// //         now.difference(_lastShownTime!).inSeconds < 5) {
// //       debugPrint('📞 Skipping duplicate call notification for callId=$callId');
// //       return;
// //     }
// //     _lastShownCallId = callId;
// //     _lastShownTime = now;
// //
// //     final safeAvatar = (callerAvatar != null &&
// //         callerAvatar.isNotEmpty &&
// //         callerAvatar.startsWith('http'))
// //         ? callerAvatar
// //         : null;
// //
// //     // iOS CallKit requires a valid UUID — generate one deterministically from callId
// //     final callUuid = _callIdToUuid(callId);
// //
// //     final params = CallKitParams(
// //       id: callUuid,
// //       nameCaller: callerName,
// //       appName: 'IDX Client',
// //       avatar: safeAvatar,
// //       handle: callerName,
// //       type: callType == "audio" ? 0 : 1,
// //       duration: 40000,
// //       textAccept: 'Accept',
// //       textDecline: 'Decline',
// //       missedCallNotification: NotificationParams(
// //         showNotification: true,
// //         isShowCallback: true,
// //         subtitle: 'Missed call from $callerName',
// //         callbackText: 'Call back',
// //       ),
// //       extra: <String, dynamic>{
// //         'call_id': callId.toString(),
// //         'room_name': roomName,
// //         'call_type': callType,
// //         'chat_id': chatId?.toString() ?? '',
// //         'caller_id': callerId?.toString() ?? '',
// //         'caller_name': callerName,
// //       },
// //       android: const AndroidParams(
// //         isCustomNotification: true,
// //         isShowLogo: false,
// //         ringtonePath: 'system_ringtone_default',
// //         backgroundColor: '#0955fa',
// //         actionColor: '#4CAF50',
// //         isShowFullLockedScreen: true,
// //       ),
// //       ios: const IOSParams(
// //         iconName: 'CallKitLogo',
// //         handleType: 'generic',
// //         supportsVideo: true,
// //         maximumCallGroups: 1,
// //         maximumCallsPerCallGroup: 1,
// //         audioSessionMode: 'default',
// //         audioSessionActive: true,
// //         audioSessionPreferredSampleRate: 44100.0,
// //         audioSessionPreferredIOBufferDuration: 0.005,
// //         supportsDTMF: true,
// //         supportsHolding: true,
// //         supportsGrouping: false,
// //         supportsUngrouping: false,
// //         ringtonePath: 'system_ringtone_default',
// //       ),
// //     );
// //
// //     try {
// //       await FlutterCallkitIncoming.showCallkitIncoming(params,);
// //       debugPrint('📞 CallKit incoming shown');
// //     } catch (e) {
// //       debugPrint('📞 CallKit showIncoming error: $e');
// //     }
// //   }
// //
// //   // Prevent duplicate accept processing
// //   static int? _lastAcceptedCallId;
// //
// //   /// User accepted the call from CallKit UI
// //   void _onCallAccepted(CallEvent event) {
// //     debugPrint('📞 CallKit Accepted: ${event.body}');
// //
// //     try {
// //       final extra = _parseExtra(event);
// //       final callId =
// //           int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
// //
// //       // Prevent duplicate accept for the same call
// //       if (_lastAcceptedCallId == callId && callId > 0) {
// //         debugPrint('📞 CallKit: duplicate accept for callId=$callId, ignoring');
// //         return;
// //       }
// //       _lastAcceptedCallId = callId;
// //       final roomName = extra['room_name']?.toString() ?? '';
// //       final callType = extra['call_type']?.toString() ?? 'video';
// //       final chatId = int.tryParse(extra['chat_id']?.toString() ?? '');
// //       final callerId = int.tryParse(extra['caller_id']?.toString() ?? '');
// //       final callerName = extra['caller_name']?.toString() ?? '';
// //
// //       debugPrint(
// //           '📞 Accepted parsed: callId=$callId, room=$roomName, caller=$callerName');
// //
// //       WidgetsBinding.instance.addPostFrameCallback((_) {
// //         final navigator = navigatorGlobalKey.currentState;
// //         if (navigator == null) {
// //           debugPrint('📞 CallKit Accepted: navigator is null');
// //           return;
// //         }
// //
// //         navigator.pushNamed(
// //           videoCallRoute,
// //           arguments: {
// //             "otherUserId": callerId,
// //             "otherUserName": callerName,
// //             "chatId": chatId,
// //             "audioOnly": callType == "audio",
// //             "isIncoming": true,
// //             "callId": callId,
// //             "roomName": roomName,
// //             "backButton":false,
// //
// //           },
// //         );
// //       });
// //     } catch (e) {
// //       debugPrint('📞 CallKit Accepted error: $e');
// //     }
// //   }
// //
// //   /// User declined from CallKit UI
// //   /// User declined from CallKit UI
// //   void _onCallDeclined(CallEvent event) {
// //     debugPrint('📞 CallKit Declined: ${event.body}');
// //
// //     // Don't send call:decline if suppressed (joined, answered elsewhere, ended by caller)
// //     if (_suppressDecline) {
// //       debugPrint('📞 CallKit Declined: suppressed');
// //       _suppressDecline = false;
// //       return;
// //     }
// //
// //     try {
// //       final extra = _parseExtra(event);
// //       final callId =
// //           int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
// //       if (callId > 0) {
// //         SocketService.instance.callDecline(callId: callId);
// //         debugPrint('📞 CallKit Declined: sent socket decline for callId=$callId');
// //       }
// //     } catch (e) {
// //       debugPrint('📞 CallKit Declined error: $e');
// //     }
// //   }
// //
// //   void _onCallTimeout(CallEvent event) {
// //     debugPrint('📞 CallKit Timeout: ${event.body}');
// //
// //     // Dismiss CallKit — suppress the decline event it triggers
// //     _suppressDecline = true;
// //     FlutterCallkitIncoming.endAllCalls();
// //     // Server handles timeout via call:missed — no need to send call:decline
// //   }
// //
// //   void _onCallEnded(CallEvent event) {
// //     // debugPrint('📞 CallKit Ended: ${event.body}');
// //     //
// //     // // Ensure CallKit notification is fully dismissed
// //     // FlutterCallkitIncoming.endAllCalls();
// //     // try {
// //     //   final extra = _parseExtra(event);
// //     //   final callId =
// //     //       int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
// //     //   if (callId > 0) {
// //     //     SocketService.instance.callEnd(callId: callId);
// //     //     debugPrint('📞 CallKit Declined: sent socket decline for callId=$callId');
// //     //   }
// //     // } catch (e) {
// //     //   debugPrint('📞 CallKit Declined error: $e');
// //     // }
// //   }
// //
// //   /// User tapped "Call back" from missed call notification
// //   void _onCallCallback(CallEvent event) {
// //     debugPrint('📞 CallKit Callback: ${event.body}');
// //     // TODO: Initiate a call back to the caller
// //   }
// //
// //   /// Parse extra safely — CallKit serializes all values as strings
// //   Map<String, dynamic> _parseExtra(CallEvent event) {
// //     try {
// //       final body = event.body;
// //       if (body is Map && body.containsKey('extra')) {
// //         final extra = body['extra'];
// //         if (extra is Map<String, dynamic>) return extra;
// //         if (extra is Map) return Map<String, dynamic>.from(extra);
// //       }
// //     } catch (e) {
// //       debugPrint('📞 _parseExtra error: $e');
// //     }
// //     return {};
// //   }
// //
// //   /// Convert an integer callId to a valid UUID string.
// //   /// iOS CallKit requires UUID format — "304" is not valid and causes a crash.
// //   static String _callIdToUuid(int callId) {
// //     final hex = callId.toRadixString(16).padLeft(12, '0');
// //     return '00000000-0000-4000-8000-$hex';
// //   }
// //
// //   static Future<void> endAllCalls({bool suppressDecline = false}) async {
// //     if (suppressDecline) _suppressDecline = true;
// //     await FlutterCallkitIncoming.endAllCalls();
// //   }
// // }
// // import 'dart:io';
// //
// // import 'package:flutter_callkit_incoming/entities/android_params.dart';
// // import 'package:flutter_callkit_incoming/entities/call_event.dart';
// // import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
// // import 'package:flutter_callkit_incoming/entities/ios_params.dart';
// // import 'package:flutter_callkit_incoming/entities/notification_params.dart';
// // import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
// //
// // import 'AppUtils/app_export_file.dart';
// // import 'SocketService/socket_service.dart';
// //
// // class CallNotificationService {
// //   static final CallNotificationService _instance = CallNotificationService._();
// //   CallNotificationService._();
// //   factory CallNotificationService() => _instance;
// //
// //   // Store VoIP token for iOS
// //   static String? _voipToken;
// //   static String? get voipToken => _voipToken;
// //
// //   // Prevent duplicate call notifications (socket + FCM fire simultaneously)
// //   static int? _lastShownCallId;
// //   static DateTime? _lastShownTime;
// //
// //   // When true, suppress sending call:decline on CallKit dismiss
// //   static bool _suppressDecline = false;
// //   bool _isInitialized = false;
// //
// //   Future<void> init() async {
// //     // Prevent duplicate init — multiple listeners cause auto-accept issues
// //     if (_isInitialized) return;
// //     _isInitialized = true;
// //
// //     // Request notification permission (Android 13+)
// //     await FlutterCallkitIncoming.requestNotificationPermission({
// //       "rationaleMessagePermission":
// //       "Notification permission is required to receive calls.",
// //       "postNotificationMessageRequired":
// //       "Please allow notification permission from settings to receive calls.",
// //     });
// //
// //     // Request full screen intent permission (Android 14+)
// //     await FlutterCallkitIncoming.requestFullIntentPermission();
// //
// //     // Get VoIP token (iOS only) — send this to your backend for VoIP push
// //     if (Platform.isIOS) {
// //       try {
// //         _voipToken = await FlutterCallkitIncoming.getDevicePushTokenVoIP();
// //         debugPrint('📞 VoIP token: $_voipToken');
// //       } catch (e) {
// //         debugPrint('📞 VoIP token error: $e');
// //       }
// //     }
// //
// //     // Listen for CallKit events — SINGLE listener only
// //     FlutterCallkitIncoming.onEvent.listen((CallEvent? event) {
// //       if (event == null) return;
// //       debugPrint('📞 CallKit event: ${event.event}');
// //
// //       switch (event.event) {
// //       case Event.actionCallAccept:
// //       _handleAccept(event);
// //       break;
// //       case Event.actionCallDecline:
// //       _handleDecline(event);
// //       break;
// //       case Event.actionCallTimeout:
// //       _handleTimeout();
// //       break;
// //       case Event.actionCallEnded:
// //       _handleEnd();
// //       break;
// //         case Event.actionCallIncoming:
// //           _handleAccept(event);
// //         // Call notification shown — do nothing, just log
// //           debugPrint('📞 CallKit: incoming call displayed');
// //           break;
// //         case Event.actionCallStart:
// //         // Outgoing call started — do nothing
// //           debugPrint('📞 CallKit: outgoing call started');
// //           break;
// //         case Event.actionCallAccept:
// //           _onCallAccepted(event);
// //           break;
// //         case Event.actionCallDecline:
// //           _onCallDeclined(event);
// //           break;
// //         case Event.actionCallTimeout:
// //           _onCallTimeout(event);
// //           break;
// //         case Event.actionCallEnded:
// //           _onCallEnded(event);
// //           break;
// //         case Event.actionDidUpdateDevicePushTokenVoip:
// //           _voipToken = event.body['deviceTokenVoIP'] as String?;
// //           debugPrint('📞 VoIP token updated: $_voipToken');
// //           break;
// //         case Event.actionCallCallback:
// //           _onCallCallback(event);
// //           break;
// //         default:
// //           debugPrint('📞 CallKit: unhandled event ${event.event}');
// //           break;
// //       }
// //     });
// //   }
// //   void _handleAccept(CallEvent event) {
// //     final extra = _parseExtra(event);
// //     final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
// //
// //     // Prevent duplicate accept
// //     if (_lastAcceptedCallId == callId) {
// //       debugPrint('📞 Duplicate accept ignored: $callId');
// //       return;
// //     }
// //     _lastAcceptedCallId = callId;
// //
// //     final args = {
// //       "otherUserId": int.tryParse(extra['caller_id'] ?? ''),
// //       "otherUserName": extra['caller_name'],
// //       "chatId": int.tryParse(extra['chat_id'] ?? ''),
// //       "audioOnly": extra['call_type'] == 'audio',
// //       "isIncoming": true,
// //       "callId": callId,
// //       "roomName": extra['room_name'],
// //       "backButton": false,
// //     };
// //
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       final navigator = navigatorGlobalKey.currentState;
// //       if (navigator != null) {
// //         navigator.pushNamed(videoCallRoute, arguments: args);
// //       }
// //     });
// //   }
// //
// //   void _handleDecline(CallEvent event) {
// //     if (_suppressDecline) {
// //       _suppressDecline = false;
// //       return;
// //     }
// //
// //     final extra = _parseExtra(event);
// //     final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
// //
// //     if (callId > 0) {
// //       SocketService.instance.callDecline(callId: callId);
// //     }
// //   }
// //
// //   void _handleTimeout() {
// //     _suppressDecline = true;
// //     FlutterCallkitIncoming.endAllCalls();
// //   }
// //
// //   void _handleEnd() {
// //     // Clean state
// //     FlutterCallkitIncoming.endAllCalls();
// //   }
// //
// //   void _handleCallback(CallEvent event) {
// //     // TODO: Callback implementation
// //     debugPrint('📞 Call back requested');
// //   }
// //
// //
// //
// //
// //
// //   /// Show incoming call UI via CallKit.
// //   /// Works in foreground (via socket), background (via FCM), killed (via VoIP push).
// //   static Future<void> showIncomingCallNotification({
// //     required int callId,
// //     required String c
// //
// //     allerName,
// //     required String roomName,
// //     String callType = "video",
// //     String? callerAvatar,
// //     int? chatId,
// //     int? callerId,
// //   }) async {
// //     _suppressDecline = false;
// //     debugPrint(
// //         '📞 showIncomingCallNotification: callId=$callId, caller=$callerName');
// //
// //     // Deduplicate: socket + FCM both fire in foreground — skip if same callId within 5s
// //     final now = DateTime.now();
// //     if (_lastShownCallId == callId &&
// //         _lastShownTime != null &&
// //         now.difference(_lastShownTime!).inSeconds < 5) {
// //       debugPrint('📞 Skipping duplicate call notification for callId=$callId');
// //       return;
// //     }
// //     _lastShownCallId = callId;
// //     _lastShownTime = now;
// //
// //     final safeAvatar = (callerAvatar != null &&
// //         callerAvatar.isNotEmpty &&
// //         callerAvatar.startsWith('http'))
// //         ? callerAvatar
// //         : null;
// //
// //     // iOS CallKit requires a valid UUID — generate one deterministically from callId
// //     final callUuid = _callIdToUuid(callId);
// //
// //     final params = CallKitParams(
// //       id: callUuid,
// //       nameCaller: callerName,
// //       appName: 'IDX Client',
// //       avatar: safeAvatar,
// //       handle: callerName,
// //       type: callType == "audio" ? 0 : 1,
// //       duration: 40000,
// //       textAccept: 'Accept',
// //       textDecline: 'Decline',
// //       missedCallNotification: NotificationParams(
// //         showNotification: true,
// //         isShowCallback: true,
// //         subtitle: 'Missed call from $callerName',
// //         callbackText: 'Call back',
// //       ),
// //       extra: <String, dynamic>{
// //         'call_id': callId.toString(),
// //         'room_name': roomName,
// //         'call_type': callType,
// //         'chat_id': chatId?.toString() ?? '',
// //         'caller_id': callerId?.toString() ?? '',
// //         'caller_name': callerName,
// //       },
// //       android: const AndroidParams(
// //         isCustomNotification: true,
// //         isShowLogo: false,
// //         ringtonePath: 'system_ringtone_default',
// //         backgroundColor: '#0955fa',
// //         actionColor: '#4CAF50',
// //         isShowFullLockedScreen: true,
// //       ),
// //       ios: const IOSParams(
// //         iconName: 'CallKitLogo',
// //         handleType: 'generic',
// //         supportsVideo: true,
// //         maximumCallGroups: 1,
// //         maximumCallsPerCallGroup: 1,
// //         audioSessionMode: 'default',
// //         audioSessionActive: true,
// //         audioSessionPreferredSampleRate: 44100.0,
// //         audioSessionPreferredIOBufferDuration: 0.005,
// //         supportsDTMF: true,
// //         supportsHolding: true,
// //         supportsGrouping: false,
// //         supportsUngrouping: false,
// //         ringtonePath: 'system_ringtone_default',
// //       ),
// //     );
// //
// //     try {
// //       await FlutterCallkitIncoming.showCallkitIncoming(params,);
// //       debugPrint('📞 CallKit incoming shown');
// //     } catch (e) {
// //       debugPrint('📞 CallKit showIncoming error: $e');
// //     }
// //   }
// //
// //   // Prevent duplicate accept processing
// //   static int? _lastAcceptedCallId;
// //
// //   /// User accepted the call from CallKit UI
// //   void _onCallAccepted(CallEvent event) {
// //     debugPrint('📞 CallKit Accepted: ${event.body}');
// //
// //     try {
// //       final extra = _parseExtra(event);
// //       final callId =
// //           int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
// //
// //       // Prevent duplicate accept for the same call
// //       if (_lastAcceptedCallId == callId && callId > 0) {
// //         debugPrint('📞 CallKit: duplicate accept for callId=$callId, ignoring');
// //         return;
// //       }
// //       _lastAcceptedCallId = callId;
// //       final roomName = extra['room_name']?.toString() ?? '';
// //       final callType = extra['call_type']?.toString() ?? 'video';
// //       final chatId = int.tryParse(extra['chat_id']?.toString() ?? '');
// //       final callerId = int.tryParse(extra['caller_id']?.toString() ?? '');
// //       final callerName = extra['caller_name']?.toString() ?? '';
// //
// //       debugPrint(
// //           '📞 Accepted parsed: callId=$callId, room=$roomName, caller=$callerName');
// //
// //       WidgetsBinding.instance.addPostFrameCallback((_) {
// //         final navigator = navigatorGlobalKey.currentState;
// //         if (navigator == null) {
// //           debugPrint('📞 CallKit Accepted: navigator is null');
// //           return;
// //         }
// //
// //         navigator.pushNamed(
// //           videoCallRoute,
// //           arguments: {
// //             "otherUserId": callerId,
// //             "otherUserName": callerName,
// //             "chatId": chatId,
// //             "audioOnly": callType == "audio",
// //             "isIncoming": true,
// //             "callId": callId,
// //             "roomName": roomName,
// //             "backButton":false,
// //
// //           },
// //         );
// //       });
// //     } catch (e) {
// //       debugPrint('📞 CallKit Accepted error: $e');
// //     }
// //   }
// //
// //   /// User declined from CallKit UI
// //   /// User declined from CallKit UI
// //   void _onCallDeclined(CallEvent event) {
// //     debugPrint('📞 CallKit Declined: ${event.body}');
// //
// //     // Don't send call:decline if suppressed (joined, answered elsewhere, ended by caller)
// //     if (_suppressDecline) {
// //       debugPrint('📞 CallKit Declined: suppressed');
// //       _suppressDecline = false;
// //       return;
// //     }
// //
// //     try {
// //       final extra = _parseExtra(event);
// //       final callId =
// //           int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
// //       if (callId > 0) {
// //         SocketService.instance.callDecline(callId: callId);
// //         debugPrint('📞 CallKit Declined: sent socket decline for callId=$callId');
// //       }
// //     } catch (e) {
// //       debugPrint('📞 CallKit Declined error: $e');
// //     }
// //   }
// //
// //   void _onCallTimeout(CallEvent event) {
// //     debugPrint('📞 CallKit Timeout: ${event.body}');
// //
// //     // Dismiss CallKit — suppress the decline event it triggers
// //     _suppressDecline = true;
// //     FlutterCallkitIncoming.endAllCalls();
// //     // Server handles timeout via call:missed — no need to send call:decline
// //   }
// //
// //   void _onCallEnded(CallEvent event) {
// //     // debugPrint('📞 CallKit Ended: ${event.body}');
// //     //
// //     // // Ensure CallKit notification is fully dismissed
// //     // FlutterCallkitIncoming.endAllCalls();
// //     // try {
// //     //   final extra = _parseExtra(event);
// //     //   final callId =
// //     //       int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
// //     //   if (callId > 0) {
// //     //     SocketService.instance.callEnd(callId: callId);
// //     //     debugPrint('📞 CallKit Declined: sent socket decline for callId=$callId');
// //     //   }
// //     // } catch (e) {
// //     //   debugPrint('📞 CallKit Declined error: $e');
// //     // }
// //   }
// //
// //   /// User tapped "Call back" from missed call notification
// //   void _onCallCallback(CallEvent event) {
// //     debugPrint('📞 CallKit Callback: ${event.body}');
// //     // TODO: Initiate a call back to the caller
// //   }
// //
// //   /// Parse extra safely — CallKit serializes all values as strings
// //   Map<String, dynamic> _parseExtra(CallEvent event) {
// //     try {
// //       final body = event.body;
// //       if (body is Map && body.containsKey('extra')) {
// //         final extra = body['extra'];
// //         if (extra is Map<String, dynamic>) return extra;
// //         if (extra is Map) return Map<String, dynamic>.from(extra);
// //       }
// //     } catch (e) {
// //       debugPrint('📞 _parseExtra error: $e');
// //     }
// //     return {};
// //   }
// //
// //   /// Convert an integer callId to a valid UUID string.
// //   /// iOS CallKit requires UUID format — "304" is not valid and causes a crash.
// //   static String _callIdToUuid(int callId) {
// //     final hex = callId.toRadixString(16).padLeft(12, '0');
// //     return '00000000-0000-4000-8000-$hex';
// //   }
// //
// //   static Future<void> endAllCalls({bool suppressDecline = false}) async {
// //     if (suppressDecline) _suppressDecline = true;
// //     await FlutterCallkitIncoming.endAllCalls();
// //   }
// // }
// import 'dart:io';
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_callkit_incoming/entities/android_params.dart';
// import 'package:flutter_callkit_incoming/entities/call_event.dart';
// import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
// import 'package:flutter_callkit_incoming/entities/ios_params.dart';
// import 'package:flutter_callkit_incoming/entities/notification_params.dart';
// import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
//
// import 'AppUtils/app_export_file.dart';
// import 'SocketService/socket_service.dart';
// import 'VideoCallScreen/Controller/video_call_controller.dart';
// import 'VideoCallScreen/call_helper.dart';
// import 'VideoCallScreen/calling_overlay.dart';
// import 'VideoCallScreen/jitsi_service.dart';
//
// class CallNotificationService {
//   static final CallNotificationService _instance = CallNotificationService._();
//
//   factory CallNotificationService() => _instance;
//
//   CallNotificationService._();
//
//   // State
//   static String? _voipToken;
//
//   static String? get voipToken => _voipToken;
//   static int? _lastShownCallId;
//   static DateTime? _lastShownTime;
//   static bool _suppressDecline = false;
//   static int? _lastAcceptedCallId; // ✅ FIXED: was missing
//   bool _isInitialized = false;
//
//   Future<void> init() async {
//     if (_isInitialized) return;
//     _isInitialized = true;
//
//     try {
//       // Permissions
//       await Future.wait([
//         FlutterCallkitIncoming.requestNotificationPermission({
//           "rationaleMessagePermission":
//               "Calls require notification permission.",
//           "postNotificationMessageRequired": "Enable notifications for calls.",
//         }),
//         FlutterCallkitIncoming.requestFullIntentPermission(),
//       ]);
//
//       // iOS VoIP token
//       if (Platform.isIOS) {
//         _voipToken = await FlutterCallkitIncoming.getDevicePushTokenVoIP();
//         debugPrint('📞 VoIP token: $_voipToken');
//       }
//
//       // ✅ SINGLE listener only — FIXED duplicate handlers
//       FlutterCallkitIncoming.onEvent.listen(_handleCallKitEvent);
//       // Listen for native CallKit End button (iOS system call UI)
//       // Listen for native CallKit End button (iOS system call UI)
//       if (Platform.isIOS) {
//         const MethodChannel('com.idxClient/callkit').setMethodCallHandler((
//           call,
//         ) async {
//           if (call.method == 'onCallKitEnd') {
//             final args = call.arguments as Map? ?? {};
//             final callId =
//                 int.tryParse(args['call_id']?.toString() ?? '0') ?? 0;
//             debugPrint('📞 Native CallKit End pressed — callId=$callId');
//             _onCallKitEndFromNative(callId);
//           }
//           else if (call.method == 'lockScreenAccept'||call.method =="onCallKitAccept") {
//             final args = Map<String, dynamic>.from(
//               call.arguments as Map? ?? {},
//             );
//             debugPrint('📞 Native CallKit Accept via MethodChannel: $args');
//
//             // Create synthetic CallEvent identical to plugin events
//             final extra = {
//               'call_id': args['call_id']?.toString() ?? '',
//               'caller_id': args['caller_id']?.toString() ?? '',
//               'caller_name': args['caller_name']?.toString() ?? '',
//               'room_name': args['room_name']?.toString() ?? '',
//               'call_type': args['call_type']?.toString() ?? 'video',
//               'chat_id': args['chat_id']?.toString() ?? '',
//             };
//
//             final syntheticEvent = CallEvent(
//               {'extra': extra}, // Matches plugin event.body structure
//               Event.actionCallAccept,
//             );
//
//             // Use EXACT same handler as plugin events
//             _handleAccept(syntheticEvent);
//           }
//           else if (call.method == 'onCallKitDecline') {
//             final args = call.arguments as Map? ?? {};
//             final callId =
//                 int.tryParse(args['call_id']?.toString() ?? '0') ?? 0;
//             debugPrint('📞 Native CallKit Decline — callId=$callId');
//             // Native decline is always user-initiated — never suppress it.
//             _suppressDecline = false;
//             if (callId > 0) {
//               SocketService.instance.callDecline(callId: callId);
//             }
//           }
//           else if (call.method == 'onCallBack') {
//             final args = Map<String, dynamic>.from(
//               call.arguments as Map? ?? {},
//             );
//             debugPrint('📞 Callback from Phone Recents: $args');
//             _onCallBackFromRecents(args);
//           }
//         });
//       }
//       debugPrint('📞 CallKit initialized');
//
//       // ✅ iOS terminated state: check if a call was accepted via CXProvider
//       // before the Flutter engine was ready
//       checkPendingAcceptedCall();
//     } catch (e) {
//       debugPrint('📞 CallKit init error: $e');
//     }
//   }
//
//   /// Called from native when user taps End on iOS CallKit system UI.
//   /// This is ALWAYS a user-initiated action — never suppress it.
//   /// Stray CXProvider transition events go through Flutter event handlers
//   /// (_handleDecline/_handleEnd), not through the native method channel.
//   void _onCallKitEndFromNative(int callId) {
//     debugPrint('📞 _onCallKitEndFromNative: callId=$callId');
//     _suppressDecline = false; // clear so subsequent events also pass through
//     if (callId > 0) {
//       SocketService.instance.callEnd(callId: callId);
//     }
//     // Hang up Jitsi
//     JitsiService().hangUp();
//   }
//
//   /// ✅ SINGLE EVENT HANDLER — no more duplicates
//   void _handleCallKitEvent(CallEvent? event) {
//     if (event == null) return;
//     debugPrint('📞 Event: ${event.event}');
//
//     switch (event.event) {
//       case Event.actionCallIncoming:
//         debugPrint('📞 Incoming call displayed');
//         break;
//       case Event.actionCallStart:
//         debugPrint('📞 Outgoing call started');
//         break;
//       case Event.actionCallAccept:
//         _handleAccept(event); // ✅ Use single handler
//         break;
//       case Event.actionCallDecline:
//         _handleDecline(event);
//         break;
//       case Event.actionCallTimeout:
//         _handleTimeout();
//         break;
//       case Event.actionCallEnded:
//         _handleEnd(event);
//         break;
//       case Event.actionDidUpdateDevicePushTokenVoip:
//         _voipToken = event.body?['deviceTokenVoIP'] as String?;
//         break;
//       case Event.actionCallCallback:
//         _handleCallback(event);
//         break;
//       default:
//         debugPrint('📞 Unhandled: ${event.event}');
//     }
//   }
//
//   /// ✅ Accept handler — navigates to VideoCallPage with retry for cold start
//   void _handleAccept(CallEvent event) {
//     final extra = _parseExtra(event);
//     final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
//
//     debugPrint('📞 _handleAccept: callId=$callId, extra=$extra');
//
//     // Validate callId
//     if (callId <= 0) {
//       debugPrint('📞 _handleAccept: invalid callId=$callId, cannot proceed');
//       return;
//     }
//
//     // Prevent duplicate
//     if (_lastAcceptedCallId == callId) {
//       debugPrint('📞 Duplicate accept: $callId');
//       return;
//     }
//     _lastAcceptedCallId = callId;
//
//     // Clear native pending data (prevents duplicate from _checkPendingAcceptedCall)
//     if (Platform.isIOS) {
//       const MethodChannel(
//         'com.idxClient/audio',
//       ).invokeMethod('getPendingCallExtra');
//     }
//
//     final roomName = extra['room_name'] ?? '';
//     final callerName = extra['caller_name'] ?? '';
//     final callerId = int.tryParse(extra['caller_id'] ?? '0');
//
//     debugPrint(
//       '📞 _handleAccept: room=$roomName, caller=$callerName, callerId=$callerId',
//     );
//
//     // Use global VideoCallController directly — no VideoCallPage needed.
//     // Jitsi native UI opens on its own when joinMeeting() is called.
//     try {
//       final ctx = navigatorGlobalKey.currentContext;
//       if (ctx != null) {
//         final controller = Provider.of<VideoCallController>(ctx, listen: false);
//         controller.configureCall(
//           callId: callId,
//           roomName: roomName,
//           otherUserId: callerId,
//           otherUserName: callerName,
//           chatId: int.tryParse(extra['chat_id'] ?? '0'),
//           audioOnly: extra['call_type'] == 'audio',
//           isIncoming: true,
//         );
//       } else {
//         debugPrint('📞 _handleAccept: no context, falling back to navigation');
//         _navigateToCallScreen(
//           callId: callId,
//           callerId: callerId,
//           callerName: callerName,
//           chatId: int.tryParse(extra['chat_id'] ?? '0'),
//           callType: extra['call_type'] ?? 'video',
//           roomName: roomName,
//         );
//       }
//     } catch (e) {
//       debugPrint(
//         '📞 _handleAccept: controller error=$e, falling back to navigation',
//       );
//       _navigateToCallScreen(
//         callId: callId,
//         callerId: callerId,
//         callerName: callerName,
//         chatId: int.tryParse(extra['chat_id'] ?? '0'),
//         callType: extra['call_type'] ?? 'video',
//         roomName: roomName,
//       );
//     }
//
//     // iOS: mark connected for Dynamic Island pill
//     if (Platform.isIOS && callId > 0) {
//       final hex = callId.toRadixString(16).padLeft(12, '0');
//       FlutterCallkitIncoming.setCallConnected('00000000-0000-4000-8000-$hex');
//     }
//
//     // Dismiss CallKit notification after accept — kills the 40s ring timer
//     // that would otherwise fire _handleTimeout → endAllCalls and drop the call.
//     _suppressDecline = true;
//   }
//
//   /// Mark an outgoing CallKit session as connected (iOS CXCallState.connected).
//   /// Use this the moment the Jitsi conference joins so the Dynamic Island pill
//   /// flips from "calling…" to the active call state with timer and audio bars.
//   static Future<void> setOutgoingCallConnected(int callId) async {
//     if (callId <= 0) return;
//     try {
//       await FlutterCallkitIncoming.setCallConnected(_callIdToUuid(callId));
//       debugPrint('📞 Outgoing CallKit connected: $callId');
//     } catch (e) {
//       debugPrint('📞 setOutgoingCallConnected error: $e');
//     }
//   }
//
//   /// Navigate with retry — handles cold start where navigator isn't ready yet
//   /// Configure call via controller with retry — handles cold start
//   void _navigateToCallScreen({
//     required int callId,
//     required int? callerId,
//     required String callerName,
//     required int? chatId,
//     required String callType,
//     required String roomName,
//     int attempt = 0,
//   }) {
//     final ctx = navigatorGlobalKey.currentContext;
//     if (ctx == null) {
//       if (attempt < 15) {
//         debugPrint('📞 Context null, retry ${attempt + 1}/15');
//         Future.delayed(const Duration(milliseconds: 500), () {
//           _navigateToCallScreen(
//             callId: callId,
//             callerId: callerId,
//             callerName: callerName,
//             chatId: chatId,
//             callType: callType,
//             roomName: roomName,
//             attempt: attempt + 1,
//           );
//         });
//       } else {
//         debugPrint('📞 Context still null after 15 retries — giving up');
//       }
//       return;
//     }
//
//     final controller = Provider.of<VideoCallController>(ctx, listen: false);
//     controller.configureCall(
//       callId: callId,
//       roomName: roomName,
//       otherUserId: callerId,
//       otherUserName: callerName,
//       chatId: chatId,
//       audioOnly: callType == 'audio',
//       isIncoming: true,
//     );
//     debugPrint('📞 Configured call via controller: $callId');
//   }
//
//   /// Killed-state recovery: the user accepted the call before the Dart
//   /// broadcast listener was ready, so the event was dropped.
//   /// Two recovery paths:
//   ///   1. iOS UserDefaults — onAccept saves call data natively
//   ///   2. Plugin activeCalls() — check "accepted" or "isAccepted" flags
//   Future<void> checkPendingAcceptedCall() async {
//     try {
//       // Path 1: iOS UserDefaults (most reliable for killed state)
//       if (Platform.isIOS) {
//         const channel = MethodChannel('com.idxClient/audio');
//         final pending = await channel.invokeMethod('getPendingCallExtra');
//         if (pending is Map && pending.isNotEmpty) {
//           final extra = Map<String, dynamic>.from(pending);
//           final callId = int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
//           if (callId > 0) {
//             debugPrint('📞 Pending call from UserDefaults: $callId');
//             _lastAcceptedCallId = callId;
//             _navigateToCallScreen(
//               callId: callId,
//               callerId: int.tryParse(extra['caller_id']?.toString() ?? '0'),
//               callerName: extra['caller_name']?.toString() ?? '',
//               chatId: int.tryParse(extra['chat_id']?.toString() ?? '0'),
//               callType: extra['call_type']?.toString() ?? 'video',
//               roomName: extra['room_name']?.toString() ?? '',
//             );
//             return;
//           }
//         }
//       }
//
//       // Path 2: Plugin activeCalls() — field is "accepted" or "isAccepted"
//       final activeCalls = await FlutterCallkitIncoming.activeCalls();
//       if (activeCalls is List && activeCalls.isNotEmpty) {
//         for (final call in activeCalls) {
//           if (call is! Map) continue;
//           final isAccepted =
//               call['accepted'] == true || call['isAccepted'] == true;
//           if (!isAccepted) continue;
//
//           final extra = call['extra'] as Map? ?? {};
//           final callId = int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
//           if (callId > 0) {
//             debugPrint('📞 Pending call from activeCalls: $callId');
//             _lastAcceptedCallId = callId;
//             _navigateToCallScreen(
//               callId: callId,
//               callerId: int.tryParse(extra['caller_id']?.toString() ?? '0'),
//               callerName: extra['caller_name']?.toString() ?? '',
//               chatId: int.tryParse(extra['chat_id']?.toString() ?? '0'),
//               callType: extra['call_type']?.toString() ?? 'video',
//               roomName: extra['room_name']?.toString() ?? '',
//             );
//             return;
//           }
//         }
//       }
//     } catch (e) {
//       debugPrint('📞 Check pending call error: $e');
//     }
//   }
//
//   void _handleDecline(CallEvent event) {
//     if (_suppressDecline) {
//       _suppressDecline = false;
//       return;
//     }
//
//     final extra = _parseExtra(event);
//     final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
//     if (callId > 0) {
//       SocketService.instance.callDecline(callId: callId);
//     }
//   }
//
//   void _handleTimeout() {
//     // Don't timeout if Jitsi is already in a call — the CallKit timer
//     // may fire late after accept if endAllCalls wasn't called in time.
//     if (JitsiService().isInCall) {
//       debugPrint('📞 CallKit timeout ignored — Jitsi call in progress');
//       return;
//     }
//     _suppressDecline = true;
//     FlutterCallkitIncoming.endAllCalls();
//   }
//
//   /// Called from native when user taps a call in iPhone Phone app Recents
//   void _onCallBackFromRecents(Map<String, dynamic> args) {
//     final callerId = int.tryParse(args['caller_id']?.toString() ?? '0') ?? 0;
//     final callerName = args['caller_name']?.toString() ?? '';
//     final chatId = int.tryParse(args['chat_id']?.toString() ?? '0') ?? 0;
//     final audioOnly = args['call_type'] != 'video';
//
//     if (callerId <= 0) {
//       debugPrint('📞 Callback: no caller_id, cannot start call');
//       return;
//     }
//
//     debugPrint('📞 Starting callback: callerId=$callerId, name=$callerName');
//     final ctx = navigatorGlobalKey.currentContext;
//
//     if (ctx != null) {
//       CallHelper.startCall(
//         context: ctx,
//         chatId: chatId,
//         otherUserId: callerId,
//         otherUserName: callerName,
//         audioOnly: audioOnly,
//       );
//     }
//   }
//
//   void _handleEnd(CallEvent event) {
//     // final extra = _parseExtra(event);
//     // final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
//     //
//     // SocketService.instance.callLeave(callId: callId);
//     // FlutterCallkitIncoming.endAllCalls();
//     // Do NOT call endAllCalls() here — on iOS, actionCallEnded fires
//     // during the accept flow, and ending calls prematurely prevents
//     // iOS from bringing the app to foreground.
//     // CallKit sessions are ended by VideoCallController when the actual call ends.
//     debugPrint('📞 CallKit ended_handleEnd  event');
//   }
//
//   void _handleCallback(CallEvent event) {
//     debugPrint('📞 Callback requested');
//   }
//
//   /// Show incoming call — works on lock screen
//   static Future<void> showIncomingCallNotification({
//     required int callId,
//     required String callerName,
//     required String roomName,
//     String callType = "video",
//     String? callerAvatar,
//     int? chatId,
//     int? callerId,
//   }) async {
//     _suppressDecline = false;
//
//     // Deduplicate
//     final now = DateTime.now();
//     if (_lastShownCallId == callId &&
//         _lastShownTime != null &&
//         now.difference(_lastShownTime!).inSeconds < 5) {
//       return;
//     }
//     _lastShownCallId = callId;
//     _lastShownTime = now;
//
//     final params = CallKitParams(
//       id: _callIdToUuid(callId),
//       nameCaller: callerName,
//       headers: {
//         'call_id': callId.toString(),
//         'room_name': roomName,
//         'call_type': callType == "audio" ? 0 : 1,
//         'chat_id': chatId?.toString() ?? '',
//         'caller_id': callerId?.toString() ?? '',
//         'caller_name': callerName,
//       },
//       appName: 'IDX Client',
//       avatar: callerAvatar?.startsWith('http') == true ? callerAvatar : null,
//       handle: callerName,
//       type: callType == "audio" ? 0 : 1,
//       duration: 40000,
//       textAccept: 'Accept',
//       textDecline: 'Decline',
//       // missedCallNotification: NotificationParams(
//       //   showNotification: true,
//       //   isShowCallback: true,
//       //   subtitle: 'Missed call from $callerName',
//       //
//       // ),
//       extra: {
//         'call_id': callId.toString(),
//         'room_name': roomName,
//         'call_type': callType,
//         'chat_id': chatId?.toString() ?? '',
//         'caller_id': callerId?.toString() ?? '',
//         'caller_name': callerName,
//       },
//       android: AndroidParams(
//         isCustomNotification: true,
//         isShowLogo: false,
//         // Android: file must be in android/app/src/main/res/raw/phone_to_phone.mp3
//         // Use the resource name without extension
//         ringtonePath: 'phone_to_phone',
//         backgroundColor: '#0955fa',
//         actionColor: '#4CAF50',
//         isShowFullLockedScreen: true, // ✅ Lock screen support
//       ),
//       ios: IOSParams(
//         iconName: 'CallKitLogo',
//         handleType: 'generic',
//
//         supportsVideo: true,
//         maximumCallGroups: 1,
//         maximumCallsPerCallGroup: 1,
//         supportsDTMF: false,
//         supportsHolding: false,
//         supportsGrouping: false,
//         supportsUngrouping: false,
//         audioSessionMode: 'default',
//         audioSessionActive: true,
//         audioSessionPreferredSampleRate: 44100.0,
//         audioSessionPreferredIOBufferDuration: 0.005,
//         configureAudioSession: true,
//         // iOS CallKit requires .caf file in the app bundle (not Flutter assets).
//         // File must be added to Runner target in Xcode.
//         ringtonePath: 'phone_to_phone',
//       ),
//       callingNotification: const NotificationParams(
//         showNotification: false,
//         isShowCallback: false,
//       ),
//     );
//
//     try {
//       await FlutterCallkitIncoming.showCallkitIncoming(params);
//       debugPrint('📞 Call shown: $callId');
//     } catch (e) {
//       debugPrint('📞 Show error: $e');
//     }
//   }
//
//   static Map<String, dynamic> _parseExtra(CallEvent event) {
//     try {
//       final body = event.body;
//       final extra = body?['extra'] as Map?;
//       return extra?.map((k, v) => MapEntry(k, v?.toString())) ?? {};
//     } catch (e) {
//       return {};
//     }
//   }
//
//   static String _callIdToUuid(int callId) {
//     final hex = callId.toRadixString(16).padLeft(12, '0');
//     return '00000000-0000-4000-8000-$hex';
//   }
//
//   /// Hide the CallKit incoming-call notification without sending a decline/end
//   /// event. Use this on Android right after Jitsi joins so the ring-duration
//   /// timer can't auto-cut the call and the notification tray only shows
//   /// Jitsi's ongoing-meeting entry.
//   static Future<void> hideCallkitIncoming(int callId) async {
//     if (callId <= 0) return;
//     try {
//       _suppressDecline = true;
//       await FlutterCallkitIncoming.hideCallkitIncoming(
//         CallKitParams(
//           id: _callIdToUuid(callId),
//           callingNotification: const NotificationParams(
//             showNotification: true,
//             isShowCallback: false,
//           ),
//         ),
//       );
//       debugPrint('📞 CallKit incoming hidden: $callId');
//     } catch (e) {
//       debugPrint('📞 hideCallkitIncoming error: $e');
//     }
//   }
//
//   /// Reset suppress flag — call after any call ends to prevent
//   /// stale suppress from swallowing the next call's decline.
//   static void resetSuppressDecline() {
//     _suppressDecline = false;
//     _lastShownCallId = null;
//     _lastShownTime = null;
//   }
//
//   static Future<void> endAllCalls({bool suppressDecline = false}) async {
//     if (suppressDecline) _suppressDecline = true;
//     await FlutterCallkitIncoming.endAllCalls();
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_callkit_incoming/entities/android_params.dart';
import 'package:flutter_callkit_incoming/entities/call_event.dart';
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/entities/ios_params.dart';
import 'package:flutter_callkit_incoming/entities/notification_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

import 'AppUtils/app_export_file.dart';
import 'SocketService/socket_service.dart';
import 'SocketService/call_rest_fallback.dart';
import 'VideoCallScreen/Controller/video_call_controller.dart';
import 'VideoCallScreen/call_helper.dart';
import 'VideoCallScreen/calling_overlay.dart';
import 'VideoCallScreen/jitsi_service.dart';
import 'call_coordinator.dart';

class CallNotificationService with WidgetsBindingObserver {
  static final CallNotificationService _instance = CallNotificationService._();

  factory CallNotificationService() => _instance;

  CallNotificationService._();

  // When accept happens on lock screen, Flutter engine can be up but
  // navigator context is still null for a short time. Queue the payload
  // and retry until context becomes available.
  Map<String, dynamic>? _pendingNativeAcceptArgs;

  // State
  static String? _voipToken;

  static String? get voipToken => _voipToken;
  static int? _lastShownCallId;
  static DateTime? _lastShownTime;
  static bool _suppressDecline = false;
  static int? _lastAcceptedCallId; // ✅ FIXED: was missing
  bool _isInitialized = false;

  /// After [endAllCalls] (server / programmatic), plugin + native can both
  /// report "decline"; skip duplicate [call:decline] to the socket in that window.
  static DateTime? _blockDeclineToSocketUntil;

  static bool _isWithinDeclineToSocketBlock() {
    if (_blockDeclineToSocketUntil == null) return false;
    if (DateTime.now().isAfter(_blockDeclineToSocketUntil!)) {
      _blockDeclineToSocketUntil = null;
      return false;
    }
    return true;
  }

  /// Dedup: Phone Recents tap can both persist `pending_tap_back` (consumed on
  /// resume) and emit [Event.actionCallStart] — avoid double [CallHelper.startCall].
  static DateTime? _lastRecentsStartDialAt;
  static int? _lastRecentsStartUserId;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Intentionally do NOT call checkPendingAcceptedCall() here.
    // CallCoordinator has its own resumed observer that runs dedup via
    // _lastHandledCallId before calling configureCall. Running it from here
    // too causes DOUBLE configureCall → DOUBLE Jitsi join.

    // On background → foreground transitions (iOS), re-drain the tap-back
    // UserDefaults record. AppDelegate.continueUserActivity persists
    // `pending_tap_back` on every Phone Recents tap, but the plugin's
    // live `Event.actionCallStart` over the event channel is unreliable
    // while the Flutter engine is suspended in the background. Re-running
    // the consumer on resume catches those. Native side's
    // `getPendingTapBack` clears atomically and discards stale (>60s)
    // records, so no double-start.
    if (state == AppLifecycleState.resumed && Platform.isIOS) {
      _consumePendingTapBack();
    }
  }

  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    // Register lifecycle observer for background/inactive → foreground recovery
    WidgetsBinding.instance.addObserver(this);

    if (Platform.isIOS) {
      try {
        const ch = MethodChannel('com.idxClient/audio');
        await ch.invokeMethod('setFlutterCallKitReady', true);
        debugPrint(
          '📞 iOS: native CallKit path coordinated for VoIP (see AppDelegate)',
        );
      } catch (e) {
        debugPrint('📞 setFlutterCallKitReady error: $e');
      }
    }

    try {
      // Permissions
      await Future.wait([
        FlutterCallkitIncoming.requestNotificationPermission({
          "rationaleMessagePermission":
              "Calls require notification permission.",
          "postNotificationMessageRequired": "Enable notifications for calls.",
        }),
        FlutterCallkitIncoming.requestFullIntentPermission(),
      ]);

      // iOS VoIP token
      if (Platform.isIOS) {
        _voipToken = await FlutterCallkitIncoming.getDevicePushTokenVoIP();
        debugPrint('📞 VoIP token: $_voipToken');
      }

      // ✅ SINGLE listener only — FIXED duplicate handlers
      FlutterCallkitIncoming.onEvent.listen(_handleCallKitEvent);

      // Cold-launch tap-back recovery: on killed-state Phone Recents tap,
      // the plugin fires ACTION_CALL_START before this listener attaches and
      // the event is lost. AppDelegate.continueUserActivity writes a pending
      // record to UserDefaults; consume it here as the fallback path.
      if (Platform.isIOS) {
        // Delay one frame so the navigator tree has had a chance to build;
        // _handleRecentsStartCall internally retries if context is still null.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _consumePendingTapBack();
          _consumePendingDecline();
          _consumePendingEnd();
        });
      }
      // Listen for native CallKit End button (iOS system call UI)
      // Listen for native CallKit End button (iOS system call UI)
      if (Platform.isIOS) {
        const MethodChannel('com.idxClient/callkit').setMethodCallHandler((
          call,
        ) async {
          if (call.method == 'onCallKitEnd') {
            final args = call.arguments as Map? ?? {};
            final callId =
                int.tryParse(args['call_id']?.toString() ?? '0') ?? 0;
            debugPrint('📞 Native CallKit End pressed — callId=$callId');
            _onCallKitEndFromNative(callId);
          } else if (call.method == 'lockScreenAccept' ||
              call.method == 'onLockScreenAccept' ||
              call.method == 'onCallKitAccept' ||
              call.method == "onCallAccepted") {
            final args = Map<String, dynamic>.from(
              call.arguments as Map? ?? {},
            );
            debugPrint('📞 Native CallKit Accept via MethodChannel: $args');
            _suppressDecline = true;

            // Create synthetic CallEvent identical to plugin events
            final extra = {
              'call_id': args['call_id']?.toString() ?? '',
              'caller_id': args['caller_id']?.toString() ?? '',
              'caller_name': args['caller_name']?.toString() ?? '',
              'room_name': args['room_name']?.toString() ?? '',
              'call_type': args['call_type']?.toString() ?? 'video',
              'chat_id': args['chat_id']?.toString() ?? '',
            };

            final syntheticEvent = CallEvent(
              {'extra': extra}, // Matches plugin event.body structure
              Event.actionCallAccept,
            );

            // Use EXACT same handler as plugin events
            CallCoordinator.instance.handleNativeAcceptArgs(extra);
          } else if (call.method == 'onCallKitDecline') {
            final args = call.arguments as Map? ?? {};
            final callId =
                int.tryParse(args['call_id']?.toString() ?? '0') ?? 0;
            if (_isWithinDeclineToSocketBlock() || _suppressDecline) {
              debugPrint(
                '📞 Native CallKit Decline — skipped (programmatic endAllCalls; '
                'not user decline) callId=$callId',
              );
              if (_suppressDecline) {
                _suppressDecline = false;
              }
              return;
            }
            debugPrint('📞 Native CallKit Decline — callId=$callId');
            if (callId > 0) {
              SocketService.instance.callDecline(callId: callId);
            }
          } else if (call.method == 'onAudioSessionActivated') {
            // CallKit activated audio session — join Jitsi now.
            // This fires even from paused state, so it's the reliable
            // trigger for lock-screen accept where lifecycle doesn't change.
            final args = Map<String, dynamic>.from(
              call.arguments as Map? ?? {},
            );
            _pendingNativeAcceptArgs = args;
            _suppressDecline = true;
            CallCoordinator.instance.handleNativeAcceptArgs(args);
          } else if (call.method == 'onCallBack') {
            final args = Map<String, dynamic>.from(
              call.arguments as Map? ?? {},
            );
            debugPrint('📞 Callback from Phone Recents: $args');
            _onCallBackFromRecents(args);
          }
        });
      }
      debugPrint('📞 CallKit initialized');

      // NOTE: Do not call checkPendingAcceptedCall() here.
      // CallCoordinator.init() already runs recoverPendingAccept(reason: 'init')
      // with proper dedup via _lastHandledCallId. Calling from here too
      // causes double configureCall → double Jitsi join.
    } catch (e) {
      debugPrint('📞 CallKit init error: $e');
    }
  }

  /// Called from native when user taps End on iOS CallKit system UI.
  /// This is ALWAYS a user-initiated action — never suppress it.
  /// Stray CXProvider transition events go through Flutter event handlers
  /// (_handleDecline/_handleEnd), not through the native method channel.
  // Feedback-loop protection for the CallKit End teardown.
  //
  // Problem: _onCallKitEndFromNative calls JitsiService().hangUp() which
  // invokes the endAllCallKitCalls method channel → plugin.endAllCalls()
  // → plugin emits Event.actionCallEnded for every call it closes → the
  // plugin listener routes that right back through _handleEnd → this
  // function again. Without dedup, the handler re-enters dozens of times,
  // each round firing another `plugin.endAllCalls`, yielding:
  //   - flood of "📞 CallKit Event.actionCallEnded — callId=0"
  //   - CallKit error 4 (requesttransaction — already-ended call)
  //   - Session deactivation failed -12988
  //
  // Strategy: suppress re-entry within a 2-second window. The FIRST call
  // does the real teardown; subsequent calls from the plugin echo become
  // no-ops. 2 seconds is comfortably longer than the worst-case round-trip
  // of endAllCalls()→ACTION_CALL_ENDED→onEvent and shorter than the user
  // could reasonably place another real call.
  static DateTime? _lastEndHandledAt;

  void _onCallKitEndFromNative(int callId) {
    // Second guard: if there is no active call (controller idle + callId
    // not meaningful + Jitsi not in call), the spurious event carries no
    // teardown work — skip without touching anything.
    if (callId <= 0 && !JitsiService().isInCall) {
      final ctx = navigatorGlobalKey.currentContext;
      if (ctx != null) {
        final controller = Provider.of<VideoCallController>(ctx, listen: false);
        if (controller.callId == null &&
            (controller.status == CallStatus.idle ||
                controller.status == CallStatus.ended)) {
          debugPrint(
            '📞 _onCallKitEndFromNative: no active call, skipping '
            '(loop guard)',
          );
          return;
        }
      }
    }

    debugPrint(
      '📞 _onCallKitEndFromNative: callId=$callId (performing teardown)',
    );
    _suppressDecline = false;
    if (callId > 0) {
      SocketService.instance.callEnd(callId: callId);
    }
    // Hang up Jitsi
    JitsiService().hangUp();
    // Reset VideoCallController so the app doesn't show a stale active call
    final ctx = navigatorGlobalKey.currentContext;
    if (ctx != null) {
      final controller = Provider.of<VideoCallController>(ctx, listen: false);
      if (controller.callId == callId || callId <= 0) {
        controller.leaveCall();
      }
    }
    // Dismiss calling overlay
    CallingOverlay.dismiss();
  }

  /// ✅ SINGLE EVENT HANDLER — no more duplicates
  void _handleCallKitEvent(CallEvent? event) {
    if (event == null) return;
    debugPrint('📞 Event: ${event.event}');
    switch (event.event) {
      case Event.actionCallIncoming:
        debugPrint(
          '📲 [CALLKIT_LAUNCH] flutter | onEvent | actionCallIncoming (plugin reported incoming UI) | body=${event.body}',
        );
        break;

      case Event.actionCallStart:
        debugPrint(
          '📲 [CALLKIT_LAUNCH] flutter | onEvent | actionCallStart (outgoing / Recents) | body=${event.body}',
        );
        // Fired when user taps a Phone Recents entry; native side reports via
        // plugin.startCall. iOS only — same path as _consumePendingTapBack.
        if (Platform.isIOS) {
          unawaited(_handleRecentsStartCall(event));
        }
        break;
      case Event.actionCallAccept:
        _suppressDecline = true;
        // Forward to CallCoordinator so accept is handled consistently
        CallCoordinator.instance.handlePluginAccept(event);
        break;
      case Event.actionCallDecline:
        _handleDecline(event);
        CallingOverlay.dismiss();
        break;
      case Event.actionCallTimeout:
        _handleTimeout();
        break;
      case Event.actionCallEnded:
        _handleEnd(event);
        break;
      case Event.actionDidUpdateDevicePushTokenVoip:
        // iOS has issued / re-issued the VoIP push token. This usually
        // arrives 2–10 seconds after PKPushRegistry is set up (i.e. on
        // cold launch). If the user logged in BEFORE this event fired,
        // the backend was posted `voip_token: null` at login and has no
        // way to push VoIP calls to this device.
        //
        // ⚠ ACTION REQUIRED: if you see this log but backend still doesn't
        // know about the token, add a "PATCH /user/voip_token" endpoint
        // and call it from here so the backend's stored token stays fresh.
        final newToken = event.body?['deviceTokenVoIP'] as String?;
        final changed = _voipToken != newToken;
        _voipToken = newToken;
        debugPrint(
          '📞 VoIP token updated: token=${newToken == null ? "null" : "${newToken.substring(0, 8)}…"} '
          'changed=$changed',
        );
        break;
      case Event.actionCallCallback:
        unawaited(_handleCallback(event));
        break;
      default:
        debugPrint('📞 Unhandled: ${event.event}');
    }
  }

  /// ✅ Accept handler — navigates to VideoCallPage with retry for cold start
  void _handleAccept(CallEvent event) {
    final extra = _parseExtra(event);
    final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;

    debugPrint('📞 _handleAccept: callId=$callId, extra=$extra');

    // Validate callId
    if (callId <= 0) {
      debugPrint('📞 _handleAccept: invalid callId=$callId, cannot proceed');
      return;
    }

    // Prevent duplicate
    if (_lastAcceptedCallId == callId) {
      debugPrint('📞 Duplicate accept: $callId');
      return;
    }
    _lastAcceptedCallId = callId;

    // Clear native pending data (prevents duplicate from _checkPendingAcceptedCall)
    if (Platform.isIOS) {
      const MethodChannel(
        'com.idxClient/audio',
      ).invokeMethod('getPendingCallExtra');
    }

    final roomName = extra['room_name'] ?? '';
    final callerName = extra['caller_name'] ?? '';
    final callerId = int.tryParse(extra['caller_id'] ?? '0');

    debugPrint(
      '📞 _handleAccept: room=$roomName, caller=$callerName, callerId=$callerId',
    );

    // Use global VideoCallController directly — no VideoCallPage needed.
    // Jitsi native UI opens on its own when joinMeeting() is called.
    try {
      final ctx = navigatorGlobalKey.currentContext;
      if (ctx != null) {
        final controller = Provider.of<VideoCallController>(ctx, listen: false);
        controller.configureCall(
          callId: callId,
          roomName: roomName,
          otherUserId: callerId,
          otherUserName: callerName,
          chatId: int.tryParse(extra['chat_id'] ?? '0'),
          audioOnly: extra['call_type'] == 'audio',
          isIncoming: true,
        );
      } else {
        debugPrint('📞 _handleAccept: no context, falling back to navigation');
        _navigateToCallScreen(
          callId: callId,
          callerId: callerId,
          callerName: callerName,
          chatId: int.tryParse(extra['chat_id'] ?? '0'),
          callType: extra['call_type'] ?? 'video',
          roomName: roomName,
        );
      }
    } catch (e) {
      debugPrint(
        '📞 _handleAccept: controller error=$e, falling back to navigation',
      );
      _navigateToCallScreen(
        callId: callId,
        callerId: callerId,
        callerName: callerName,
        chatId: int.tryParse(extra['chat_id'] ?? '0'),
        callType: extra['call_type'] ?? 'video',
        roomName: roomName,
      );
    }

    // iOS: mark connected for Dynamic Island pill
    if (Platform.isIOS && callId > 0) {
      final hex = callId.toRadixString(16).padLeft(12, '0');
      FlutterCallkitIncoming.setCallConnected('00000000-0000-4000-8000-$hex');
    }

    // Dismiss CallKit notification after accept — kills the 40s ring timer
    // that would otherwise fire _handleTimeout → endAllCalls and drop the call.
    _suppressDecline = true;
  }

  /// Mark an outgoing CallKit session as connected (iOS CXCallState.connected).
  /// Use this the moment the Jitsi conference joins so the Dynamic Island pill
  /// flips from "calling…" to the active call state with timer and audio bars.
  static Future<void> setOutgoingCallConnected(int callId) async {
    if (callId <= 0) return;
    try {
      await FlutterCallkitIncoming.setCallConnected(_callIdToUuid(callId));
      debugPrint('📞 Outgoing CallKit connected: $callId');
    } catch (e) {
      debugPrint('📞 setOutgoingCallConnected error: $e');
    }
  }

  /// Navigate with retry — handles cold start where navigator isn't ready yet
  /// Configure call via controller with retry — handles cold start
  void _navigateToCallScreen({
    required int callId,
    required int? callerId,
    required String callerName,
    required int? chatId,
    required String callType,
    required String roomName,
    int attempt = 0,
  }) {
    final ctx = navigatorGlobalKey.currentContext;
    if (ctx == null) {
      if (attempt < 15) {
        debugPrint('📞 Context null, retry ${attempt + 1}/15');
        Future.delayed(const Duration(milliseconds: 500), () {
          _navigateToCallScreen(
            callId: callId,
            callerId: callerId,
            callerName: callerName,
            chatId: chatId,
            callType: callType,
            roomName: roomName,
            attempt: attempt + 1,
          );
        });
      } else {
        debugPrint('📞 Context still null after 15 retries — giving up');
      }
      return;
    }

    final controller = Provider.of<VideoCallController>(ctx, listen: false);
    controller.configureCall(
      callId: callId,
      roomName: roomName,
      otherUserId: callerId,
      otherUserName: callerName,
      chatId: chatId,
      audioOnly: callType == 'audio',
      isIncoming: true,
    );
    debugPrint('📞 Configured call via controller: $callId');
  }

  /// Killed-state recovery: the user accepted the call before the Dart
  /// broadcast listener was ready, so the event was dropped.
  /// Two recovery paths:
  ///   1. iOS UserDefaults — onAccept saves call data natively
  ///   2. Plugin activeCalls() — check "accepted" or "isAccepted" flags
  Future<void> checkPendingAcceptedCall() async {
    try {
      // Path 1: iOS UserDefaults (most reliable for killed state)
      if (Platform.isIOS) {
        const channel = MethodChannel('com.idxClient/audio');
        final pending = await channel.invokeMethod('getPendingCallExtra');
        if (pending is Map && pending.isNotEmpty) {
          final extra = Map<String, dynamic>.from(pending);
          final callId = int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
          if (callId > 0) {
            debugPrint('📞 Pending call from UserDefaults: $callId');
            _lastAcceptedCallId = callId;
            _navigateToCallScreen(
              callId: callId,
              callerId: int.tryParse(extra['caller_id']?.toString() ?? '0'),
              callerName: extra['caller_name']?.toString() ?? '',
              chatId: int.tryParse(extra['chat_id']?.toString() ?? '0'),
              callType: extra['call_type']?.toString() ?? 'video',
              roomName: extra['room_name']?.toString() ?? '',
            );
            return;
          }
        }
      }

      // Path 2: Plugin activeCalls() — field is "accepted" or "isAccepted"
      final activeCalls = await FlutterCallkitIncoming.activeCalls();
      if (activeCalls is List && activeCalls.isNotEmpty) {
        for (final call in activeCalls) {
          if (call is! Map) continue;
          final isAccepted =
              call['accepted'] == true || call['isAccepted'] == true;
          if (!isAccepted) continue;

          final extra = call['extra'] as Map? ?? {};
          final callId = int.tryParse(extra['call_id']?.toString() ?? '0') ?? 0;
          if (callId > 0) {
            debugPrint('📞 Pending call from activeCalls: $callId');
            _lastAcceptedCallId = callId;
            _navigateToCallScreen(
              callId: callId,
              callerId: int.tryParse(extra['caller_id']?.toString() ?? '0'),
              callerName: extra['caller_name']?.toString() ?? '',
              chatId: int.tryParse(extra['chat_id']?.toString() ?? '0'),
              callType: extra['call_type']?.toString() ?? 'video',
              roomName: extra['room_name']?.toString() ?? '',
            );
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('📞 Check pending call error: $e');
    }
  }

  void _handleDecline(CallEvent event) {
    if (_isWithinDeclineToSocketBlock()) {
      debugPrint('📞 _handleDecline: skip (teardown block after server end)');
      return;
    }
    if (_suppressDecline) {
      _suppressDecline = false;
      return;
    }

    final extra = _parseExtra(event);
    final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
    if (CallCoordinator.instance.shouldSuppressDeclineFor(callId)) {
      debugPrint('📞 _handleDecline: suppressed (post-accept) callId=$callId');
      return;
    }
    if (callId > 0) {
      unawaited(
        markIosCallEndedForLateVoip(<String, dynamic>{'call_id': callId}),
      );
      SocketService.instance.callDecline(callId: callId);
    }
  }

  void _handleTimeout() {
    // Don't timeout if Jitsi is already in a call — the CallKit timer
    // may fire late after accept if endAllCalls wasn't called in time.
    if (JitsiService().isInCall) {
      debugPrint('📞 CallKit timeout ignored — Jitsi call in progress');
      return;
    }
    _suppressDecline = true;
    FlutterCallkitIncoming.endAllCalls();
  }

  /// User tapped "Call back" from missed call notification

  /// Called from native when user taps a call in iPhone Phone app Recents
  void _onCallBackFromRecents(Map<String, dynamic> args) {
    // Tier 4 fallback from native — iOS returned an opaque handle we couldn't
    // resolve. Open the app's call history screen so user can pick manually.
    if (args['open_recents'] == true) {
      debugPrint(
        '📞 Callback: native could not resolve caller — opening Recents',
      );
      _navigateToCallHistory();
      return;
    }

    final callerId = int.tryParse(args['caller_id']?.toString() ?? '0') ?? 0;
    final callerName = args['caller_name']?.toString() ?? '';
    final chatId = int.tryParse(args['chat_id']?.toString() ?? '0') ?? 0;
    final audioOnly = args['call_type'] != 'video';

    if (callerId <= 0) {
      debugPrint('📞 Callback: no caller_id, opening Recents as fallback');
      _navigateToCallHistory();
      return;
    }

    debugPrint('📞 Starting callback: callerId=$callerId, name=$callerName');
    final ctx = navigatorGlobalKey.currentContext;

    if (ctx != null) {
      CallHelper.startCall(
        context: ctx,
        chatId: chatId,
        otherUserId: callerId,
        otherUserName: callerName,
        audioOnly: audioOnly,
      );
    }
  }

  /// Navigate to the app's call history screen when tap-back can't resolve
  /// a specific caller (common on iOS 14+ due to handle anonymization).
  void _navigateToCallHistory() {
    final navigator = navigatorGlobalKey.currentState;
    if (navigator == null) {
      debugPrint('📞 _navigateToCallHistory: navigator null, retry in 500ms');
      Future.delayed(const Duration(milliseconds: 500), _navigateToCallHistory);
      return;
    }
    // Use app's existing call history route if one exists; otherwise pop
    // back to home so user sees the chat/call list.
    navigator.popUntil((route) => route.isFirst);
  }

  void _handleEnd(CallEvent event) {
    final extra = _parseExtra(event);
    final callId = int.tryParse(extra['call_id'] ?? '0') ?? 0;
    debugPrint('📞 CallKit Event.actionCallEnded — callId=$callId');

    // Route through the single teardown implementation used by the native
    // method channel path (`_onCallKitEndFromNative`). This guarantees that
    // regardless of which route wins the race when the user taps End on
    // the iOS CallKit screen (plugin EventChannel vs AppDelegate.onEnd
    // method channel), we always:
    //   - emit `call:end` to the server so the remote is torn down
    //   - hang up Jitsi so local media stops immediately
    //   - reset VideoCallController state via leaveCall()
    //   - dismiss any lingering CallingOverlay
    //
    // Without this routing, if the plugin event arrived first, Jitsi kept
    // running after the user hit End on the native call screen — the user
    // would return to the app and find themselves still in a ghost call.
    _onCallKitEndFromNative(callId);
  }

  /// Fired when user taps a Phone Recents entry and AppDelegate calls
  /// plugin.startCall. Extract caller_id from handle `caller_<id>@idx.call`
  /// and initiate the outgoing call via CallHelper.
  /// Consumes a pending tap-back record persisted by
  /// AppDelegate.continueUserActivity. Called during `init()` on iOS so
  /// killed-state Phone Recents taps don't lose the ACTION_CALL_START event
  /// that fires before the Flutter EventChannel listener attaches.
  ///
  /// Idempotent: clears the native record before dispatching so retries
  /// don't double-start the outgoing call.
  Future<void> _consumePendingTapBack() async {
    if (!Platform.isIOS) return;
    try {
      const channel = MethodChannel('com.idxClient/audio');
      final pending = await channel.invokeMethod('getPendingTapBack');
      if (pending is! Map) return;

      final handle = pending['handle']?.toString() ?? '';
      final nameCaller = pending['nameCaller']?.toString() ?? '';
      final rawType = pending['type'];
      final type =
          rawType is int
              ? rawType
              : int.tryParse(rawType?.toString() ?? '1') ?? 1;

      if (handle.isEmpty) {
        await channel.invokeMethod('clearPendingTapBack');
        return;
      }

      debugPrint(
        '📞 Cold-launch tap-back recovered: handle=$handle, '
        'name=$nameCaller, type=$type',
      );

      // Synthesize a CallEvent matching the plugin's ACTION_CALL_START body
      // so _handleRecentsStartCall treats it identically to the live event.
      final rawExtra = pending['extra'];
      final syntheticBody = <String, dynamic>{
        'handle': handle,
        'nameCaller': nameCaller,
        'type': type,
        if (rawExtra is Map) 'extra': rawExtra,
      };
      final synthetic = CallEvent(syntheticBody, Event.actionCallStart);
      await channel.invokeMethod('clearPendingTapBack');
      _handleRecentsStartCall(synthetic);
    } catch (e) {
      debugPrint('📞 _consumePendingTapBack error: $e');
    }
  }

  /// Cold-launch recovery for killed-state lock-screen declines.
  ///
  /// When the user taps Decline on the CallKit system UI while the app is
  /// killed, the fallback CXProvider in AppDelegate persists the intent to
  /// UserDefaults under `pending_decline_call` (since no
  /// FlutterViewController exists to receive the method-channel call).
  ///
  /// On this cold launch the socket is definitively not connected yet.
  /// Waiting 30s for the socket before falling back to REST would leave
  /// the caller ringing. So this path is REST-first: one HTTP round-trip,
  /// and only if that fails do we fall back to the socket queue (which
  /// has its own 30s TTL + REST backstop).
  ///
  /// Idempotent: the native side clears the record before returning it,
  /// so a retry on the same launch can't double-emit. The backend
  /// endpoints are also idempotent, so a double-delivery from REST +
  /// socket is tolerated.
  Future<void> _consumePendingDecline() async {
    if (!Platform.isIOS) return;
    try {
      const channel = MethodChannel('com.idxClient/audio');
      final pending = await channel.invokeMethod('getPendingDecline');
      if (pending is! Map) return;

      final callId = int.tryParse(pending['call_id']?.toString() ?? '0') ?? 0;
      if (callId <= 0) {
        await channel.invokeMethod('clearPendingDecline');
        return;
      }

      debugPrint(
        '📞 Cold-launch decline recovered: callId=$callId — '
        'trying REST first (socket is cold-starting)',
      );
      _suppressDecline = false;

      final restOk = await CallRestFallback.instance.decline(callId: callId);
      if (restOk) {
        debugPrint(
          '📞 Cold-launch decline: callId=$callId → delivered via REST',
        );
        return;
      }

      debugPrint(
        '📞 Cold-launch decline: callId=$callId → REST failed, falling '
        'back to socket queue',
      );
      SocketService.instance.callDecline(callId: callId);
    } catch (e) {
      debugPrint('📞 _consumePendingDecline error: $e');
    }
  }

  /// Cold-launch recovery for killed-state END of an accepted call.
  ///
  /// When the user accepts from the lock screen on a killed app and later
  /// taps End on the native CallKit UI, the fallback CXProvider in
  /// AppDelegate owns the call UUID (the plugin never did). Its
  /// CXEndCallAction handler now distinguishes end-of-accepted vs decline
  /// via `activeFallbackCall`; when Flutter isn't alive yet it persists
  /// `pending_end_call`, which we consume here.
  ///
  /// REST-first mirrors `_consumePendingDecline`: on a cold launch the
  /// socket is definitively not connected yet, so a single HTTP
  /// round-trip is faster than waiting 30s for the socket queue's TTL.
  /// Idempotent — native side clears the record before returning it, and
  /// the backend endpoint is idempotent.
  Future<void> _consumePendingEnd() async {
    if (!Platform.isIOS) return;
    try {
      const channel = MethodChannel('com.idxClient/audio');
      final pending = await channel.invokeMethod('getPendingEnd');
      if (pending is! Map) return;

      final callId = int.tryParse(pending['call_id']?.toString() ?? '0') ?? 0;
      if (callId <= 0) {
        await channel.invokeMethod('clearPendingEnd');
        return;
      }

      debugPrint(
        '📞 Cold-launch end recovered: callId=$callId — '
        'trying REST first (socket is cold-starting)',
      );

      final restOk = await CallRestFallback.instance.end(callId: callId);
      if (restOk) {
        debugPrint('📞 Cold-launch end: callId=$callId → delivered via REST');
        return;
      }

      debugPrint(
        '📞 Cold-launch end: callId=$callId → REST failed, falling '
        'back to socket queue',
      );
      SocketService.instance.callEnd(callId: callId);
    } catch (e) {
      debugPrint('📞 _consumePendingEnd error: $e');
    }
  }

  Future<void> _handleRecentsStartCall(CallEvent event) async {
    try {
      final body = event.body as Map? ?? {};
      final handle = body['handle']?.toString() ?? '';
      final nameCaller = body['nameCaller']?.toString() ?? '';
      final type = body['type']; // 0 = audio, 1 = video
      final audioOnly = type == 0 || type == '0';

      debugPrint(
        '📞 Recents tap: handle=$handle, name=$nameCaller, audioOnly=$audioOnly',
      );

      // Prefer digits-only handle (phoneNumber); legacy: caller_<id>@idx.call
      int? callerId;
      if (RegExp(r'^\d+$').hasMatch(handle) && handle.isNotEmpty) {
        callerId = int.tryParse(handle);
      } else if (handle.startsWith('caller_') && handle.endsWith('@idx.call')) {
        final idStr = handle
            .replaceFirst('caller_', '')
            .replaceFirst('@idx.call', '');
        callerId = int.tryParse(idStr);
      }

      // Fallback: plugin ACTION_CALL_START body includes [extra] from native
      // (AppDelegate sets caller_id when user taps Phone → Recents).
      if (callerId == null || callerId <= 0) {
        final rawExtra = body['extra'];
        if (rawExtra is Map) {
          callerId = int.tryParse(rawExtra['caller_id']?.toString() ?? '');
        }
      }

      if (callerId == null || callerId <= 0) {
        debugPrint('📞 Recents tap: no valid caller_id in handle=$handle');
        return;
      }

      // Enrich with chat_id + caller_name from native UserDefaults.
      // The plugin's startCall event only carries handle + type, so we need
      // to look up the rest from the last stored call info for this caller.
      int chatId = 0;
      String callerName = nameCaller;
      if (Platform.isIOS) {
        try {
          const channel = MethodChannel('com.idxClient/audio');
          final stored = await channel.invokeMethod(
            'getLastCallInfoForCaller',
            {'caller_id': '$callerId'},
          );
          if (stored is Map) {
            chatId = int.tryParse(stored['chat_id']?.toString() ?? '0') ?? 0;
            final storedName = stored['caller_name']?.toString() ?? '';
            if (storedName.isNotEmpty) callerName = storedName;
            debugPrint(
              '📞 Recents tap enriched: chat_id=$chatId, name=$callerName',
            );
          }
        } catch (e) {
          debugPrint('📞 Recents tap: enrichment failed: $e');
        }
      }

      final ctx = navigatorGlobalKey.currentContext;
      if (ctx == null) {
        debugPrint('📞 Recents tap: context null, retrying in 500ms');
        Future.delayed(const Duration(milliseconds: 500), () {
          _handleRecentsStartCall(event);
        });
        return;
      }

      // [Event.actionCallStart] is for *outgoing* (Recents / tap-back). In rare
      // plugin+CallKit races it can still fire while an *incoming* is ringing
      // to the same peer. Starting [CallHelper.startCall] then duplicates the
      // session; the server often ends/declines the original incoming.
      try {
        final vc = Provider.of<VideoCallController>(ctx, listen: false);
        if (vc.isIncoming == true &&
            vc.otherUserId == callerId &&
            (vc.status == CallStatus.ringing ||
                vc.status == CallStatus.connecting)) {
          debugPrint(
            '📞 Recents start skipped — incoming already active to user '
            '$callerId (ignoring spurious ACTION_CALL_START)',
          );
          return;
        }
      } catch (e) {
        debugPrint('📞 Recents tap: incoming-active check: $e');
      }

      // Dedup only once we are about to dial: placing this before context
      // (or before CallHelper) breaks the 500ms retry — the retry would be
      // incorrectly suppressed as a "duplicate" within 2s.
      final now = DateTime.now();
      if (CallNotificationService._lastRecentsStartUserId == callerId &&
          CallNotificationService._lastRecentsStartDialAt != null &&
          now.difference(CallNotificationService._lastRecentsStartDialAt!) <
              const Duration(seconds: 2)) {
        debugPrint('📞 Recents tap: dedup within 2s for user $callerId');
        return;
      }
      CallNotificationService._lastRecentsStartUserId = callerId;
      CallNotificationService._lastRecentsStartDialAt = now;

      CallHelper.startCall(
        context: ctx,
        chatId: chatId,
        otherUserId: callerId,
        otherUserName: callerName,
        audioOnly: audioOnly,
      );
    } catch (e) {
      debugPrint('📞 Recents tap error: $e');
    }
  }

  /// Fired when the user taps "Call Back" on a missed-call system
  /// notification (configured via `missedCallNotification.isShowCallback`
  /// in the incoming-call params). Treat it like an outgoing-call intent
  /// to the original caller.
  ///
  /// The event body carries the original CallKitParams including `extra`
  /// (our own fields: `caller_id`, `caller_name`, `chat_id`, `call_type`)
  /// and `handle` (the email-shaped "caller_<id>@idx.call" fallback).
  /// Uses the same dial path as Phone Recents tap-back.
  Future<void> _handleCallback(CallEvent event) async {
    debugPrint(
      '📞 Callback requested (missed call → Call Back): ${event.body}',
    );

    final extra = _parseExtra(event);

    // Primary: read caller_id / chat_id / name from the extras we stored
    // when the original incoming call was shown.
    int? callerId = int.tryParse(extra['caller_id']?.toString() ?? '');
    int chatId = int.tryParse(extra['chat_id']?.toString() ?? '') ?? 0;
    String callerName = extra['caller_name']?.toString() ?? '';
    final callType = extra['call_type']?.toString() ?? 'video';

    // Fallback: extras missing (push-originated missed call may not carry
    // them) — parse handle "caller_<id>@idx.call" shape.
    if (callerId == null || callerId <= 0) {
      final handle = event.body?['handle']?.toString() ?? '';
      if (RegExp(r'^\d+$').hasMatch(handle) && handle.isNotEmpty) {
        callerId = int.tryParse(handle);
      } else if (handle.startsWith('caller_') && handle.endsWith('@idx.call')) {
        final idStr = handle
            .replaceFirst('caller_', '')
            .replaceFirst('@idx.call', '');
        callerId = int.tryParse(idStr);
      }
    }

    if (callerId == null || callerId <= 0) {
      debugPrint('📞 Callback: no valid caller_id in event, aborting');
      return;
    }

    // Enrich missing chat_id / name from UserDefaults (populated by the
    // VoIP push handler in AppDelegate). Mirrors _handleRecentsStartCall.
    if (Platform.isIOS && (chatId == 0 || callerName.isEmpty)) {
      try {
        const channel = MethodChannel('com.idxClient/audio');
        final stored = await channel.invokeMethod('getLastCallInfoForCaller', {
          'caller_id': '$callerId',
        });
        if (stored is Map) {
          if (chatId == 0) {
            chatId = int.tryParse(stored['chat_id']?.toString() ?? '0') ?? 0;
          }
          if (callerName.isEmpty) {
            callerName = stored['caller_name']?.toString() ?? '';
          }
        }
      } catch (e) {
        debugPrint('📞 Callback: enrichment failed: $e');
      }
    }

    final ctx = navigatorGlobalKey.currentContext;
    if (ctx == null) {
      debugPrint('📞 Callback: context null, retrying in 500ms');
      Future.delayed(const Duration(milliseconds: 500), () {
        _handleCallback(event);
      });
      return;
    }

    CallHelper.startCall(
      context: ctx,
      chatId: chatId,
      otherUserId: callerId,
      otherUserName: callerName.isEmpty ? 'Unknown' : callerName,
      audioOnly: callType == 'audio',
    );
  }

  void _retryConfigureFromNativeAccept(
    Map<String, dynamic> args, {
    required int attempt,
  }) {
    final callId = int.tryParse(args['call_id']?.toString() ?? '0') ?? 0;
    if (callId <= 0) return;

    final ctx = navigatorGlobalKey.currentContext;
    if (ctx == null) {
      if (attempt < 20) {
        debugPrint(
          '📞 Native accept: context not ready, retry ${attempt + 1}/20',
        );
        Future.delayed(const Duration(milliseconds: 400), () {
          // Only retry if we still have a pending accept for the same call.
          final pendingCallId =
              int.tryParse(
                _pendingNativeAcceptArgs?['call_id']?.toString() ?? '0',
              ) ??
              0;
          if (pendingCallId == callId) {
            _retryConfigureFromNativeAccept(args, attempt: attempt + 1);
          }
        });
      } else {
        debugPrint('📞 Native accept: context still null, giving up');
      }
      return;
    }

    final controller = Provider.of<VideoCallController>(ctx, listen: false);
    final isSameConnectingCall =
        controller.callId == callId &&
        controller.status == CallStatus.connecting;
    if (isSameConnectingCall || JitsiService().isInCall) {
      debugPrint('📞 Native accept: duplicate for current call, skipping');
      _pendingNativeAcceptArgs = null;
      return;
    }

    if (controller.status != CallStatus.inCall) {
      debugPrint('📞 Native accept: configuring call from lock-screen payload');
      controller.configureCall(
        callId: callId,
        roomName: args['room_name']?.toString() ?? '',
        otherUserId: int.tryParse(args['caller_id']?.toString() ?? '0'),
        otherUserName: args['caller_name']?.toString() ?? '',
        chatId: int.tryParse(args['chat_id']?.toString() ?? '0'),
        audioOnly: args['call_type']?.toString() == 'audio',
        isIncoming: true,
      );
    }

    _pendingNativeAcceptArgs = null;
  }

  /// Show incoming call — works on lock screen
  static Future<void> showIncomingCallNotification({
    required int callId,
    required String callerName,
    required String roomName,
    String callType = "video",
    String? callerAvatar,
    int? chatId,
    int? callerId,
  }) async {
    debugPrint(
      '📲 [CALLKIT_LAUNCH] flutter | showIncomingCallNotification | '
      'callId=$callId callerId=$callerId name=$callerName',
    );
    _suppressDecline = false;
    _lastAcceptedCallId = null; // reset for new incoming call

    // Deduplicate
    final now = DateTime.now();
    if (_lastShownCallId == callId &&
        _lastShownTime != null &&
        now.difference(_lastShownTime!).inSeconds < 5) {
      return;
    }

    if (Platform.isIOS) {
      try {
        const ch = MethodChannel('com.idxClient/audio');
        final suppress = await ch.invokeMethod<bool>(
          'shouldSuppressDuplicateIncoming',
          <String, dynamic>{'call_id': callId},
        );
        if (suppress == true) {
          debugPrint(
            '📞 showIncoming: skip duplicate — CallKit from native VoIP (cold) '
            'already active for $callId',
          );
          return;
        }
      } catch (e) {
        debugPrint('📞 shouldSuppressDuplicateIncoming: $e');
      }
    }

    _lastShownCallId = callId;
    _lastShownTime = now;

    final params = CallKitParams(
      id: _callIdToUuid(callId),
      nameCaller: callerName,
      headers: {
        'call_id': callId.toString(),
        'room_name': roomName,
        'call_type': callType == "audio" ? 0 : 1,
        'chat_id': chatId?.toString() ?? '',
        'caller_id': callerId?.toString() ?? '',
        'caller_name': callerName,
      },
      appName: 'IDX Client',
      avatar: callerAvatar?.startsWith('http') == true ? callerAvatar : null,
      // Digits + phoneNumber: enables the system call action in Phone →
      // Recents. URI/generic handles are often not treated as redialable.
      handle: '${callerId ?? 0}',
      // normalHandle = 1: no AES blob in CXHandle (Recents stay readable).
      normalHandle: 1,
      type: callType == "audio" ? 0 : 1,
      duration: 40000,
      textAccept: 'Accept',
      textDecline: 'Decline',

      // iOS: missed-call banner with "Call back" — fires
      // [Event.actionCallCallback] → [_handleCallback] → [CallHelper.startCall].
      missedCallNotification:
          Platform.isIOS
              ? NotificationParams(
                showNotification: true,
                isShowCallback: true,
                subtitle: 'Missed call from $callerName',
                callbackText: 'Call back',
              )
              : null,
      extra: {
        'call_id': callId.toString(),
        'room_name': roomName,
        'call_type': callType,
        'chat_id': chatId?.toString() ?? '',
        'caller_id': callerId?.toString() ?? '',
        'caller_name': callerName,
      },
      android: AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        // Android: file must be in android/app/src/main/res/raw/phone_to_phone.mp3
        // Use the resource name without extension
        ringtonePath: 'phone_to_phone',
        backgroundColor: '#0955fa',
        actionColor: '#4CAF50',
        isShowFullLockedScreen: true, // ✅ Lock screen support
      ),
      ios: IOSParams(
        iconName: 'CallKitLogo',
        handleType: 'number',

        supportsVideo: true,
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
        // IMPORTANT: Let AppDelegate.onAccept manage the audio session.
        // When the plugin configures it, there's a tug-of-war between the
        // plugin's setCategory and our setEarpieceMode — speaker wins.
        configureAudioSession: false,

        // iOS CallKit requires .caf file in the app bundle (not Flutter assets).
        // File must be added to Runner target in Xcode.
        ringtonePath: 'phone_to_phone.caf',
      ),
      callingNotification: const NotificationParams(
        showNotification: false,
        isShowCallback: false,
      ),
    );

    try {
      debugPrint(
        '📲 [CALLKIT_LAUNCH] flutter | invoking FlutterCallkitIncoming.showCallkitIncoming | '
        'callId=$callId uuid=${_callIdToUuid(callId)}',
      );
      await FlutterCallkitIncoming.showCallkitIncoming(params);
      debugPrint(
        '📲 [CALLKIT_LAUNCH] flutter | showCallkitIncoming completed | callId=$callId',
      );
    } catch (e) {
      debugPrint('📞 Show error: $e');
    }
  }

  static Map<String, dynamic> _parseExtra(CallEvent event) {
    try {
      final body = event.body;
      final extra = body?['extra'] as Map?;
      return extra?.map((k, v) => MapEntry(k, v?.toString())) ?? {};
    } catch (e) {
      return {};
    }
  }

  static String _callIdToUuid(int callId) {
    final hex = callId.toRadixString(16).padLeft(12, '0');
    return '00000000-0000-4000-8000-$hex';
  }

  /// Hide the CallKit incoming-call notification without sending a decline/end
  /// event. Use this on Android right after Jitsi joins so the ring-duration
  /// timer can't auto-cut the call and the notification tray only shows
  /// Jitsi's ongoing-meeting entry.
  static Future<void> hideCallkitIncoming(int callId) async {
    if (callId <= 0) return;
    try {
      _suppressDecline = true;
      await FlutterCallkitIncoming.hideCallkitIncoming(
        CallKitParams(
          id: _callIdToUuid(callId),
          callingNotification: const NotificationParams(
            showNotification: true,
            isShowCallback: false,
          ),
        ),
      );
      debugPrint('📞 CallKit incoming hidden: $callId');
    } catch (e) {
      debugPrint('📞 hideCallkitIncoming error: $e');
    }
  }

  /// Reset suppress flag — call after any call ends to prevent
  /// stale suppress from swallowing the next call's decline.
  static void resetSuppressDecline() {
    _suppressDecline = false;
    _blockDeclineToSocketUntil = null;
    // Do NOT clear _lastAcceptedCallId here — it must persist to block
    // duplicate accepts. On iOS, both native onCallKitAccept AND Flutter
    // Event.actionCallAccept fire for the same call. The first one calls
    // configureCall → _resetCallState → resetSuppressDecline. If we clear
    // _lastAcceptedCallId here, the second accept is not blocked and
    // configureCall runs twice, sending duplicate call:accept to server.
    _lastShownCallId = null;
    _lastShownTime = null;
  }

  /// iOS: native VoIP / CallKit is already the ringing UI for this [callId]
  /// (same [UserDefaults] check as [showIncomingCallNotification]). When true, do
  /// not add [CallingOverlay] on top or it stacks after a tap when the Flutter
  /// side catches up.
  static Future<bool> shouldSkipCallingOverlayForActiveNativeCall(
    int callId,
  ) async {
    if (!Platform.isIOS || callId <= 0) return false;
    try {
      const ch = MethodChannel('com.idxClient/audio');
      final suppress = await ch.invokeMethod<bool>(
        'shouldSuppressDuplicateIncoming',
        <String, dynamic>{'call_id': callId},
      );
      return suppress == true;
    } catch (e) {
      debugPrint('📞 shouldSkipCallingOverlayForActiveNativeCall: $e');
      return false;
    }
  }

  /// End a single CallKit session derived from [callId] (plugin-visible UUID).
  static Future<void> endCallByCallId(int callId) async {
    if (callId <= 0) return;
    await markIosCallEndedForLateVoip(<String, dynamic>{'call_id': callId});
    try {
      await FlutterCallkitIncoming.endCall(_callIdToUuid(callId));
      debugPrint('📞 endCallByCallId: $callId');
    } catch (e) {
      debugPrint('📞 endCallByCallId error: $e');
    }
  }

  static Future<void> endAllCalls({bool suppressDecline = false}) async {
    if (suppressDecline) {
      _suppressDecline = true;
      _blockDeclineToSocketUntil = DateTime.now().add(
        const Duration(milliseconds: 1200),
      );
    }
    // Plugin path: ends calls shown via flutter_callkit_incoming (foreground).
    await FlutterCallkitIncoming.endAllCalls();

    // Native path: ends calls shown via the fallback CXProvider used for
    // background/killed VoIP pushes (AppDelegate.didReceiveIncomingPushWith),
    // plus any Jitsi-managed CallKit sessions. The plugin cannot reach those.
    // Without this, `call:answered_elsewhere` over socket dismisses nothing
    // on backgrounded devices where the incoming CallKit was created by
    // the fallback provider.
    if (Platform.isIOS) {
      try {
        const channel = MethodChannel('com.idxClient/audio');
        await channel.invokeMethod('endAllCallKitCalls');
      } catch (e) {
        debugPrint('📞 endAllCallKitCalls (native) error: $e');
      }
    }
  }

  /// iOS: socket/CallKit can end a call before APNs delivers VoIP. Stash
  /// [call_id] on the native side so a *late* incoming/cancel push does not
  /// re-ring or spam CallKit with end transactions (error 4).
  static Future<void> markIosCallEndedForLateVoip(dynamic socketData) async {
    if (!Platform.isIOS) return;
    final id = _parseCallIdFromSocketMap(socketData);
    if (id == null || id <= 0) return;
    try {
      const channel = MethodChannel('com.idxClient/audio');
      await channel.invokeMethod('markCallEndedForVoip', <String, dynamic>{
        'call_id': id,
      });
    } catch (e) {
      debugPrint('📞 markCallEndedForVoip: $e');
    }
  }

  static int? _parseCallIdFromSocketMap(dynamic data) {
    if (data is! Map) return null;
    final m = Map<String, dynamic>.from(data);
    final v = m['call_id'] ?? m['callId'];
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }
}
