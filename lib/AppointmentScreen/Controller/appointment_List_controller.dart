import 'package:flutter/cupertino.dart';

import '../../CommonWidget/common_loading.dart';
import '../../Model/CallRequestModel/call_request_model.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/request_call_api_provider.dart';

class AppointmentListController extends ChangeNotifier {
  final _myRepo = RequestCallProviderAPI();
  List<CallRequestsModel> callRequestList = [];

  bool _loading = false;

  bool get loading => _loading;

  AppointmentListController() {
    requestCall();
  }

  ///_____________________Call Requested  Api____________________///
  Future<void> requestCall() async {
    callRequestList.clear();
    _loading = true;
    notifyListeners();
    ApiResponse<CallRequestsResponseModel?> response =
        await _myRepo.getSchedularListAPI();

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var userModel = response.data;
      callRequestList.addAll(userModel!.data);
    }
    _loading = false;
    notifyListeners();
  }

}
