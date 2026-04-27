import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:idx_client_app/payload_notification_model.dart';

import 'AppUtils/app_export_file.dart';
import 'Model/ChatModel/single_chat_profile_response_model.dart';
import 'RepositoryApi/chat_api_provider.dart';
import 'call_notification_service.dart';
import 'reminder_alarm_scheduler.dart';
import 'reminder_ringtone_service.dart';

const JsonDecoder _decoder = JsonDecoder();
final sound = 'notification.mp3';
const String _reminderSoundAsset = 'reminder_tone';

class NotificationService {
  static final NotificationService _notificationService =
      NotificationService._internal();

  factory NotificationService() {
    return _notificationService;
  }

  NotificationService._internal();

  final AndroidNotificationChannel highImportanceChannel =
      AndroidNotificationChannel(
        'high_importance_channel',
        'High Importance Notifications',
        description: 'This channel is used for important notifications.',
        importance: Importance.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(sound.split('.').first),
      );

  final AndroidNotificationChannel incomingCallChannel =
      AndroidNotificationChannel(
        'incoming_call',
        'Incoming Calls',
        description: 'Notifications for incoming calls.',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(
          'phone_tp_phone.mp3'.split('.').first,
        ),
      );

  final AndroidNotificationChannel reminderChannel = AndroidNotificationChannel(
    'reminder_channel',
    'Reminder Alerts',
    description: 'Notifications for chat reminders.',
    importance: Importance.high,
    playSound: true,
    sound: RawResourceAndroidNotificationSound(_reminderSoundAsset),
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
          macOS: null,
        );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveBackgroundNotificationResponse:
          onBackgroundNotificationResponse,
      onDidReceiveNotificationResponse: onSelectNotificationResponse,
    );

    // Create notification channels
    final androidPlugin =
        flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    await androidPlugin?.createNotificationChannel(highImportanceChannel);
    await androidPlugin?.createNotificationChannel(incomingCallChannel);
    await androidPlugin?.createNotificationChannel(reminderChannel);

    // Request iOS notification permissions
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Suppress iOS's auto-display of FCM foreground notifications so
    // Flutter's `showNotifications` is the only path that posts the
    // banner. Without this, iOS auto-shows the FCM payload directly —
    // and if the server omits `aps.sound`, iOS plays nothing audible.
    // The `flutterLocalNotificationsPlugin.show` call uses
    // `sound: 'notification.caf'` on iOS, which reliably plays when
    // Flutter owns the full notification lifecycle.
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: false,
          badge: false,
          sound: false,
        );
    initFirebaseListeners();
  }

  // Handle terminated state — app opened from notification tap
  Future<void> handleTerminatedNotification() async {
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      // Reminder tapped from a killed state — start the in-app loop
      // and dialog once the first frame renders so the navigator is
      // attached. The OS already played its one-shot notification sound.
      if (initialMessage.data['type']?.toString() ==
          'CHAT_REMINDER_TRIGGERED') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Future.delayed(const Duration(milliseconds: 500), () {
            ReminderRingtoneService.instance.start();
          });
        });
        return;
      }

      // If it was a call notification, show call UI
      if (initialMessage.data['type'] == 'INCOMING_CALL' ||
          initialMessage.data['call_id'] != null) {
        await CallNotificationService.showIncomingCallNotification(
          callId:
              int.tryParse(initialMessage.data['call_id']?.toString() ?? '0') ??
              0,
          callerName: initialMessage.data['caller_name'] ?? 'Unknown',
          roomName: initialMessage.data['room_name'] ?? '',
          callType: initialMessage.data['call_type'] ?? 'video',
          callerAvatar: initialMessage.data['caller_avatar'],
          chatId: int.tryParse(
            initialMessage.data['chat_id']?.toString() ?? '',
          ),
          callerId: int.tryParse(
            initialMessage.data['caller_id']?.toString() ?? '',
          ),
        );

        if (initialMessage.data['type'] == "call_cancel") {
          CallNotificationService.endAllCalls();
          await CallNotificationService.endAllCalls();
          return;
        }
        return;
      }
      onSelectNotification(initialMessage.data);
    }
  }

  Future<void> initFirebaseListeners() async {
    // Handle foreground notifications

    // 2. FOREGROUND messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      printLog('Foreground: CHAT_PAGE_OPEN=', '$CHAT_PAGE_OPEN');

      // Cancel / answered-elsewhere FCM — mirrors the background handler in
      // main.dart and the iOS VoIP cancel push handler in AppDelegate.swift.
      // Dismisses any active/ringing CallKit UI on this device.
      final data = message.data;
      const cancelValues = {
        'call_cancel',
        'cancel',
        'end',
        'ended',
        'hangup',
        'answered_elsewhere',
        'declined_elsewhere',
      };
      final isCancel =
          cancelValues.contains(data['type']?.toString()) ||
          cancelValues.contains(data['event']?.toString()) ||
          cancelValues.contains(data['action']?.toString());
      if (isCancel) {
        debugPrint(
          '📞 FCM foreground cancel push → endAllCalls '
          '(call_id=${data['call_id']}, reason=${data['reason']})',
        );
        await CallNotificationService.endAllCalls();
        return;
      }
      print("jklskajsdk${message.data.toString()}");

      // Reminder trigger in foreground — post on the reminder channel
      // (OS plays its one-shot sound) and start the Dart loop + dialog
      // so the tone persists past the platform's ~30s notification cap.
      if (message.data['type']?.toString() == 'CHAT_REMINDER_TRIGGERED') {
        await showNotifications(message);
        await ReminderRingtoneService.instance.start();
        return;
      }

      // Handle incoming call push in foreground
      if (message.data['type'] == 'INCOMING_CALL' ||
          message.data['call_id'] != null ||
          message.data['room_name'] != null) {
        // Don't show incoming call if WE are the caller
        final currentUserId = PrefUtils().getUserModel()?.profile?.id;
        final callerId = int.tryParse(
          message.data['caller_id']?.toString() ?? '',
        );
        if (callerId == currentUserId) {
          printLog('Foreground FCM:', 'Ignoring call push — we are the caller');
          return;
        }

        return;
      }
      if (message.data['type']?.toString() == 'CHAT_REMINDER_TRIGGERED') {
        final alarm = AlarmPayload(
          id: int.tryParse(message.data['id']?.toString() ?? '') ?? 0,
          title: message.data['title']?.toString() ?? '',
          body: message.data['body']?.toString() ?? '',
        );
        _openAlarmScreen(alarm);

        return;
      }

      await showNotifications(message);

      // else {
      //   singleChatProfileModel = response.data!.data;
      //   singleChatProfileResponse = response.data;
      // }
    });

    // Handle background notification taps
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      printLog('Received a onMessageOpenedApp message:', '$message');

      // Cancel guard — if the user tapped a stale "stop ringing"
      // notification (rare but possible if FCM delivery is delayed),
      // dismiss any matching CallKit entry and bail without opening the
      // call screen. Mirrors the foreground/main.dart cancel checks.
      const cancelValues = {
        'cancel', 'cancelled', 'canceled',
        'end', 'ended', 'hangup',
        'decline', 'declined', 'declined_elsewhere',
        'answered_elsewhere', 'answered',
        'missed', 'no_answer', 'timeout',
        'call_cancel',
      };
      final isCancel = [
        message.data['type'],
        message.data['event'],
        message.data['action'],
      ].whereType<String>().any((v) => cancelValues.contains(v.toLowerCase()));
      if (isCancel) {
        final callId = int.tryParse(
          message.data['call_id']?.toString() ?? '',
        );
        if (callId != null) {
          final hex = callId.toRadixString(16).padLeft(12, '0');
          final uuid = '00000000-0000-4000-8000-$hex';
          try {
            await FlutterCallkitIncoming.endCall(uuid);
            debugPrint('📞 onMessageOpenedApp cancel → endCall($uuid)');
          } catch (e) {
            debugPrint('📞 onMessageOpenedApp cancel endCall error: $e');
          }
        } else {
          await FlutterCallkitIncoming.endAllCalls();
        }
        return;
      }

      if (message.data['type']?.toString() == 'CHAT_REMINDER_TRIGGERED') {
        final alarm = AlarmPayload(
          id: int.tryParse(message.data['id']?.toString() ?? '') ?? 0,
          title: message.data['title']?.toString() ?? '',
          body: message.data['body']?.toString() ?? '',
        );

        _openAlarmScreen(alarm);
      }

      // // If user tapped a call notification, show call UI
      // if (message.data['type'] == 'INCOMING_CALL' ||
      //     message.data['call_id'] != null) {
      //   final currentUserId = PrefUtils().getUserModel()?.profile?.id;
      //   final callerId = int.tryParse(message.data['caller_id']?.toString() ?? '');
      //   if (callerId == currentUserId) return;
      //
      //   await CallNotificationService.showIncomingCallNotification(
      //     callId: int.tryParse(message.data['call_id']?.toString() ?? '0') ?? 0,
      //     callerName: message.data['caller_name'] ?? 'Unknown',
      //     roomName: message.data['room_name'] ?? '',
      //     callType: message.data['call_type'] ?? 'video',
      //     callerAvatar: message.data['caller_avatar'],
      //     chatId: int.tryParse(message.data['chat_id']?.toString() ?? ''),
      //     callerId: callerId,
      //   );
      //   return;
      // }

      onSelectNotification(message.data);
    });
  }

  Future<void> onSelectNotification(Map<String, dynamic> data) async {
    ApiResponse<SingleChatProfileResponse?> response = await ChatProviderAPI()
        .singleChatProfileAPI(
          data["chat_id"].toString(),
          bool.parse(data["is_group"]) == true
              ? ""
              : data["sender_id"].toString(),
          // data["is_group"]==true? "":
        );
    if (response.success == true) {
      openPage(response.data, data, bool.parse(data["is_group"]));
    }
  }

  Future<void> showNotifications(RemoteMessage notificationEntity) async {
    AndroidNotification? android = notificationEntity.notification?.android;

    notificationCount = notificationCount + 1;
    if (notificationEntity.notification != null &&
        PrefUtils().getUserModel() != null) {
      await flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        notificationEntity.notification!.title,

        notificationEntity.notification!.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            "high_importance_channel",
            "High Importance Notifications",
            importance: Importance.high,
            icon: "@mipmap/ic_launcher",
            playSound: true,
            showWhen: true,
            styleInformation: BigTextStyleInformation(
              notificationEntity.notification!.body!,
            ),
            enableVibration: true,
            sound: RawResourceAndroidNotificationSound(sound.split('.').first),
          ),

          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,

            sound: 'notification.caf', // or whatever your .caf file is named
            // Add more options if needed
          ),
        ),
        payload: convertNotificationEntityToString(notificationEntity.data),
      );
    }
  }

  Future<void> showReminderNotification(RemoteMessage message) async {
    if (PrefUtils().getUserModel() == null) return;

    final title =
        message.notification?.title ??
        message.data['title']?.toString() ??
        'Reminder';
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          reminderChannel.id,
          reminderChannel.name,
          channelDescription: reminderChannel.description,
          importance: Importance.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          showWhen: true,
          styleInformation: BigTextStyleInformation(body),
          enableVibration: true,
          sound: RawResourceAndroidNotificationSound(_reminderSoundAsset),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: 'phone_to_phone.caf',
        ),
      ),
      payload: convertNotificationEntityToString(message.data),
    );
  }

  void onSelectNotificationResponse(NotificationResponse details) {
    final payload = details.payload;
    if (payload == null || payload.isEmpty) return;

    final alarm = ReminderAlarmScheduler.parsePayload(payload);
    if (alarm != null) {
      _openAlarmScreen(alarm);
      return;
    }

    Map<String, dynamic> map = _decoder.convert(payload);
    onSelectNotification(map);
  }

  void _openAlarmScreen(AlarmPayload alarm) {
    final navigator = navigatorGlobalKey.currentState;
    if (navigator == null) return;
    navigator.pushNamed(alarmScreenRoute, arguments: alarm);
  }

  /// Checks whether the app was cold-started from a local notification
  /// (including the Android full-screen intent auto-launch) and, if so,
  /// routes to the matching screen. Call this after the navigator is
  /// attached — e.g. right after `NotificationService().init()`.
  Future<void> handleLocalNotificationLaunch() async {
    final details =
        await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return;

    final payload = details?.notificationResponse?.payload;
    final alarm = ReminderAlarmScheduler.parsePayload(payload);
    if (alarm != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openAlarmScreen(alarm);
      });
    }
  }

  @pragma('vm:entry-point')
  static Future<void> onBackgroundNotificationResponse(
    NotificationResponse response,
  ) async {
    if (response.payload!.isNotEmpty) {
      Map<String, dynamic> map = _decoder.convert(response.payload.toString());
      // onSelectNotification(map);

      // await onSelectNotification(initialMessage.data);
    }
  }

  Future<void> openPage(
    SingleChatProfileResponse? data,
    Map<String, dynamic> map,
    bool isGroup,
  ) async {
    NotificationEntity? notification = NotificationEntity.fromJson(map);
    if (notification.type.toString() == "call_cancel") {
      CallNotificationService.endAllCalls();
      await CallNotificationService.endAllCalls();
      return;
    } else if (notification.type.toString() == "CHAT_MESSAGE") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notification.type.toString() == "REQUEST_DOCUMENT_FILE_UPLOAD") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments: {
          "chatModel": ChatModel(
            id: data?.data?.id ?? 0,

            firstName: data?.data?.firstName,
            lastName: data?.data?.lastName,
            email: "",
            phone: "",
            countryCode: "",
            deviceName: "",
            deviceType: "",
            deviceToken: "",
            address: "",

            imageFile: ImageFile(
              id: data?.data?.imageFile?.id ?? 0,
              fileName: data?.data?.imageFile?.fileName ?? "",
              fileUrl: data?.data?.imageFile?.fileUrl ?? "",
            ),
          ),
          "chatId": int.parse(notification.chatId.toString()),
          "chatGroupId": null,
          "isOnline": "offline",
          "groupImage": data!.data?.imageFile?.fileUrl ?? "",

          "isGroup": false,
        },
      );
    } else if (notification.type.toString() == "REQUEST_DOCUMENT_APPROVED") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notification.type.toString() == "REQUEST_DOCUMENT_REJECTED") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notification.type.toString() == "CHAT_MESSAGE_FORWARDED") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": data?.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notification.type.toString() == "CHAT_MESSAGE_REACTION") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notification.type.toString() == "GROUP_MEMBER_ADDED") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": int.parse(notification.chatId.toString()),
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notification.type.toString() == "GROUP_MEMBER_REMOVED") {
      Navigator.pushNamedAndRemoveUntil(
        navigatorGlobalKey.currentState!.context,
        chatMessageListRoute,
        (Route<dynamic> route) => false,
      );
    } else if (notification.type.toString() == "CHAT_REMINDER_UPCOMING") {
      Navigator.pushNamedAndRemoveUntil(
        navigatorGlobalKey.currentState!.context,
        chatMessageListRoute,
        (Route<dynamic> route) => false,
      );
    } else if (notification.type.toString() == "CHAT_REMINDER_TRIGGERED") {
      Navigator.pushNamedAndRemoveUntil(
        navigatorGlobalKey.currentState!.context,
        chatMessageListRoute,
        (Route<dynamic> route) => false,
      );
    }
  }

  void backgroundOnTapNotification(NotificationEntity notification) {}
}
