import 'package:flutter/cupertino.dart';

import '../../CommonWidget/common_loading.dart';
import '../../Model/CallRequestModel/attendees_list_model.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/request_call_api_provider.dart';

class ViewAttendeesController extends ChangeNotifier {
  final _myRepo = RequestCallProviderAPI();
  List<AttendeesListModel> attendeeList = [];
  bool _loading = false;

  bool get loading => _loading;
  List<AttendeesListModel> selectAttendeeList = [];
  List<int> attendeesId = [];

  ViewAttendeesController(List<AttendeesListModel> value) {
    callAttendeesList(value);
  }

  ///_____________________Attendees  Api____________________///
  Future<void> callAttendeesList(List<AttendeesListModel> value) async {
    attendeeList.clear();
    selectAttendeeList.clear();
    _loading = true;
    notifyListeners();
    ApiResponse<AttendeesListResponseModel?> response =
        await _myRepo.attendeeRequestedCall();

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var userModel = response.data;
      attendeeList.addAll(userModel!.data);
      print("ljfljljf${value.length}");
      selectAttendeeList.addAll(value);
      for (var element in value) {
        attendeesId.add(element.id);
      }
    }
    _loading = false;
    notifyListeners();
  }

  void selectAttendee(int index) {
    if (selectAttendeeList.contains(attendeeList[index])) {
      attendeesId.remove(attendeeList[index].id);
      selectAttendeeList.remove(attendeeList[index]);
    } else {
      attendeesId.add(attendeeList[index].id);
      selectAttendeeList.add(attendeeList[index]);
    }
    notifyListeners();
  }
}
