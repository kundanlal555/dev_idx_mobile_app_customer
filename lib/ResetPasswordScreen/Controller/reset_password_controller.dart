import '../../AppUtils/app_export_file.dart';

class ResetPasswordController extends ChangeNotifier {
  // Controllers
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  // FocusNodes
  final FocusNode newPasswordFocusNode = FocusNode();
  final FocusNode confirmPasswordFocusNode = FocusNode();

  // // Focus flags
  // bool isNewPasswordFocusNode = false;
  // bool isConfirmPasswordFocusNode = false;

  // Constructor or init method
  bool visibilityNewPassword = true;
  bool visibilityReNewPassword = true;
  Map<String, String> validationMap = {
    "newPassword": "",
    "confirmPassword": "",
  };
  bool _loading = false, isEmail = false;
  String otp, email;
  final _myRepo = AuthProviderAPI();
  String phoneNumber, countryCode, passwordResetToken;

  ResetPasswordController(
    this.otp,
    this.isEmail,
    this.email,

    this.phoneNumber,
    this.countryCode,
    this.passwordResetToken,
  ) {}

  // void _initListeners() {
  //   newPasswordFocusNode.addListener(() {
  //     isNewPasswordFocusNode = newPasswordFocusNode.hasFocus;
  //     notifyListeners();
  //   });
  //
  //   confirmPasswordFocusNode.addListener(() {
  //     isConfirmPasswordFocusNode = confirmPasswordFocusNode.hasFocus;
  //     notifyListeners();
  //   });
  //   newPasswordController.addListener(() => _validateField("newPassword"));
  //   confirmPasswordController.addListener(
  //     () => _validateField("confirmPassword"),
  //   );
  // }

  void _validateField(String field) {
    switch (field) {
      case "newPassword":
        validationMap["newPassword"] =
            newPasswordController.text.isEmpty
                ? "This field can’t remain empty"
                : newPasswordController.text.isNotEmpty
                ? newPasswordController.text.length < 8
                    ? "8-16 chars, at least 1 uppercase, 1 number, 1 special character"
                    : ""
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
    _validateField("newPassword");
    _validateField("confirmPassword");
    return validationMap.values.every((error) => error.isEmpty) &&
        newPasswordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty;
  }

  void disposeControllers() {
    newPasswordFocusNode.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    confirmPasswordFocusNode.dispose();
  }

  void setCheckVisibilityPassword(int val, bool visibilityPassword) {
    if (val == 1) {
      if (visibilityPassword) {
        visibilityNewPassword = false;
      } else {
        visibilityNewPassword = true;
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

  ///___________________Reset Password  Api____________________///
  Future<void> resetPassword() async {
    _loading = true;
    notifyListeners();
    var deviceId = await getDeviceId();
    ApiResponse<Response?> response = await _myRepo.getResetPassword(
      email.isEmpty
          ? {
            "otp_type": "forgot_phone",
            "device_id": deviceId,

            "newPassword": newPasswordController.text,
            "otp": otp.toString(),
            "phone": phoneNumber,
            "country_code":
                countryCode.contains("+") ? countryCode : "+${countryCode}",
            "password_reset_token": passwordResetToken,
          }
          : {
            "otp_type": "forgot_email",
            "device_id": deviceId,

            "email": email,
            "newPassword": newPasswordController.text,
            "otp": otp.toString(),
            "password_reset_token": passwordResetToken,
          },
    );

    if (response.success == false) {
      getFailedMessage(response.message);
    } else {
      Navigator.pushNamedAndRemoveUntil(
        navigatorGlobalKey.currentState!.context,
        loginRoute,
        (Route<dynamic> route) => false,
      );
    }

    _loading = false;
    notifyListeners();
  }
}
