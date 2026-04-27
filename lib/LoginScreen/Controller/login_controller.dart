import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../Model/account_switch_model_response.dart';
import 'package:phone_form_field/phone_form_field.dart';
import '../../RouteGenerate/route_generate.dart';
import '../../SocketService/socket_service.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../AppUtils/app_export_file.dart';
import '../../VideoCallScreen/caller_directory.dart';
import '../../call_notification_service.dart';
import '../../env_config.dart';
import '../../firebase_auth_service.dart';

class loginController extends ChangeNotifier {
  // Controllers
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  List<String> loginHeading = ["Email", "Phone"];

  // FocusNodes
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  // // Focus flags
  // bool isEmailFocused = false;
  // bool isPasswordFocused = false;
  bool isRemember = false;
  IsoCode? previousCountry;
  bool isMultipleUser = true;

  // Constructor or init method
  final bool _loading = false;
  Map<String, bool> enabledMethods = {
    'email': true,
    'google': true,
    'apple': true,
    "phone": true,
  }; // Track enabled/disabled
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

  List<Authpref> authpref = [];

  loginController() {
    setLoginController();

    // _initListeners();
    setValueAuth();
  }

  final _myRepo = AuthProviderAPI();
  bool visibilityPassword = true;

  // void _initListeners() {
  //   emailFocusNode.addListener(() {
  //     isEmailFocused = emailFocusNode.hasFocus;
  //     'Email focus: ${emailFocusNode.hasFocus}');
  //
  //     notifyListeners();
  //   });
  //
  //   isMultipleUser
  //       ? ""
  //       : passwordFocusNode.addListener(() {
  //         isPasswordFocused = passwordFocusNode.hasFocus;
  //         notifyListeners();
  //       });
  //
  //   tabber == 0
  //       ? emailController.addListener(() => _validateField("email"))
  //       : phoneController.addListener(() => _validateField("phone"));
  //   isMultipleUser
  //       ? ""
  //       : passwordController.addListener(() => _validateField("password"));
  // }

  void _validateField(String field) {
    if (tabber == 0) {
      switch (field) {
        case "email":
          validationMap["email"] =
              emailController.text.isEmpty
                  ? "This field can’t remain empty"
                  : isValidEmail(emailController.text.trim())
                  ? ""
                  : "Invalid e-mail, Please try again";
          break;

        case "phone":
          final nsn = phoneController.value.nsn.trim();
          if (nsn.isEmpty) {
            validationMap["phone"] = "This field can't remain empty";
          } else if (nsn.length < 10 || RegExp(r'^[0]+$').hasMatch(nsn)) {
            validationMap["phone"] = "Enter a valid phone number";
          } else {
            validationMap["phone"] = "";
          }

        case "password":
          validationMap["password"] =
              isMultipleUser
                  ? ""
                  : passwordController.text.isEmpty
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
              isMultipleUser
                  ? ""
                  : passwordController.text.isEmpty
                  ? "Enter a valid password"
                  : "";
          break;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  bool get isFormValid {
    tabber == 1 ? _validateField("phone") : _validateField("email");

    isMultipleUser ? "" : _validateField("password");

    return tabber == 0
        ? isMultipleUser
            ? validationMap.values.every((error) => error.isEmpty) &&
                emailController.text.isNotEmpty
            : validationMap.values.every((error) => error.isEmpty) &&
                emailController.text.isNotEmpty &&
                passwordController.text.isNotEmpty
        : isMultipleUser
        ? validationMap.values.every((error) => error.isEmpty) &&
            phoneController.value.nsn.isNotEmpty
        : validationMap.values.every((error) => error.isEmpty) &&
            phoneController.value.nsn.isNotEmpty &&
            passwordController.text.isNotEmpty;
  }

  void disposeControllers() {
    emailController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    phoneController.dispose();
    passwordController.dispose();
  }

  void setCheckVisibilityPassword(bool visibilityNewPassword) {
    if (visibilityNewPassword) {
      visibilityPassword = false;
    } else {
      visibilityPassword = true;
    }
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

            "device_token": deviceToken,
            "device_type": Platform.isAndroid ? "android" : "ios",
            "voip_token": CallNotificationService.voipToken,
            "device_id": deviceId,
          },
    );

    if (response.success == false) {
      printLog("response", response.message.toString());
      emailController.text = "";
      passwordController.text = "";
      getFailedMessage(response.message);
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

        ///Store  in  localStorage
        if (isRemember == true) {
          PrefUtils().setRememberMe(true);
          PrefUtils().setEmailValue(emailController.text);
        } else {
          PrefUtils().setRememberMe(false);
        }

        ///Store  in  localStorage
        PrefUtils().saveUserModel(userLogin);
        PrefUtils().saveTokenExpiry(Duration(seconds: 40));
        // BUG FIX: was `saveToken(userLogin.refreshToken ?? "")` — that put the
        // REFRESH token in the access-token slot, so every authenticated request
        // sent `Authorization: Bearer <refresh_token>`. Server signs access and
        // refresh tokens with different keys → JsonWebTokenError / 401
        // "invalid signature". Pass `userLogin.token` (the access token).
        PrefUtils().saveToken(userLogin.token ?? "");
        PrefUtils().saveRefreshToken(userLogin.refreshToken ?? "");
        PrefUtils().setPasswordValue(passwordController.text);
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

  ///_____________________Social Api____________________///
  Future<void> socialLogin(
    String? email,
    String? givenName,
    String? userIdentifier,
    String type,
  ) async {
    var deviceId = await getDeviceId();
    ApiResponse<dynamic> response = await _myRepo.logSocialIn({
      "provider_type": type,
      "provider_id": userIdentifier,
      "name": givenName,
      "email": email,
      "device_name": "",

      "device_token": deviceToken,
      "device_type": Platform.isAndroid ? "android" : "ios",
      "voip_token": CallNotificationService.voipToken,
      "device_id": deviceId,
    });

    if (response.success == false) {
      printLog("response", response.message.toString());
      emailController.text = "";
      passwordController.text = "";
      phoneController.changeNationalNumber("");

      getFailedMessage(response.message);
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

        ///Store  in  localStorage
        if (isRemember == true) {
          PrefUtils().setRememberMe(true);
          PrefUtils().setEmailValue(emailController.text);
        } else {
          PrefUtils().setRememberMe(false);
        }

        ///Store  in  localStorage
        if (isRemember == true) {
          PrefUtils().setRememberMe(true);
          PrefUtils().setEmailValue(emailController.text);
        } else {
          PrefUtils().setRememberMe(false);
        }

        PrefUtils().setPasswordValue(passwordController.text);

        ///Store  in  localStorage
        PrefUtils().saveUserModel(userLogin);

        PrefUtils().saveToken(userLogin.token ?? "");
        PrefUtils().saveRefreshToken(userLogin.refreshToken ?? "");
        PrefUtils().saveTokenExpiry(Duration(seconds: 60));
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

  Future<void> appleSignIn() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final uid = credential.userIdentifier!;

      // Apple only returns name/email on the very first authorization.
      // Cache them immediately so subsequent sign-ins still have the data.

      ;
      // Fall back to cache when Apple returns nulls (every sign-in after the first)
      if (credential.email != null) {
        PrefUtils().saveAppleCredentials(
          uid: uid,
          email: credential.email!,
          givenName: credential.givenName ?? '',
          familyName: credential.familyName ?? '',
        );
      }
      // Fall back to cache when Apple returns nulls (every sign-in after the first)
      final email = credential.email ?? PrefUtils().getAppleCachedEmail(uid);
      final givenName =
          credential.givenName ?? PrefUtils().getAppleCachedGivenName(uid);
      final familyName =
          credential.familyName ?? PrefUtils().getAppleCachedFamilyName(uid);

      final fullName = [
        givenName,
        familyName,
      ].where((s) => s != null && s.isNotEmpty).join(' ');
      printLog("credential", credential.toString());
      socialLogin(email, fullName.isEmpty ? null : fullName, uid, "apple");
    } catch (e) {}
  }

  void setRememberValue(bool value) {
    isRemember = value;
    notifyListeners();
  }

  Future<void> facebookLogin() async {
    String? email, id, phone;
    // await FacebookAuth.instance.logOut();
    // final LoginResult result = await FacebookAuth.instance.login();
    // 'Facebook login failed: ${result.status}');
    // if (result.status == LoginStatus.success) {
    //   final userData = await FacebookAuth.instance.getUserData();
    //   email = userData['email'];
    //   id = userData['id']; // Facebook user id
    //   phone = userData['name'];
    //
    //   'Facebook login success: ${userData.entries}');
    //   'Facebook login success: ${userData.keys}');
    // socialLogin(email,phone,id,"facebook");
    // } else {
    //   'Facebook login failed: ${result.message}');
    // }

    notifyListeners();

    // try
    //     {
    //       final LoginResult result =
    //       await FacebookAuth.instance
    //           .login(); // by default we request the email and public profile
    //
    //       if (result.status == LoginStatus.success) {
    //         final userData = await FacebookAuth.instance.getUserData();
    //
    //         userData;
    //
    //         notifyListeners();
    //
    //         userData);
    //       } else {
    //         result.status);
    //         result.message);
    //       }
    //     }
    //     catch(e)
    //   {
    //     e);
    //   }
  }

  Future<void> googleLogin(BuildContext context) async {
    try {
      FireBaseAuthentication.initializeFirebase(context: context);
      await FireBaseAuthentication.signOut(context: context);
      await FirebaseAuth.instance.signOut();

      await GoogleSignIn().signOut(); // Google sign out

      User? user = await FireBaseAuthentication.signInWithGoogle(
        context: context,
      );

      if (user != null) {
        socialLogin(user.email, user.displayName, user.uid, "google");
      }
    } catch (e) {}
  }

  Future<void> signInWithAppleOnAndroid() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        webAuthenticationOptions: WebAuthenticationOptions(
          clientId: 'com.idxclient.login',
          redirectUri: Uri.parse('https://idx.asteron.tech/apple/callback'),
        ),
      );

      final uid = credential.userIdentifier!;

      // Cache on first auth — Apple won't return these again on subsequent sign-ins
      if (credential.email != null) {
        PrefUtils().saveAppleCredentials(
          uid: uid,
          email: credential.email!,
          givenName: credential.givenName ?? '',
          familyName: credential.familyName ?? '',
        );
      }

      final email = credential.email ?? PrefUtils().getAppleCachedEmail(uid);
      final givenName =
          credential.givenName ?? PrefUtils().getAppleCachedGivenName(uid);
      final familyName =
          credential.familyName ?? PrefUtils().getAppleCachedFamilyName(uid);

      final fullName = [
        givenName,
        familyName,
      ].where((s) => s != null && s!.isNotEmpty).join(' ');

      socialLogin(email, fullName.isEmpty ? null : fullName, uid, "apple");
    } catch (e) {}
  }

  void setLoginController() {
    emailController.clear();
    passwordController.clear();
    phoneController.changeNationalNumber("");
    validationMap.updateAll((key, _) => '');
    notifyListeners();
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
    validationMap.updateAll((key, _) => ''); // Fixed from your syntax error

    tabber = value;
    isMultipleUser = true;
    notifyListeners();
  }

  void setCountryCode(String code, PhoneNumber phoneNumber) {
    if (countryCode != code) {
      previousCountry = phoneNumber.isoCode;

      // Change country
      phoneController.changeCountry(phoneNumber.isoCode);

      // Clear number only because country changed
      phoneController.changeNationalNumber("");
      isMultipleUser = true;
      // Update your internal state
      countryCode = code;
    }

    if (phoneNumber.nsn.isEmpty) {
      isMultipleUser = true;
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
    showLoadingDialog();
    ApiResponse<dynamic> response = await _myRepo.switchCompanyAPI(
      tabber == 1
          ? {
            "phone": phoneController.value.nsn,
            "country_code":
                countryCode.contains("+") ? countryCode : "+$countryCode",
          }
          : {"email": emailController.text},
    );
    Navigator.pop(navigatorGlobalKey.currentState!.context);
    if (response.success == false) {
      printLog("response", response.message.toString());
      getFailedMessage(response.message);
    } else {
      // Show account switch dialog with company options
      final switchData = response.data as AccountSwitchModelResponse;

      if (switchData.data.options.length != 1) {
        isMultipleUser = true;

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
            isMultipleUser = true;
            login();
          }
        });
      } else {
        PrefUtils().saveCompanyId(
          switchData.data.options[0].companyId.toString(),
        );
        PrefUtils().saveAgentId(switchData.data.options[0].agentId.toString());
        isMultipleUser = false;
      }
    }

    notifyListeners();
  }

  void setMutipleValue(bool value) {
    isMultipleUser = value;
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
    tabber = enabledMethods['email'] ?? false ? 0 : 1;
    printLog("Enabled methods", enabledMethods.toString());
    notifyListeners();
  }

  /// ✅ COMPLETE FORM + PREFS RESET
  Future<void> resetToDefault() async {
    try {
      PrefUtils().clearAllSharedPrefer();

      // 2. Clear ALL form controllers
      emailController.clear();
      phoneController.changeNationalNumber("");
      passwordController.clear();
      // 4. Clear validation (removes red borders)
      validationMap.updateAll((key, _) => "");
      validationMap['email'] = '';
      validationMap['phone'] = '';
      validationMap['password'] = '';
      // 5. Reset UI states (shows full form)
      tabber = 0; // Email tab
      isMultipleUser = true; // Show password field
      isRemember = false; // Uncheck remember me
      loginHeading.clear();
      enabledMethods.updateAll((key, _) => true);
      loginHeading.addAll(
        enabledMethods.entries
            .where((e) => e.value)
            .where((e) => ['email', 'phone'].contains(e.key)) // Filter relevant
            .map((e) {
              // Map code to display (adjust based on Authpref.displayName logic)
              return e.key == 'email' ? 'Email' : 'Phone';
            }),
      );

      // 7. Provider rebuilds UI instantly
      notifyListeners();
    } catch (e) {}
  }
}
