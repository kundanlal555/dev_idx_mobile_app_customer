
import '../../AppUtils/app_export_file.dart';

import '../../Model/CallRequestModel/attendees_list_model.dart';
import '../../RepositoryApi/request_call_api_provider.dart';
import '../../helper/calendar_helper.dart';
import '../../helper/date_helper.dart';
import '../../helper/time_picker_helper.dart';

class CreateAppointmentController extends ChangeNotifier
    implements TimeOnCompleteListener, CalendarOnCompleteListener {
  late TimeHelper timeHelper = TimeHelper(this);
  late CalendarHelper calendarHelper = CalendarHelper(this);
  int selectTopic = 0;
  String error = "";
  int selectMeetType = 0, selectIndex = -1;
  bool _loading = false;
  List<AttendeesListModel> attendeeList = [];

  bool get loading => _loading;

  final _myRepo = RequestCallProviderAPI();
  DateTime? selectDate;
  TimeOfDay? selectStartTime, selectEndTime;

  @override
  void onTimeSelected(pickedTime) {
    if (pickedTime != null) {
      if (selectIndex == 0) {
        selectStartTime = pickedTime;
      } else {
        selectEndTime = pickedTime;
      }
    }
    notifyListeners();
  }

  void setTopicValue(int index) {
    selectTopic = index;
    notifyListeners();
  }

  void setMeetTypeValue(int index) {
    selectMeetType = index;
    notifyListeners();
  }

  @override
  void onCalendarSuccessFile(startDate) {
    // TODO: implement onCalendarSuccessFile

    if (startDate != null) {
      selectDate = startDate;
      notifyListeners();
    }
  }

  void setValueTimeOfDay(int i) {
    selectIndex = i;
    notifyListeners();
    if (selectIndex == 0) {
      timeHelper.openTimePick();
    } else {
      timeHelper.openTimePick();
    }
  }

  ///_____________________Create Appointment  Api____________________///
  Future<void> craeteAppointment() async {
    _loading = true;
    notifyListeners();
    ApiResponse<Response?> response = await _myRepo.createAppointmentAPI({
      "user_id": PrefUtils().getUserModel()!.profile!.id ?? "",
      "email": PrefUtils().getUserModel()!.profile!.email ?? "",
      "intent":
          createAppointmentTopicHeading[selectTopic].toString().toLowerCase(),
      "contact_method": meetType[selectMeetType][1].toString().toLowerCase(),
      "appointment_at": selectDate!.toUtc().toString(),
      "start_time": DateHelper.combineDateTimeToIso(
        DateHelper.getDateYYDDMM(selectDate.toString()),
        DateHelper.formatTimeOfDay(
          selectStartTime ??
              TimeOfDay(
                hour: DateTime.now().hour,
                minute: DateTime.now().minute,
              ),
        ),
      ),
      "end_time": DateHelper.combineDateTimeToIso(
        DateHelper.getDateYYDDMM(selectDate.toString()),
        DateHelper.formatTimeOfDay(
          selectEndTime ??
              TimeOfDay(
                hour: DateTime.now().hour,
                minute: DateTime.now().minute,
              ),
        ),
      ),
      "display_time": DateHelper.formatTimeOfDay(
        selectStartTime ??
            TimeOfDay(hour: DateTime.now().hour, minute: DateTime.now().minute),
      ),
    });

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      selectEndTime = null;
      selectStartTime = null;
      attendeeList.clear();
      selectDate = null;
    }
    _loading = false;
    notifyListeners();
  }

  ///_____________________validation Forgot Password Screen____________________///
  bool createAppointmentValidator() {
    if (attendeeList.isEmpty) {
      error = "Please select a attendees";
      return false;
    }
    if (selectDate == null) {
      error = "Please select a date";
      return false;
    } else if (selectStartTime == null) {
      error = "Please select a start time";
      return false;
    } else if (selectEndTime == null) {
      error = "Please select a end time";
      return false;
    } else {
      return true;
    }
  }

  void setAttendeesValue(value) {
    attendeeList = value;
    notifyListeners();
  }

  void removeAttendee(int i) {
    attendeeList.removeAt(i);
    notifyListeners();
  }
}
