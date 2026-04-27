import 'dart:io';

import 'package:flutter/material.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../AppUtils/app_constant.dart';
import '../../AppUtils/shared_preferences.dart';
import '../../AppUtils/validation.dart';
import '../../Model/AuthModel/login_response_model.dart';
import '../../Model/account_switch_model_response.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/auth_api_provider.dart';
import '../../RouteGenerate/route_generate.dart';
import '../../RouteGenerate/route_name.dart';
import '../../SocketService/socket_service.dart';
import '../../VideoCallScreen/caller_directory.dart';
import '../../call_notification_service.dart';

class AccountSwitchController extends ChangeNotifier {
  // Controllers
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  static const Duration NORMAL_SESSION_DURATION = Duration(hours: 40);
  static const Duration REMEMBER_ME_DURATION = Duration(hours: 50);

  // Focus flags
  bool isEmailFocused = false;
  bool isPasswordFocused = false;
  bool isRemember = false;
  IsoCode? previousCountry;

  // Constructor or init method
  final bool _loading = false;

  bool get loading => _loading;
  Map<String, String> validationMap = {
    "email": "",
    "password": "",
    "phone": "",
  };
  String countryCode = "1";
  int tabber = 0;
  PhoneController phoneController = PhoneController(
    initialValue: PhoneNumber(isoCode: IsoCode.CA, nsn: ''),
  );

  AccountSwitchController(
    this.tabber,
    String emailController,
    String phoneController,
    this.countryCode,
  ) {
    this.emailController.text = emailController;
    this.phoneController.changeNationalNumber(phoneController);
  }

  final _myRepo = AuthProviderAPI();
  bool visibilityPassword = true;

  void _initListeners() {
    tabber == 0
        ? emailController.addListener(() => _validateField("email"))
        : phoneController.addListener(() => _validateField("phone"));
    passwordController.addListener(() => _validateField("password"));
  }

  void _validateField(String field) {
    if (tabber == 0) {
      switch (field) {
        case "email":
          validationMap["email"] =
              emailController.text.isEmpty
                  ? "Enter valid email"
                  : isValidEmail(emailController.text.trim())
                  ? ""
                  : "Invalid e-mail, Please try again";
          break;

        case "phone":
          validationMap["phone"] =
              phoneController.value.nsn.trim().isEmpty
                  ? "This field can’t remain empty"
                  : phoneController.value.nsn.length >= 10 &&
                          phoneController.initialValue.nsn.length <= 10 ||
                      RegExp(r'^[0]+$').hasMatch(phoneController.value.nsn)
                  ? "Enter a valid phone number"
                  : "";

        case "password":
          validationMap["password"] =
              passwordController.text.isEmpty
                  ? "This field can’t remain empty"
                  : "";
          break;
      }
    } else {
      switch (field) {
        case "phone":
          validationMap["phone"] =
              phoneController.value.nsn.trim().isEmpty
                  ? "Enter a valid phone number"
                  : "";

        case "password":
          validationMap["password"] =
              passwordController.text.isEmpty ? "Enter a valid password" : "";
          break;
      }
    }

    notifyListeners();
  }

  bool get isFormValid {
    tabber == 1 ? _validateField("phone") : _validateField("email");

    _validateField("password");

    return tabber == 0
        ? validationMap.values.every((error) => error.isEmpty) &&
            emailController.text.isNotEmpty &&
            passwordController.text.isNotEmpty
        : validationMap.values.every((error) => error.isEmpty) &&
            phoneController.value.nsn.isNotEmpty &&
            passwordController.text.isNotEmpty;
  }

  void disposeControllers() {
    emailController.dispose();

    phoneController.dispose();
    passwordController.dispose();
  }

  void setCheckVisibilityPassword(bool visibilityNewPassword) {
    if (visibilityNewPassword) {
      visibilityPassword = false;
    } else {
      visibilityPassword = true;
    }
    printLog("visibilityPassword", visibilityPassword.toString());
    notifyListeners();
  }

  ///_____________________Login Api____________________///
  Future<void> login() async {
    var deviceId = await getDeviceId();
    ApiResponse<dynamic> response = await _myRepo.logIn(
      tabber == 1
          ? {
            "phone": phoneController.value.nsn,
            "country_code":
                countryCode.contains("+") ? countryCode : "+$countryCode",
            "password": passwordController.text,
            "device_name": "",
            "device_type": Platform.isAndroid ? "android" : "ios",
            "device_token": deviceToken,
            "voip_token": CallNotificationService.voipToken,
            "device_id": deviceId,
          }
          : {
            "email": emailController.text,

            "password": passwordController.text,
            "device_name": "",
            "device_type": Platform.isAndroid ? "android" : "ios",
            "device_token": deviceToken,
            "voip_token": CallNotificationService.voipToken,
            "device_id": deviceId,
          },
    );

    if (response.success == false) {
      passwordController.text = "";
      validationMap["password"] = "Invalid Password";
    } else {
      if (response.data is AccountSwitchModelResponse) {
        // Show account switch dialog with company options
        final switchData = response.data as AccountSwitchModelResponse;
        printLog("key", "message");
        Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          accountSwitchRoute,
          arguments: {
            "switchModel": switchData.data,
            "tab": tabber,
            "email": tabber == 1 ? "" : emailController.text,
            "phone": tabber == 0 ? "" : phoneController.value.nsn,
            "countryCode":
                tabber == 0
                    ? ""
                    : countryCode.contains("+")
                    ? countryCode
                    : "+$countryCode",
          },
        ).then((value) {
          if (value != null) {
            login();
          }
        });
      } else {
        var userModel = response.data;
        final userLogin = LoginData.fromJson(userModel!.data!.toJson());
        final sessionDuration =
            isRemember ? REMEMBER_ME_DURATION : NORMAL_SESSION_DURATION;

        ///Store  in  localStorage
        if (isRemember == true) {
          PrefUtils().setRememberMe(true);
          PrefUtils().setEmailValue(emailController.text);
        } else {
          PrefUtils().setRememberMe(false);
        }

        PrefUtils().setPasswordValue(passwordController.text);

        PrefUtils().saveToken(userLogin.token ?? "");
        PrefUtils().saveRefreshToken(userLogin.refreshToken ?? "");
        PrefUtils().saveTokenExpiry(Duration(hours: 40));

        ///Store  in  localStorage
        PrefUtils().saveUserModel(userLogin);
        SocketService.instance.updateToken();
        PrefUtils().saveAuthModel(userLogin.authprefs);
        PrefUtils().saveCompanyDetail(userLogin.companySetting);
        CallerDirectory.setLoggedIn(true);

        ///Navigator to Screen
        Navigator.pushNamedAndRemoveUntil(
          navigatorGlobalKey.currentState!.context,
          HomeRoute,
          arguments: {"selectTable": "Home"},
          (Route<dynamic> route) => false,
        );
      }
    }

    // _loading = false;
    notifyListeners();
  }

  void setLoginController() {
    emailController.clear();
    passwordController.clear();
    phoneController.changeNationalNumber("");

    // if (userModel == true) {
    //   emailController.text = PrefUtils().getEmailValue() ?? "";
    //   passwordController.text = PrefUtils().getPasswordValue() ?? "";
    //   isRemember = true;
    // }
  }

  void setTabber(int value) {
    emailController.text = "";
    passwordController.text = "";
    phoneController.changeNationalNumber("");
    tabber = value;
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

  bool setPhoneCheckValidation() {
    if (PrefUtils().getUserModel()!.profile!.phone ==
        phoneController.value.nsn) {
      return true;
    } else {
      return false;
    }
  }

  ///_____________________Send Email Login verify  Api____________________///
  Future<void> switchCompany() async {
    ApiResponse<dynamic> response = await _myRepo.switchCompanyAPI(
      tabber == 1
          ? {
            "phone": phoneController.value.nsn,
            "country_code":
                countryCode.contains("+") ? countryCode : "+$countryCode",
          }
          : {"email": emailController.text},
    );

    if (response.success == false) {
      printLog("response", response.message.toString());
    } else {
      // Show account switch dialog with company options
      final switchData = response.data as AccountSwitchModelResponse;

      if (switchData.data.options.length != 1) {
        printLog("key", "message");
        Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          accountSwitchRoute,
          arguments: {
            "switchModel": switchData.data,
            "tab": tabber,
            "email": tabber == 1 ? "" : emailController.text,
            "phone": tabber == 0 ? "" : phoneController.value.nsn,
            "countryCode":
                tabber == 0
                    ? ""
                    : countryCode.contains("+")
                    ? countryCode
                    : "+$countryCode",
          },
        ).then((value) {
          if (value != null) {
            login();
          }
        });
      }
    }

    // _loading = false;
    notifyListeners();
  }

  void setPassword() {
    validationMap["password"] = "";
    passwordController.text = "";
    notifyListeners();
  }
}
