import 'dart:async';
import '../../AppUtils/app_export_file.dart';
import '../../Model/reset_password_model.dart';

class OTPController extends ChangeNotifier {
  String error = "";
  bool _loading = false;
  final _myRepo = AuthProviderAPI();

  bool get loading => _loading;
  int secondsRemaining = 30;
  bool enableResend = false;
  Timer? timer;
  String email = "";
  bool isEmail = false;
  String phoneNumber, countryCode;

  OTPController(this.email, this.isEmail, this.countryCode, this.phoneNumber) {
    startTimer();
  }

  TextEditingController firstOtpController = TextEditingController();
  TextEditingController secondOtpController = TextEditingController();
  TextEditingController thirdOtpController = TextEditingController();
  TextEditingController fourOtpController = TextEditingController();

  bool get isFormValid {
    return firstOtpController.text.isNotEmpty &&
        secondOtpController.text.isNotEmpty &&
        thirdOtpController.text.isNotEmpty &&
        fourOtpController.text.isNotEmpty;
  }

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (_) {
      if (secondsRemaining > 0) {
        secondsRemaining--;
      } else {
        enableResend = true;
        timer?.cancel();
      }
      notifyListeners();
    });
  }

  void resendCode() {
    secondsRemaining = 30;
    enableResend = false;
    startTimer();
    notifyListeners();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  ///___________________generate OTP  Api____________________///
  Future<void> recentOtp() async {
    if (secondsRemaining == 0) {
      _loading = true;
      notifyListeners();
      var deviceId = await getDeviceId();
      ApiResponse<Response?> response = await _myRepo.generateOTPAPI(
        email == ""
            ? {
              "otp_type": "forgot_phone",
              "device_id": deviceId,

              "phone": phoneNumber,
              "country_code":
                  countryCode.contains("+") ? countryCode : "+${countryCode}",
            }
            : {
              "otp_type": "forgot_email",
              "device_id": deviceId,
              "email": email,
            },
      );

      if (response.success == false) {
        getFailedMessage(response.message);
      } else {
        firstOtpController.text = "";
        secondOtpController.text = "";
        thirdOtpController.text = "";
        fourOtpController.text = "";
        resendCode();
        startTimer();
      }
      _loading = false;
      notifyListeners();
    }
  }

  ///___________________Verify OTP____________________///
  Future<void> verifyOTP() async {
    notifyListeners();
    var deviceId = await getDeviceId();
    ApiResponse<ResetPasswordModel?>
    response = await _myRepo.verifyForgotOTPAPI(
      email == ""
          ? {
            "otp_type": "forgot_phone",
            "device_id": deviceId,
            "phone": phoneNumber,
            "country_code":
                countryCode.contains("+") ? countryCode : "+${countryCode}",
            "otp":
                "${firstOtpController.text}${secondOtpController.text}${thirdOtpController.text}${fourOtpController.text}",
          }
          : {
            "otp_type": "forgot_email",
            "device_id": deviceId,
            "email": email,
            "otp":
                "${firstOtpController.text}${secondOtpController.text}${thirdOtpController.text}${fourOtpController.text}",
          },
    );

    if (response.success == false) {
      getFailedMessage(response.message);
    } else {
      secondsRemaining = 30;
      enableResend = false;
      Navigator.pushReplacementNamed(
        navigatorGlobalKey.currentState!.context,
        resetPasswordRoute,
        arguments: {
          "otp":
              "${firstOtpController.text}${secondOtpController.text}${thirdOtpController.text}${fourOtpController.text}",
          "isEmail": isEmail,
          "Email": email,
          "phone": phoneNumber,
          "country_code":
              countryCode.contains("+") ? countryCode : "+${countryCode}",
          "password_reset_token": response.data!.data.passwordResetToken,
        },
      );
    }

    notifyListeners();
  }
}
