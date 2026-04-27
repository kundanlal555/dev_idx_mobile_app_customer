import 'package:phone_form_field/phone_form_field.dart';

import '../../AppUtils/app_export_file.dart';
import '../../Model/account_switch_model_response.dart';

class ForgotPasswordController extends ChangeNotifier {
  TextEditingController emailController = TextEditingController();
  List<Authpref> authpref = [];
  PhoneController phoneController = PhoneController(
    initialValue: PhoneNumber(isoCode: IsoCode.CA, nsn: ''),
  );
  IsoCode? previousCountry;

  // FocusNodes
  final FocusNode phoneFocusNode = FocusNode();
  bool isTabValue = false;
  Map<String, bool> enabledMethods = {
    'email': true,
    'google': true,
    'apple': true,
    "phone": true,
  };

  // Focus flags
  bool isPhoneFocused = false;
  bool _loading = false;
  final _myRepo = AuthProviderAPI();

  // Constructor or init method
  ForgotPasswordController() {
    _initListeners();
    setValueAuth();
  }

  String countryCode = "+1";

  void _initListeners() {
    validationMap.updateAll((key, _) => '');
    notifyListeners();
    // phoneFocusNode.addListener(() {
    //   isPhoneFocused = phoneFocusNode.hasFocus;
    //   notifyListeners();
    // });
    // phoneController.addListener(() => _validateField("phone"));
  }

  void _validateField(String field) {
    if (isTabValue != true) {
      switch (field) {
        case "email":
          validationMap["email"] =
              emailController.text.isEmpty
                  ? "This field can’t remain empty"
                  : isValidEmail(emailController.text.trim())
                  ? ""
                  : "Invalid e-mail, Please try again";
          break;
      }
    } else {
      switch (field) {
        case "email":
        case "phone":
          validationMap["phone"] =
              phoneController.value.nsn.trim().isEmpty
                  ? "This field can’t remain empty"
                  : "";
          break;
      }
    }

    notifyListeners();
  }

  bool get isFormValid {
    _validateField("phone");
    return validationMap.values.every((error) => error.isEmpty) &&
        phoneController.value.nsn.isNotEmpty;
  }

  bool get isEmailFormValid {
    _validateField("email");
    return validationMap.values.every((error) => error.isEmpty) &&
        emailController.text.isNotEmpty;
  }

  void disposeControllers() {
    phoneFocusNode.dispose();
    phoneController.dispose();
  }

  void setValueTaber(bool value) {
    validationMap["email"] = "";
    validationMap["phone"] = "";
    isTabValue = value; // Also rename isTaberValue to isTabValue
    emailController.text = "";
    phoneController.changeNationalNumber("");
    notifyListeners();
  }

  ///___________________generate OTP  Api____________________///
  Future<void> generateOTP(bool isEmail) async {
    _loading = true;
    notifyListeners();
    var deviceId = await getDeviceId();
    ApiResponse<dynamic> response = await _myRepo.generateForgotOTPAPI(
      isEmail
          ? {
            "otp_type": "forgot_email",
            "device_id": deviceId,
            "user_id": null,
            "email": emailController.text,
          }
          : {
            "otp_type": "forgot_phone",
            "device_id": deviceId,
            "user_id": null,
            "phone": phoneController.value.nsn,
            "country_code":
                countryCode.contains("+") ? countryCode : "+$countryCode",
          },
    );

    if (response.success == false) {
      getFailedMessage(response.message);
    } else {
      if (response.data is AccountSwitchModelResponse) {
        // Show account switch dialog with company options
        final switchData = response.data as AccountSwitchModelResponse;
        Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          forgotAccountSwitchRoute,
          arguments: {"switchModel": switchData.data},
        ).then((value) {
          if (value != null) {
            generateOTP(isEmail);
          }
        });
      } else {
        Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          otpRoute,
          arguments: {
            "email": emailController.text,
            "isEmail": isEmail,
            "phone": phoneController.value.nsn,
            "countryCode": countryCode,
          },
        );
      }
    }

    _loading = false;
    notifyListeners();
    notifyListeners();
  }

  Future<void> setValueAuth() async {
    final authData = PrefUtils().loadAuthModel() ?? [];

    // Reset to defaults
    enabledMethods.updateAll((key, _) => false);
    loginHeading.clear(); // Clear first for rebuild

    if (authData.isNotEmpty) {
      authpref.clear();
      authpref.addAll(authData); // Safe addAll [web:20][web:25]

      for (var element in authpref) {
        enabledMethods[element.code] = true;
      }
    } else {
      // Enable all if no prefs
      enabledMethods.updateAll((key, _) => true);
    }

    // Rebuild loginHeading from enabled methods only (map displayName)
    loginHeading.addAll(
      enabledMethods.entries
          .where((e) => e.value)
          .where((e) => ['email', 'phone'].contains(e.key)) // Filter relevant
          .map((e) {
            // Map code to display (adjust based on Authpref.displayName logic)
            return e.key == 'email' ? 'Email' : 'Phone';
          })
          .toList(),
    );

    // Set default tab to first available
    isTabValue = enabledMethods['email'] == true ? false : true;
    printLog("Enabled methods", enabledMethods.toString());
    notifyListeners();
  }

  void setCountryCode(String code, PhoneNumber phoneNumber) {
    if (countryCode != code) {
      previousCountry = phoneNumber.isoCode;

      // Change country
      phoneController.changeCountry(phoneNumber.isoCode);

      // Clear number only because country changed
      phoneController.changeNationalNumber("");

      // Update your internal state
      countryCode = code;
    }

    notifyListeners();
  }

  /// ✅ COMPLETE FORM + PREFS RESET
  Future<void> resetToDefault() async {
    try {
      // 2. Clear ALL form controllers
      emailController.clear();
      phoneController.changeNationalNumber("");

      // 4. Clear validation (removes red borders)
      validationMap.clear();
      validationMap['email'] = '';
      validationMap['phone'] = '';
      validationMap['password'] = '';

      // 5. Reset UI states (shows full form)
      isTabValue = false; // Email tab
      PrefUtils().clearAllSharedPrefer();
      enabledMethods.updateAll((key, _) => true);

      // 7. Provider rebuilds UI instantly
      notifyListeners();
    } catch (e) {}
  }
}
