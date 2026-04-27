import 'dart:convert';

import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';

/// Schedules a 5-minute alarm-style reminder using the `alarm` package.
///
/// The package owns audio playback (silent-audio loop keeps the app awake
/// on iOS so the ringtone can play past the 30s local-notification sound
/// cap), vibration, and the Stop button on the notification. On Android it
/// also uses a foreground service + AlarmManager so the alarm survives the
/// app being killed; on iOS survival is best-effort per Apple's rules.
///
/// Public API is unchanged from the previous `flutter_local_notifications`
/// implementation so callers (set_reminder_controller, alarm_screen) keep
/// working without edits.
class ReminderAlarmScheduler {
  ReminderAlarmScheduler._();
  static final ReminderAlarmScheduler instance = ReminderAlarmScheduler._();

  static const String alarmPayloadType = 'alarm';

  Future<void> schedule({
    required int id,
    required DateTime triggerAt,
    required String title,
    required String body,
  }) async {
    final payload = jsonEncode({
      'type': alarmPayloadType,
      'id': id,
      'title': title,
      'body': body,
    });
    debugPrint('⏰ scheduling alarm id=$id at=$triggerAt');

    await Alarm.set(
      alarmSettings: AlarmSettings(
        id: id,
        dateTime: triggerAt,
        assetAudioPath: 'assets/phone_to_phone.mp3',
        loopAudio: true,
        vibrate: true,
        warningNotificationOnKill: true,
        androidFullScreenIntent: true,
        payload: payload,
        notificationSettings: NotificationSettings(
          title: title,
          body: body,
          stopButton: 'Stop',
        ),
        volumeSettings: VolumeSettings.fade(
          volume: 1.0,
          fadeDuration: Duration.zero,
          volumeEnforced: true,
        ),
      ),
    );
  }

  Future<void> cancel(int id) async {
    await Alarm.stop(id);
  }

  /// Kept for backwards-compatibility with earlier callers. The alarm
  /// package requests its own permissions on first `Alarm.set()` call,
  /// so this is a no-op.
  Future<void> requestPermissions() async {}

  /// Parses an alarm payload into its fields. Returns null if the
  /// payload isn't JSON or isn't tagged as an alarm.
  static AlarmPayload? parsePayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['type'] != alarmPayloadType) return null;
      final rawId = decoded['id'];
      final id = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
      if (id == null) return null;
      return AlarmPayload(
        id: id,
        title: decoded['title']?.toString() ?? '',
        body: decoded['body']?.toString() ?? '',
      );
    } catch (e) {
      debugPrint('⏰ parsePayload failed: $e payload=$payload');
      return null;
    }
  }
}

class AlarmPayload {
  AlarmPayload({required this.id, required this.title, required this.body});
  final int id;
  final String title;
  final String body;
}
