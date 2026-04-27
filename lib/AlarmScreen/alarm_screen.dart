import 'package:flutter/material.dart';
import 'package:idx_client_app/AppUtils/app_export_file.dart';

import '../AppUtils/app_constant.dart';
import '../reminder_alarm_scheduler.dart';

/// Full-screen "ringing" UI shown when a scheduled reminder fires.
///
/// Audio playback and vibration are owned by the `alarm` package — its
/// silent-audio loop keeps the ringtone going past iOS's 30s notification
/// sound cap. This screen only renders the UI and routes Stop/Snooze
/// taps to `Alarm.stop(id)` via [ReminderAlarmScheduler.cancel].
class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key, required this.payload});

  final AlarmPayload payload;

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  Future<void> _onStop() async {
    await ReminderAlarmScheduler.instance.cancel(widget.payload.id);
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _onSnooze() async {
    await ReminderAlarmScheduler.instance.cancel(widget.payload.id);
    final snoozeAt = DateTime.now().add(const Duration(minutes: 5));
    await ReminderAlarmScheduler.instance.schedule(
      id: widget.payload.id,
      triggerAt: snoozeAt,
      title: widget.payload.title,
      body: widget.payload.body,
    );
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
      appBar: customAppBar(title: "Reminder Alarm"),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Icon(
                Icons.alarm,
                size: 96,
                color: Theme.of(context).iconTheme.color,
              ),
              const SizedBox(height: 24),

              AppText(
                text: widget.payload.title,

                fontWeight: FontWeight.w600,
                textSize: 28.0,
                textAlign: TextAlign.center,
              ),
              if (widget.payload.body.isNotEmpty) ...[
                const SizedBox(height: 12),
                AppText(
                  text: widget.payload.body,

                  fontWeight: FontWeight.w600,
                  textSize: 17.0,
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(),
              SizedBox(
                height: size.height * 0.08,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    Icons.stop_circle,
                    size: 28,
                    color: Theme.of(context).iconTheme.color,
                  ),
                  label: AppText(
                    text: "Stop",

                    fontWeight: FontWeight.w400,
                    textSize: 17.0,
                    color: AppColors.whiteColor,
                    textAlign: TextAlign.center,
                  ),
                  onPressed: _onStop,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: size.height * 0.07,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    Icons.snooze,
                    size: 24,
                    color: Theme.of(context).iconTheme.color,
                  ),
                  label: AppText(
                    text: "Cancel",
                    color: AppColors.blackColor,
                    fontWeight: FontWeight.w400,
                    textSize: 17.0,
                    textAlign: TextAlign.center,
                  ),

                  onPressed: _onSnooze,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
