import 'package:audioplayers/audioplayers.dart';

import 'AppUtils/app_export_file.dart';

/// Loops the reminder tone in-app and shows an alert letting the user
/// stop it. Wired into CHAT_REMINDER_TRIGGERED notifications — used
/// alongside the OS notification sound so the alert keeps ringing past
/// the platform's ~30s notification-sound cap.
class ReminderRingtoneService {
  ReminderRingtoneService._();

  static final ReminderRingtoneService instance = ReminderRingtoneService._();

  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;
  bool _dialogOpen = false;

  Future<void>  start() async {
    if (_playing) {
      _showDialog();
      return;
    }
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(1.0);
      await _player.setSourceAsset('reminder_tone.mp3');
      await _player.resume();
      _playing = true;
    } catch (e) {
      debugPrint('ReminderRingtoneService.start error: $e');
    }
    _showDialog();
  }

  Future<void> stop() async {
    if (!_playing) return;
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('ReminderRingtoneService.stop error: $e');
    }
    _playing = false;
  }

  void _showDialog() {
    if (_dialogOpen) return;
    final ctx = navigatorGlobalKey.currentState?.context;
    if (ctx == null) return;

    _dialogOpen = true;
    showDialog<void>(
      context: ctx,
      barrierDismissible: false,
      builder:
          (dialogCtx) => AlertDialog(
            title: const Text('Notification Alert'),
            content: const Text('Do you want to stop the ringtone?'),
            actions: [
              // Per product spec: OK keeps the tone playing, Cancel stops it.
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogCtx);
                  stop();
                },
                child: const Text('OK'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogCtx);
                },
                child: const Text('Cancel'),
              ),
            ],
          ),
    ).whenComplete(() {
      _dialogOpen = false;
    });
  }
}
