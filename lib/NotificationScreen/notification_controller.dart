
import '../AppUtils/app_export_file.dart';
import '../Model/notification_enable_response.dart';

class NotificationController extends ChangeNotifier {
  final _myRepo = AuthProviderAPI();
  bool notificationEnable = false;

  NotificationController() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getNotification();
    });
  }

  ///_____________________get notification Api____________________///
  Future<void> getNotification() async {
    ApiResponse<NotificationEnableResponseModel?> response =
    await _myRepo.getNotificationEnableAPI();

    if (response.success == false) {} else {
      var userModel = response.data;
      notificationEnable = userModel?.data.notificationsEnabled ?? false;
    }
    // _loading = false;
    notifyListeners();
  }

  ///_____________________get notification Api____________________///
  Future<void> updateNotificationAPI() async {
    ApiResponse<NotificationEnableResponseModel?> response = await _myRepo
        .notificationEnableAPI({"notifications_enabled": notificationEnable});

    if (response.success == false) {} else {
      var userModel = response.data;
      notificationEnable = userModel?.data.notificationsEnabled ?? false;
    }
    // _loading = false;
    notifyListeners();
  }


  void setNotificationValue(value) {
    notificationEnable = value;
    updateNotificationAPI();
    notifyListeners();
  }
}
