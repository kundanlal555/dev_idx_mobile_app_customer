import '../../AppUtils/app_export_file.dart';

class ChangePasswordController extends ChangeNotifier {
  ///Controller
  TextEditingController oldPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();


  int isShowOldPassword = 1;

  // Constructor or init method
  bool visibilityOldPassword = true;
  bool visibilityNewPassword = true;
  bool visibilityReNewPassword = true;
  final _myRepo = AuthProviderAPI();
  Map<String, String> validationMap = {
    "oldPassword": "",
    "newPassword": "",
    "confirmPassword": "",
  };

  ChangePasswordController() {
    _initListeners();
  }

  void _initListeners() {
    isShowOldPassword = PrefUtils().getUserModel()?.profile?.isPasswordSet ?? 0;

    notifyListeners();
  }

  void _validateField(String field) {
    switch (field) {
      case "oldPassword":
        validationMap["oldPassword"] =
            oldPasswordController.text.isNotEmpty
                ? ""
                : "This field can’t remain empty";
        break;

      case "newPassword":
        validationMap["newPassword"] =
            newPasswordController.text.isEmpty
                ? "This field can’t remain empty"
                : newPasswordController.text.length < 6
                ? "8-16 chars, at least 1 uppercase, 1 number, 1 special character"
                : (newPasswordController.text == oldPasswordController.text)
                ? "New password must differ from old password"
                : checkPasswordStrength(newPasswordController.text) !=
                    PasswordStrength.Strong
                ? "strength"
                : "";

        break;

      case "confirmPassword":
        validationMap["confirmPassword"] =
            confirmPasswordController.text.isEmpty
                ? "This field can’t remain empty"
                : confirmPasswordController.text != newPasswordController.text
                ? "Password not match"
                : "";
        break;
    }

    notifyListeners();
  }

  bool get isFormValid {
    _validateField("confirmPassword");
    _validateField("newPassword");
    isShowOldPassword == 0 ? SizedBox() : _validateField("oldPassword");
    return isShowOldPassword == 0
        ? validationMap.values.every((error) => error.isEmpty) &&
            newPasswordController.text.isNotEmpty &&
            confirmPasswordController.text.isNotEmpty
        : validationMap.values.every((error) => error.isEmpty) &&
            newPasswordController.text.isNotEmpty &&
            oldPasswordController.text.isNotEmpty &&
            confirmPasswordController.text.isNotEmpty;
  }

  void disposeControllers() {
    // newPasswordFocusNode.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    // confirmPasswordFocusNode.dispose();
  }

  void setCheckVisibilityPassword(int val, bool visibilityPassword) {
    if (val == 1) {
      if (visibilityPassword) {
        visibilityNewPassword = false;
      } else {
        visibilityNewPassword = true;
      }
    } else if (val == 2) {
      if (visibilityPassword) {
        visibilityOldPassword = false;
      } else {
        visibilityOldPassword = true;
      }
    } else {
      if (visibilityPassword) {
        visibilityReNewPassword = false;
      } else {
        visibilityReNewPassword = true;
      }
    }
    notifyListeners();
  }

  ///_____________________Change Password Api____________________///
  Future<void> changePassword() async {
    ApiResponse<Response?> response = await _myRepo.changePasswordAPI(
      isShowOldPassword == 0
          ? {"newPassword": newPasswordController.text}
          : {
            "oldPassword": oldPasswordController.text,
            "newPassword": newPasswordController.text,
          },
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var userModel = response.data;
      PrefUtils().clear();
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
