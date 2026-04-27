import 'package:phone_form_field/phone_form_field.dart';

import '../../AppUtils/app_export_file.dart';
import '../../Model/AuthModel/switch_auth_model.dart';
import '../../Model/decode_link_response_model.dart';
import '../../SocketService/socket_service.dart';

class SignUpController extends ChangeNotifier {
  // Controllers
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  PhoneController phoneController = PhoneController(
    initialValue: PhoneNumber(isoCode: IsoCode.CA, nsn: ''),
  );
  TextEditingController passwordController = TextEditingController();
  TextEditingController passwordConfirmController = TextEditingController();
  String userCountry = "";
  IsoCode? previousCountry;
  String agentId = "", companyId = "";
  Map<String, bool> enabledMethods = {
    'email': true,
    'google': true,
    'apple': true,
    "phone": true,
  }; // Track enabled/disabled
  // Constructor or init method

  // Focus flags
  // bool isFirstNameFocused = false;
  // bool isLastNameFocused = false;
  // bool isEmailFocused = false;
  // bool isPhoneFocused = false;
  // bool isPasswordFocused = false;
  // bool isConfirmPasswordFocused = false;
  String countryCode = "1";
  bool _loading = false;

  bool get loading => _loading;
  List<Authpref> authpref = [];

  // Constructor or init method
  // Validation errors map
  Map<String, String> validationMap = {
    "firstName": "",
    "lastName": "",
    "email": "",
    "phone": "",
    "password": "",
    "passwordConfirm": "",
    "phoneOTP": "",
    "emailOTP": "",
  };
  bool visibilityNewPassword = true;
  bool visibilityReNewPassword = true;
  String token = "";
  String referCode = "";

  SignUpController(this.token, this.referCode) {
    _initListeners();
    if (referCode == "") {
      decodeLinks();
    } else {
      referralLinks();
    }
  }

  String emailOTP = "", phoneOTP = "";

  void _initListeners() {
    validationMap.updateAll((name, value) => value = "");

    PrefUtils().clearAllSharedPrefer();
    // firstNameFocusNode.addListener(() {
    //   isFirstNameFocused = firstNameFocusNode.hasFocus;
    //
    //   notifyListeners();
    // });
    //
    // lastNameFocusNode.addListener(() {
    //   isLastNameFocused = lastNameFocusNode.hasFocus;
    //   notifyListeners();
    // });
    // phoneFocusNode.addListener(() {
    //   isPhoneFocused = phoneFocusNode.hasFocus;
    //
    //   notifyListeners();
    // });
    // passwordFocusNode.addListener(() {
    //   isPasswordFocused = passwordFocusNode.hasFocus;
    //
    //   notifyListeners();
    // });
    //
    // confirmPasswordFocusNode.addListener(() {
    //   isConfirmPasswordFocused = confirmPasswordFocusNode.hasFocus;
    //   notifyListeners();
    // });

    // firstNameController.addListener(() => _validateField("firstName"));
    // lastNameController.addListener(() => _validateField("lastName"));
    // emailController.addListener(() => _validateField("email"));
    // phoneController.addListener(() => _validateField("phone"));
    // passwordController.addListener(() => _validateField("password"));
    // passwordConfirmController.addListener(
    //   () => _validateField("passwordConfirm"),
    // );
  }

  void _validateField(String field) {
    switch (field) {
      case "firstName":
        validationMap["firstName"] =
            firstNameController.text.isEmpty
                ? "This field can't remain empty"
                : firstNameController.text.length < 4
                ? "Enter valid first name"
                : "";
        break;

      case "lastName":
        validationMap["lastName"] =
            lastNameController.text.trim().isEmpty
                ? "This field can't remain empty"
                : lastNameController.text.length < 4
                ? "Enter valid last name"
                : "";
        break;

      case "email":
        // ✅ ALWAYS validate if field is shown, skip if disabled
        if (!enabledMethods["email"]!) {
          validationMap["email"] = ""; // Clear error for hidden field
          break;
        }
        validationMap["email"] =
            emailController.text.trim().isEmpty
                ? "This field can't remain empty"
                : !isValidEmail(emailController.text.trim())
                ? "Enter a valid email"
                : emailOTP.isEmpty
                ? "Please verify email address"
                : "";
        break;

      case "phone":
        final phoneValidator = PhoneValidator.validType(
          navigatorGlobalKey.currentState!.context,
          PhoneNumberType.mobile,
          errorText: "Phone Number is invalid",
        );

        final formatError = phoneValidator(phoneController.value);

        // ✅ ALWAYS validate if field is shown, skip if disabled
        if (!enabledMethods["phone"]!) {
          validationMap["phone"] = ""; // Clear error for hidden field
          break;
        }
        validationMap["phone"] =
            phoneController.value.nsn.trim().isEmpty
                ? "This field can't remain empty"
                : formatError != null
                ? ""
                : phoneOTP.isEmpty
                ? "Please verify phone number"
                : "";
        break;

      case "password":
        validationMap["password"] =
            passwordController.text.isEmpty
                ? "This field can’t remain empty"
                : passwordController.text.length < 8
                ? "8-16 chars, at least 1 uppercase, 1 number, 1 special character"
                : checkPasswordStrength(passwordController.text) !=
                    PasswordStrength.Strong
                ? "strength"
                : "";
        break;

      case "passwordConfirm":
        validationMap["passwordConfirm"] =
            passwordConfirmController.text.isEmpty
                ? "This field can’t remain empty"
                : passwordConfirmController.text != passwordController.text
                ? "Passwords do not match"
                : "";

      case "phoneOTP":
        enabledMethods["phone"] == false
            ? ""
            : validationMap["phone"] =
                phoneOTP == "" ? "Please verify phone number" : "";

        break;
      case "emailOTP":
        enabledMethods["email"] == false
            ? ""
            : validationMap["email"] =
                emailOTP == "" ? "Please verify email address" : "";

        break;
    }

    notifyListeners();
  }

  bool get isFormValid {
    // Only validate enabled fields
    if (enabledMethods["email"]!) {
      _validateField("email");
    }
    if (enabledMethods["phone"]!) {
      _validateField("phone");
    }

    _validateField("firstName");
    _validateField("lastName");
    _validateField("password");
    _validateField("passwordConfirm");

    // Check only enabled fields have no errors
    final requiredFields = <String>[
      'firstName',
      'lastName',
      'password',
      'passwordConfirm',
    ];
    if (enabledMethods["email"]!) requiredFields.add('email');
    if (enabledMethods["phone"]!) requiredFields.add('phone');

    return requiredFields.every((field) => validationMap[field]!.isEmpty);
  }

  void disposeControllers() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();
  }

  final _myRepo = AuthProviderAPI();

  ///___________________Sign  Api____________________///
  Future<void> signApi() async {
    _loading = true;
    notifyListeners();

    ApiResponse<LoginResponse?> response = await _myRepo.signUpAPI({
      "first_name": firstNameController.text,
      "last_name": lastNameController.text,
      "email": emailController.text,
      "password": passwordController.text,
      "phone": phoneController.value.nsn,
      "confirm_password": passwordConfirmController.text,
      "country_code": countryCode.contains("+") ? countryCode : "+$countryCode",
      "email_otp": emailOTP,
      "phone_otp": phoneOTP,
    });

    if (response.success == false) {
      getFailedMessage(response.message);
    } else {
      var userModel = response.data;
      final userLogin = LoginData.fromJson(userModel!.data!.toJson());
      PrefUtils().clearDeepLinkUrlSharedPrefer();
      ///Store  in  localStorage

      PrefUtils().setRememberMe(false);

      ///Store  in  localStorage
      PrefUtils().saveUserModel(userLogin);
      PrefUtils().saveTokenExpiry(Duration(seconds: 40));
      // BUG FIX (same as login_controller): was saving refreshToken into the
      // access-token slot → every authenticated request sent the refresh_token
      // as Bearer → server rejects with 401 "invalid signature".
      PrefUtils().saveToken(userLogin.token ?? "");
      PrefUtils().saveRefreshToken(userLogin.refreshToken ?? "");
      PrefUtils().setPasswordValue(passwordController.text);
      SocketService.instance.updateToken();
      PrefUtils().saveAuthModel(userLogin.authprefs);
      PrefUtils().saveCompanyDetail(userLogin.companySetting);

      ///Navigator to Screen
      Navigator.pushNamedAndRemoveUntil(
        navigatorGlobalKey.currentState!.context,
        HomeRoute,
        arguments: {"selectTable": "Home"},
        (Route<dynamic> route) => false,
      );
    }
    _loading = false;

    notifyListeners();
  }

  ///___________________Sign  Api____________________///
  Future<void> decodeLinks() async {
    _loading = true;
    notifyListeners();
    printLog("token", token);
    ApiResponse<AuthSignResponseModel?> response = await _myRepo
        .decodeInviteLink({"token": token});

    if (response.success != false) {
      authpref.addAll(response.data!.authprefs);
      PrefUtils().saveAuthModel(authpref);
      PrefUtils().saveCompanyId(response.data!.data.companyId.toString());
      PrefUtils().saveAgentId(response.data!.data.agentId.toString());
    }
    _loading = false;
    setValueAuth();
    notifyListeners();
  }

  ///___________________Sign  Api____________________///
  Future<void> referralLinks() async {
    _loading = true;
    notifyListeners();

    ApiResponse<AuthSignResponseModel?> response = await _myRepo
        .decodeReferralInviteLink({"refercode": referCode, "token": token});

    if (response.success != false) {
      authpref.addAll(response.data!.authprefs);
      PrefUtils().saveAuthModel(authpref);
      PrefUtils().saveCompanyId(response.data!.data.companyId.toString());
      PrefUtils().saveAgentId(response.data!.data.agentId.toString());

      PrefUtils().saveAuthModel(response.data!.authprefs);
    }
    setValueAuth();
    _loading = false;

    notifyListeners();
  }

  ///___________________generate OTP  Api____________________///
  Future<void> generateOTP(bool isEmail) async {
    _loading = true;
    notifyListeners();
    var deviceId = await getDeviceId();
    ApiResponse<Response?> response = await _myRepo.generateOTPAPI(
      isEmail
          ? {
            "otp_type": isEmail ? "verify_email" : "verify_phone",
            "device_id": deviceId,
            "phone": "",
            "country_code": "",
            "email": emailController.text,
          }
          : {
            "otp_type": "verify_phone",
            "device_id": deviceId,
            "phone": phoneController.value.nsn,
            "country_code":
                countryCode.contains("+") ? countryCode : "+${countryCode}",
            "email": emailController.text,
          },
    );

    if (response.success == false) {
    } else {
      if (isEmail) {
        Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          verifyProfileRoute,
          arguments: {
            "titleAppBar": "Verify your Email",
            "title":
                "An OTP was sent to the registered Email.Please provide the OTP below to verify your Email Address.",
            "titleOtp": "OTP via Email",
            "email": emailController.text,
            "phone": "",
            "countryCode": "",
            "profileRoute": false,
          },
        ).then((value) {
          if (value != null && value != false) {
            emailOTP = value.toString();
            validationMap["email"] = "";
            notifyListeners();
          }
        });
      } else {
        Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          verifyProfileRoute,
          arguments: {
            "titleAppBar": "Verify your phone number",
            "title":
                "An OTP was sent to the registered number.Please provide the OTP below to verify your phone number",
            "titleOtp": "OTP via Number",
            "email": "",
            "phone": phoneController.value.nsn,
            "countryCode":
                countryCode.contains("+") ? countryCode : "+$countryCode",
            "profileRoute": false,
          },
        ).then((value) {
          if (value != null && value != false) {
            phoneOTP = value.toString();
            validationMap["phone"] = "";
            notifyListeners();
          }
        });
      }
    }
    _loading = false;
    notifyListeners();
  }

  void setCheckVisibilityPassword(int val, bool visibilityPassword) {
    if (val == 0) {
      if (visibilityPassword) {
        visibilityNewPassword = false;
      } else {
        visibilityNewPassword = true;
      }
    } else if (val == 1) {
      if (visibilityPassword) {
        visibilityReNewPassword = false;
      } else {
        visibilityReNewPassword = true;
      }
    }
    notifyListeners();
  }

  void setCountryCode(String code, PhoneNumber phoneNumber) {
    if (countryCode != phoneNumber.countryCode) {
      previousCountry = phoneNumber.isoCode;

      // Change country
      phoneController.changeCountry(phoneNumber.isoCode);

      // Clear number only because country changed
      phoneController.changeNationalNumber("");

      // Update your internal state
      countryCode = code;
    }
  }

  void setphone(String phoneNumber) {
    phoneOTP = "";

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

    printLog("Enabled methods", enabledMethods.toString());
    notifyListeners();
  }

  /// ✅ COMPLETE FORM + PREFS RESET
  Future<void> resetToDefault() async {
    try {
      // 2. Clear ALL form controllers
      emailController.clear();
      phoneController.changeNationalNumber("");
      passwordController.clear();
      // 4. Clear validation (removes red borders)
      validationMap.clear();
      validationMap['email'] = '';
      validationMap['phone'] = '';
      validationMap['password'] = '';
      // 5. Reset UI states (shows full form)

      enabledMethods.updateAll((key, _) => true);

      // 7. Provider rebuilds UI instantly
      notifyListeners();
    } catch (e) {}
  }
}
