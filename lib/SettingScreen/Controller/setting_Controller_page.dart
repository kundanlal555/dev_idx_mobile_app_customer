import '../../AppUtils/app_export_file.dart';
import '../../SocketService/socket_service.dart';
import '../../VideoCallScreen/caller_directory.dart';

class SettingController extends ChangeNotifier {
  final _myRepo = AuthProviderAPI();

  Future<Object?> openPage(int index, BuildContext context) {
    switch (index) {
      case 0:
        return Navigator.pushNamed(context, profileRoute);
      case 1:
        return Navigator.pushNamed(context, changePasswordRoute);
      case 2:
        return Navigator.pushNamed(context, themeRoute);
      case 4:
        return Navigator.pushNamed(context, notificationRoute);
      case 3:
        // Navigator.pushNamed(context, inviteMemberRoute);
        return Navigator.pushNamed(context, referralProgramRoute);
      case 5:
        return Navigator.pushNamed(context, recentViewRoute);
    }
    return Future.value(null);
  }

  void setLogout() {
    DialogUtils.showMyDialog(
      onCancelTap: () {
        Navigator.pop(navigatorGlobalKey.currentState!.context);
      },
      onDoneTap: () {
        logoutAPi();
      },
      title: "Are you sure you want to Logout ?",
      subTitle:
          "Once you Logout you will have to login again to get all the updates",
      submitButtonName: "Allow",
      cancelButtonName: "Don’t Allow",
    );
  }

  ///_____________________Logout Api____________________///
  Future<void> logoutAPi() async {
    ApiResponse<Response?> response = await _myRepo.logoutAPI();

    if (response.success == false) {
    } else {
      CallerDirectory.setLoggedIn(false);
      PrefUtils().clear();

      navigatorGlobalKey.currentState!.context
          .read<SocketService>()
          .disconnect();
      Navigator.pushNamedAndRemoveUntil(
        navigatorGlobalKey.currentState!.context,
        loginRoute,
        (Route<dynamic> route) => false,
      );
    }
    // _loading = false;
    notifyListeners();
  }
}
