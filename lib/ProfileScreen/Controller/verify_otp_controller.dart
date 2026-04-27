import 'dart:async';


import '../../AppUtils/app_export_file.dart';

class VerifyOTPController extends ChangeNotifier {
  int secondsRemaining = 30;
  bool enableResend = false;
  Timer? timer;
  bool profileRoute;
  String email = "",phone="",countryCode;
  final _myRepo = AuthProviderAPI();
  TextEditingController firstOtpController = TextEditingController();
  TextEditingController secondOtpController = TextEditingController();
  TextEditingController thirdOtpController = TextEditingController();
  TextEditingController fourOtpController = TextEditingController();

  VerifyOTPController(this.email,this.phone,this.countryCode,this.profileRoute) {
    startTimer();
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

  void setSignController(String titleAppBar) {
    generateOTP(titleAppBar);
  }

  ///___________________generate OTP  Api____________________///
  Future<void> generateOTP(String isEmail) async {
    notifyListeners();
    var deviceId = await getDeviceId();
    ApiResponse<Response?> response = await _myRepo.generateOTPAPI({
      "otp_type": isEmail.contains("Email") ? "verify_email" : "verify_phone",
      "device_id": deviceId,
      "user_id": null,
    });

    if (response.success == false) {
    } else {
      secondsRemaining = 30;
      enableResend = false;
      startTimer();
    }

    notifyListeners();
  }

  ///___________________Verify OTP____________________///
  Future<void> verifyOTP() async {
    notifyListeners();
    var deviceId = await getDeviceId();
    ApiResponse<Response?> response = await _myRepo.verifyOTPAPI({
      "otp_type": email!="" ? "verify_email" : "verify_phone",
      "device_id": deviceId,
      "user_id":  profileRoute? PrefUtils().getUserModel()!.profile!.id??"":null,
      "email": email,
      "phone":phone,
      "country_code":email!="" ? "":countryCode,

      "otp": "${firstOtpController.text}${secondOtpController.text}${thirdOtpController.text}${fourOtpController.text}",
    });

    if (response.success == false) {
      getFailedMessage(response.message);
    } else {
      secondsRemaining = 30;
      enableResend = false;
      startTimer();
      Navigator.pop(
        navigatorGlobalKey.currentState!.context,
        "${firstOtpController.text}${secondOtpController.text}${thirdOtpController.text}${fourOtpController.text}",
      );
      }


    notifyListeners();
  }



  ///___________________Verify Email,Phone OTP____________________///

  Future<void> verifyEmailPhone() async {

    ApiResponse<Response?> response =
    email==""?
    await _myRepo.verifyChangePhone({
      "phone":phone,
      "country_code": countryCode,
      "otp": "${firstOtpController.text}${secondOtpController.text}${thirdOtpController.text}${fourOtpController.text}",
      "device_id": "1233",
    }):await _myRepo.verifyChangeEmail({
      "email":email,
      "otp": "${firstOtpController.text}${secondOtpController.text}${thirdOtpController.text}${fourOtpController.text}",
      "device_id": "####",

    });
    //
    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
     Navigator.pop(navigatorGlobalKey.currentState!.context,true);
    }


    notifyListeners();
  }
}
