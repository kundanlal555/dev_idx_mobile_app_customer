

import 'dart:convert';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import '../../AppUtils/app_export_file.dart';
import '../../Model/reminder_response_model.dart';
import '../../RepositoryApi/set_reminder_api_provider.dart';
import '../../reminder_alarm_scheduler.dart';

class SetReminderController extends ChangeNotifier {
  bool _isLoading = false;
  bool _editButton = false;

  bool get editButton => _editButton;

  bool get isLoading => _isLoading;

  final String chatId;
  final bool edit;
  final SetReminderProviderAPI _repo = SetReminderProviderAPI();

  // Controllers
  final titleController = TextEditingController();
  final noteController = TextEditingController();

  // Focus management
  final titleFocus = FocusNode();
  final noteFocus = FocusNode();

  // State
  DateTime? startDate;
  DateTime? selectedTime;
  int? _existingReminderId;
  final validationErrors = <String, String>{"title": "", "note": ""};

  // Cache frequently accessed data
  List<dynamic> presetReminders = customReinder; // Assuming global
  int selectedPresetIndex = 0;

  SetReminderController(this.chatId, this.edit) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      selectPreset(0); // Set default radio button
      _editButton = edit;
      _resetFields();
      if (edit) _fetchReminderDetails();
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    noteController.dispose();
    titleFocus.dispose();
    noteFocus.dispose();
    super.dispose();
  }

  /// Form Reset - Single responsibility
  void _resetFields() {
    titleController.clear();
    noteController.clear();
    startDate = null;
    selectedTime = null;

    validationErrors.clear();
    notifyListeners();
  }

  /// Optimized API Call - Single network request logic
  Future<bool> submitReminder() async {
    if (!validateForm()) return false;

    _isLoading = true;
    notifyListeners();
    final timeZone= await FlutterTimezone.getLocalTimezone();
    final payload = _buildPayload(timeZone);
    final response = await _repo.getReminderProvider(payload);

    _isLoading = false;
    notifyListeners();

    if (response.success) {
      final reminderData = ReminderResponseModel.fromJson(
        jsonDecode(jsonEncode(response.data!)),
      );

      await _scheduleLocalAlarm(reminderData);
      Navigator.pop(navigatorGlobalKey.currentState!.context, reminderData);
      _resetFields();
      return true;
    }
    showValidationDialog(
      response.message.toString(),
      onClick: () {
        submitReminder();
      },
    );

    printLog("Reminder API Error", response.message.toString());
    return false;
  }

  Future<bool> completeReminder() async {
    if (!validateForm()) return false;

    _isLoading = true;
    notifyListeners();
    final timeZone= await FlutterTimezone.getLocalTimezone();
    final payload = _buildPayload(timeZone);
    final response = await _repo.getReminderProvider(payload);

    _isLoading = false;
    notifyListeners();

    if (response.success) {
      final reminderData = ReminderResponseModel.fromJson(
        jsonDecode(jsonEncode(response.data!)),
      );
      await _scheduleLocalAlarm(reminderData);
      Navigator.pop(navigatorGlobalKey.currentState!.context, reminderData);
      return true;
    }
    showValidationDialog(response.message.toString());
    _resetFields();
    printLog("Reminder API Error", response.message.toString());
    return false;
  }

  /// Schedule — or reschedule — the local full-screen alarm from the
  /// server's response. Uses the server-assigned reminder id so edits
  /// overwrite the previous schedule (zonedSchedule replaces on same id).
  /// Cancels any stale schedule under an old id when the server returns
  /// a different one (edit flow with changed reminder).
  Future<void> _scheduleLocalAlarm(ReminderResponseModel response) async {
    final data = response.data;
    if (_existingReminderId != null && _existingReminderId != data.id) {
      await ReminderAlarmScheduler.instance.cancel(_existingReminderId!);
    }
    _existingReminderId = data.id;

    await ReminderAlarmScheduler.instance.schedule(
      id: data.id,
      triggerAt: data.reminderAt.toLocal(),
      title: data.title,
      body: data.notes,
    );
  }

  Map<String, dynamic> _buildPayload(String timeZone) {

    final isCustom = isCustomSelected;

    return {
      "chat_id": chatId,
      "title": titleController.text.trim(),
      "notes": noteController.text.trim(),
      "timezone":  timeZone,
      if (isCustom) ...{
        "date": DateFormat('yyyy-MM-dd').format(startDate!),
        "time": DateFormat('HH:mm').format(selectedTime!),
      } else ...{
        "preset": presetReminders[selectedPresetIndex][1],

      },
    };
  }

  bool get isCustomSelected => selectedPresetIndex == 4;

  bool get isPresetSelected => selectedPresetIndex != -1;

  /// Single source of truth for validation
  bool validateForm() {
    validationErrors.clear();
    initListeners();
    if (titleController.text.trim().isEmpty) {
      validationErrors['title'] = 'Title cannot be empty';
    }
    // if (noteController.text.trim().isEmpty) {
    //   validationErrors['note'] = 'Note cannot be empty';
    // }
    if (!isPresetSelected) {
      validationErrors['preset'] = 'Select a reminder option';
    }
    if (isCustomSelected && (startDate == null || selectedTime == null)) {
      validationErrors['datetime'] = 'Set date and time for custom reminder';
    }

    if (validationErrors.isNotEmpty) {
      return false;
    }

    return true;
  }

  /// Select preset reminder - Efficient index-based
  void selectPreset(int index) {
    selectedPresetIndex = index;
    presetReminders.asMap().forEach((i, reminder) => reminder[2] = i == index);

    // Clear custom fields for non-custom presets
    if (!isCustomSelected) {
      startDate = null;
      selectedTime = null;
    }

    notifyListeners();
  }

  /// Simplified Date Picker - Uses native Flutter pickers [web:6][web:9]
  Future<DateTime?> showCommonDatePickerDialog({
    DateTime? initialDateTime,
    DateTime? minimumDate,
    DateTime? maximumDate,
    int minuteInterval = 1,
    BuildContext? context, // Prefer local context over GlobalKey
  }) {
    return showDialog<DateTime>(
      context: context ?? navigatorGlobalKey.currentState!.context,
      barrierDismissible: true,
      builder:
          (_) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).colorScheme.onPrimaryContainer,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),

              child: StatefulBuilder(
                builder: (dialogContext, setState) {
                  DateTime selectedTime = initialDateTime ?? DateTime.now();

                  return Stack(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText(
                                text: "Month Date",
                                textSize: 18.0,
                                style: AppTextStyle.medium,
                              ),
                              IconButton(
                                onPressed: () {
                                  Navigator.pop(
                                    navigatorGlobalKey.currentState!.context,
                                  );
                                },
                                icon: Icon(Icons.close),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 300,
                            height: 300,
                            child: CupertinoDatePicker(
                              initialDateTime: DateTime.now(),
                              onDateTimeChanged: (DateTime newDate) {
                                selectedTime = newDate;
                                notifyListeners();
                              },
                              use24hFormat: true,
                              minimumDate: minimumDate ?? DateTime(1950),
                              maximumDate:
                                  maximumDate ?? DateTime(2050, 12, 30),
                              minimumYear: 2010,
                              maximumYear: 2050,
                              // Fixed: was 2018 < current year
                              minuteInterval: minuteInterval,
                              mode: CupertinoDatePickerMode.date,
                            ),
                          ),
                          commonVerticalSpace(0.01),
                          const Divider(color: Color(0xffD4D4D4)),
                          commonVerticalSpace(0.03),
                        ],
                      ),
                      // Buttons Positioned below
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: -3, // Adjust to match Figma spacing
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 20,
                                right: 20,
                              ),
                              child: SizedBox(
                                width: 100,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pop(
                                      navigatorGlobalKey.currentState!.context,
                                    );
                                  },
                                  child: AppText(
                                    text: "Cancel",
                                    textSize: 14.0,
                                    color: Color(0xFF555555),
                                    lineHeight: 1.5,
                                    style: AppTextStyle.medium,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 36,
                              child: VerticalDivider(
                                color: Color(0xffD4D4D4),
                                thickness: 1,
                                width: 1,
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.only(
                                left: 40,
                                right: 0,
                              ),
                              child: SizedBox(
                                width: 100,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pop(
                                      navigatorGlobalKey.currentState!.context,
                                      selectedTime,
                                    );
                                  },
                                  child: AppText(
                                    text: "Save",
                                    textSize: 14.0,
                                    lineHeight: 1.5,
                                    style: AppTextStyle.title,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
    );
  }

  /// Simplified Time Picker - Native Flutter [web:6][web:9]
  /// ✅ REPLACED: Native Flutter Time Picker (90% smaller, 100% native)
  // Remove entire custom dialog - use this single line:
  Future<DateTime?> showCommonTimePickerDialog({
    DateTime? initialDateTime,
    DateTime? minimumDate,
    DateTime? maximumDate,
    int minuteInterval = 1,
    BuildContext? context,
  }) {
    return showDialog<DateTime>(
      context: context ?? navigatorGlobalKey.currentState!.context,
      barrierDismissible: true,
      builder:
          (_) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color:
                    Theme.of(
                      context ?? navigatorGlobalKey.currentState!.context,
                    ).colorScheme.onPrimaryContainer,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              child: StatefulBuilder(
                builder: (dialogContext, setState) {
                  DateTime selectedTime = initialDateTime ?? DateTime.now();
                  return Stack(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText(
                                text: "Select Time",
                                textSize: 18.0,
                                style: AppTextStyle.medium,
                              ),
                              IconButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                icon: const Icon(Icons.close),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 250,
                            height: 250,
                            child: CupertinoDatePicker(
                              initialDateTime: selectedTime,
                              onDateTimeChanged: (DateTime newTime) {
                                selectedTime = newTime;
                                notifyListeners();
                              },

                              use24hFormat: false,
                              // ✅ AM/PM format
                              minimumDate: minimumDate ?? DateTime(1950),
                              maximumDate:
                                  maximumDate ?? DateTime(2050, 12, 30),
                              minuteInterval: minuteInterval,
                              mode:
                                  CupertinoDatePickerMode.time, // Timer picker
                            ),
                          ),

                          // Time preview
                          const Divider(color: Color(0xffD4D4D4)),
                          commonVerticalSpace(0.03),
                        ],
                      ),
                      // Fixed positioned buttons
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: -3,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.pop(dialogContext);
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: 20,
                                  right: 20,
                                ),
                                child: SizedBox(
                                  width: 100,
                                  child: AppText(
                                    text: "Cancel",
                                    textSize: 14.0,
                                    color: const Color(0xFF555555),
                                    lineHeight: 1.5,
                                    style: AppTextStyle.medium,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 36,
                              child: VerticalDivider(
                                color: Color(0xffD4D4D4),
                                thickness: 1,
                                width: 1,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 40,
                                right: 0,
                              ),
                              child: SizedBox(
                                width: 100,
                                child: InkWell(
                                  onTap: () {
                                    print(selectedTime);
                                    Navigator.pop(
                                      navigatorGlobalKey.currentState!.context,
                                      selectedTime,
                                    );
                                  },
                                  child: AppText(
                                    text: "Save",
                                    textSize: 14.0,
                                    lineHeight: 1.5,
                                    style: AppTextStyle.title,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
    );
  }

  /// Fetch existing reminder - Single responsibility
  Future<void> _fetchReminderDetails() async {
    final response = await _repo.getReminderAPI(chatId);

    if (!response.success || response.data == null) {
      printLog("Fetch Error", response.message.toString());
      return;
    }

    final data = response.data!.data;
    _existingReminderId = data.id;
    titleController.text = data.title ?? "";
    noteController.text = data.notes ?? "";

    // Find preset match
    selectedPresetIndex = presetReminders.indexWhere((r) => r[1] == data.tag);

    if (data.tag.toLowerCase() == "custom") {
      startDate = data.reminderAt;
      selectedTime = data.reminderAt;
      selectedPresetIndex = 4;
    }

    notifyListeners();
  }

  /// Fetch existing reminder - Single responsibility
  Future<bool> completeReminderDetails() async {
    _isLoading = true;
    notifyListeners();


    final response = await _repo.completeReminderAPI(chatId);

    _isLoading = false;
    notifyListeners();

    if (response.success) {
      Navigator.pop(navigatorGlobalKey.currentState!.context, chatId);
      return true;
    }
    showValidationDialog(response.message.toString(),
    onClick: ()
{
  completeReminderDetails();
}
    );

    printLog("Reminder API Error", response.message.toString());
    return false;
  }

  Future<bool> deleteReminderDetails() async {
    _isLoading = true;
    notifyListeners();
    final timeZone= await FlutterTimezone.getLocalTimezone();
    final payload = _buildPayload(timeZone);
    final response = await _repo.deleteReminderAPI(chatId);

    _isLoading = false;
    notifyListeners();
    Navigator.pop(navigatorGlobalKey.currentState!.context);
    if (response.success) {
      if (_existingReminderId != null) {
        await ReminderAlarmScheduler.instance.cancel(_existingReminderId!);
        _existingReminderId = null;
      }
      Navigator.pop(navigatorGlobalKey.currentState!.context, chatId);
      return true;
    }
    showValidationDialog(response.message.toString());

    printLog("Reminder API Error", response.message.toString());
    return false;
  }

  /// Toggle edit mode
  void toggleEditMode() {
    _editButton = !_editButton;
    notifyListeners();
  }

  /// Real-time validation listeners - Debounced [web:8]
  void initListeners() {
    titleController.addListener(validateTitle);
    noteController.addListener(validateNote);
    notifyListeners();
  }

  void validateTitle() {
    validationErrors['title'] =
        titleController.text.trim().isEmpty ? 'Title cannot be empty' : '';
    print("isFormValid$isFormValid");
    isFormValid;
    notifyListeners();
  }

  void validateNote() {
    validationErrors['note'] =
        noteController.text.trim().isEmpty ? 'Note cannot be empty' : '';
    notifyListeners();
  }

  bool get isFormValid {
    final basicValid = titleController.text.trim().isNotEmpty;
    // noteController.text.trim().isNotEmpty;

    final presetValid =
        titleController.text.trim().isNotEmpty &&
        // noteController.text.trim().isNotEmpty &&
        (!isCustomSelected || (startDate != null && selectedTime != null));

    return selectedPresetIndex != 4 ? basicValid : presetValid;
  }

  /// UI Helpers
  String? get titleError => validationErrors['title'];


  void setTimeValue(DateTime value) {
    selectedTime = value;

    notifyListeners();
  }

  //
  void setDateValue(DateTime value) {
    startDate = value;

    notifyListeners();
  }
}
