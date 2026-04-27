import 'dart:io';

import 'package:phone_form_field/phone_form_field.dart';

import '../../AppUtils/app_export_file.dart';

import '../../helper/camera_helper.dart';

class ProfileController extends ChangeNotifier
    implements CameraOnCompleteListener {
  ///Controller
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  PhoneController phoneController = PhoneController(
    initialValue: PhoneNumber(isoCode: IsoCode.CA, nsn: ''),
  );
  TextEditingController addressController = TextEditingController();
  IsoCode? previousCountry;
  Map<String, bool> enabledMethods = {'email': true, "phone": true};

  // FocusNodes
  // final FocusNode firstnameFocusNode = FocusNode();
  // final FocusNode lastNameFocusNode = FocusNode();
  // final FocusNode emailFocusNode = FocusNode();
  // final FocusNode phoneFocusNode = FocusNode();
  // final FocusNode addressFocusNode = FocusNode();
  String emailOTP = "1111", phoneOTP = "1111";
  bool isEdit = true;

  // Validation errors map
  Map<String, String> validationMap = {
    "firstName": "",
    "lastName": "",
    "email": "",
    "phone": "",
    "address": "",
  };


  final _myRepo = AuthProviderAPI();
  String countryCode = "+1", imageUrl = "";
  File? imageFile;
  String imagePath = "", imageName = "";
  bool _loading = false;

  ///_____________________Initialize Camera____________________///
  late CameraHelper cameraHelper = CameraHelper(this);

  ProfileController() {
    getProfile();
  }

  void _initListeners() {

  }

  void _validateField(String field) {
    switch (field) {
      case "firstName":
        validationMap["firstName"] =
            firstNameController.text.isEmpty
                ? "This field can’t remain empty"
                : firstNameController.text.length < 4
                ? "Enter valid first name"
                : "";
        break;

      case "lastName":
        validationMap["lastName"] =
            lastNameController.text.trim().isEmpty
                ? "This field can’t remain empty"
                : lastNameController.text.length < 4
                ? "Enter valid last name"
                : "";
        break;

      case "email":
        validationMap["email"] =
            emailController.text.trim().isEmpty
                ? "This field can’t remain empty"
                : !isValidEmail(emailController.text.trim())
                ? "Enter a valid email"
                : emailController.text.isNotEmpty && emailOTP.isEmpty
                ? "Please verify email address"
                : "";
        break;

      case "phone":
        // validationMap["phone"] =
        //     phoneController.value.nsn.trim().isEmpty
        //         ? "This field can’t remain empty"
        //         : phoneController.value.nsn.length >= 10 &&
        //                 phoneController.value.nsn.length >= 10 ||
        //             RegExp(r'^[0]+$').hasMatch(phoneController.value.nsn)
        //         ? "Enter a valid phone number"
        //         : phoneController.value.nsn.isNotEmpty &&
        //             phoneOTP.isEmpty
        //         ? "Please verify phone number"
        //         : "";


        enabledMethods["phone"] == false
            ? validationMap["phone"] = ""
            : phoneController.value.nsn.trim().isEmpty
            ? validationMap["phone"] = "This field can't remain empty"
            : phoneOTP == ""
            ? validationMap["phone"] = "Please verify phone number"
            : validationMap["phone"] = "";


      case "address":
        validationMap["address"] =
            addressController.text.isNotEmpty
                ? ""
                : "This field can’t remain empty";

    }

    notifyListeners();
  }

  bool get isFormValid {
    _validateField("firstName");
    _validateField("lastName");
    _validateField("email");
    _validateField("phone");
    _validateField("address");
    _validateField("password");

    return validationMap.values.every((error) => error.isEmpty) &&
        firstNameController.text.isNotEmpty &&
        lastNameController.text.isNotEmpty &&
        emailController.text.isNotEmpty &&
        phoneController.value.nsn.isNotEmpty &&
        addressController.text.isNotEmpty;
  }

  void disposeControllers() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
  }

  void setInitialControllerValue(UserProfileModel? userModel) {
    emailController.text = userModel?.email ?? "";
    firstNameController.text = userModel?.firstName ?? "";
    lastNameController.text = userModel?.lastName ?? "";
    countryCode = userModel?.countryCode ?? "";
    addressController.text = userModel?.address ?? "";
    imageUrl = userModel?.imageFile?.fileUrl ?? "";
    phoneController.changeNationalNumber(
      userModel?.phone == null ? "" : "$countryCode${userModel?.phone}" ,
    );

    notifyListeners();
  }

  void setContryCode(String code) {
    countryCode = code;
    notifyListeners();
  }

  @override
  void onSuccessFile(file, String fileType) {
    File files = File(file.path);
    imageFile = files;
    // TODO: implement onSuccessFile
    imagePath = files.path;

    imageName = fileType;

    notifyListeners();
    // TODO: implement onSuccessFile
  }

  ///___________________  Profile  Api____________________///
  Future<void> getProfile() async {
    _loading = true;

    notifyListeners();

    ApiResponse<UserProfileModel?> response =
        await _myRepo.getProfileDetailAPI();

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {

      var userModel = response.data;
      isEdit = true;

      setInitialControllerValue(userModel);
    }
    setValueAuth();
    _loading = false;
    notifyListeners();
  }

  ///___________________ Update Profile Api____________________///
  Future<void> updateProfile() async {
    ApiResponse<UserProfileModel?> response = await _myRepo
        .updateProfileDetailAPI(
          FormData.fromMap({
            "first_name": firstNameController.text,
            "last_name": lastNameController.text,
            "address": addressController.text,
            "image":
                imagePath == ""
                    ? null
                    : await MultipartFile.fromFile(
                      imagePath,
                      filename: imageName,
                      contentType: MediaType(
                        "image",
                        imagePath.substring(imagePath.lastIndexOf(".") + 1),
                      ),
                    ),
          }),
        );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var userModel = response.data;

      setInitialControllerValue(userModel);
    }
    isEdit = true;
    _loading = false;
    notifyListeners();
  }

  ///___________________ change Email Profile Profile Api____________________///
  Future<void> changeEmail(var value) async {
    ApiResponse<Response?> response = await _myRepo.verifyChangeEmail({
      "email": emailController.text,
      "otp": value,
      "device_id": "####",
    });

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {


      emailOTP = "111";
      // // Create updated LoginData
      LoginData? currentUser = PrefUtils().getUserModel();
      if (currentUser?.profile != null) {
        PrefUtils().saveUserModel(
          currentUser!.copyWith(
            profile: currentUser.profile!.copyWith(email: emailController.text),
          ),
        );
      }
      _loading = false;
      notifyListeners();
    }
  }

  ///___________________ Change Phone Number Profile Api____________________///
  Future<void> changePhone(Object value) async {
    //
    ApiResponse<Response?> response = await _myRepo.verifyChangePhone({
      "phone": phoneController.value.nsn,
      "country_code": countryCode.contains("+") ? countryCode : "+$countryCode",
      "otp": value,
      "device_id": "1233",
    });
    //
    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      phoneOTP = "1234";
      LoginData? currentUser = PrefUtils().getUserModel();
      currentUser?.profile!.phone = phoneController.value.nsn;
      currentUser?.profile!.countryCode =
          countryCode.contains('+') ? countryCode : "+${countryCode}";

      PrefUtils().saveUserModel(
        LoginData(
          authprefs: currentUser?.authprefs,
          companySetting: currentUser?.companySetting,
          mlsIds: currentUser?.mlsIds,
          refreshToken: currentUser?.refreshToken,
          token: currentUser?.token,
          profile: currentUser?.profile,
        ),
      );
    }
    _loading = false;
    notifyListeners();
  }

  void setValueEditValue(String name, bool value) {
    isEdit = true;
    _initListeners();
    notifyListeners();
  }

  bool setEmailCheckValidation() {
    if (PrefUtils().getUserModel()!.profile!.email == emailController.text) {
      return true;
    } else {
      return false;
    }
  }

  bool setPhoneCheckValidation() {
    if (PrefUtils().getUserModel()!.profile!.phone ==
        phoneController.value.nsn) {
      return true;
    } else {
      return false;
    }
  }

  ///___________________ Gernerate OTP____________________///
  Future<void> generateOTPPhone() async {
    //
    ApiResponse<Response?> response = await _myRepo.verifyChangePhone({
      "phone": phoneController.value.nsn,
      "country_code": countryCode.contains("+") ? countryCode : "+$countryCode",
      "device_id": "1233",
    });
    //
    if (response.success == false) {
      showValidationDialog(response.message);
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
          "profileRoute": true,
        },
      ).then((value) {
        if (value == true) {
          phoneOTP = "111";

          _validateField("phone");
        }
      });
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> generateOTPEmail() async {
    ApiResponse<Response?> response = await _myRepo.verifyChangeEmail({
      "email": emailController.text,
      "device_id": "####",
    });

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {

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
          "profileRoute": true,
        },
      ).then((value) {
        if (value == true) {
          emailOTP = "111";

          _validateField("email");
        }
      });
    }

    _loading = false;
    notifyListeners();
  }

  void setEditValue(bool value) {
    isEdit = value;

    callValidation();
    notifyListeners();
  }

  void callValidation() {
    _initListeners();
  }

  void setEmail() {

    if (PrefUtils().getUserModel()!.profile!.email == emailController.text) {
      emailOTP = "1234";
      validationMap["email"] = "";
    } else {
      emailOTP = "";
    }
    notifyListeners();
  }

  void setphone() {


    if (PrefUtils().getUserModel()!.profile!.phone.toString() ==
        phoneController.value.nsn.toString()) {
      phoneOTP = "1234";
      validationMap["phone"] = "";
    } else {

      phoneOTP = "";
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

  /// ✅ COMPLETE FORM + PREFS RESET
  Future<void> setValueAuth() async {
    final authData = PrefUtils().loadAuthModel() ?? [];


    // Reset to defaults
    enabledMethods.updateAll((key, _) => false);
    loginHeading.clear(); // Clear first for rebuild

    if (authData.isNotEmpty) {

      for (var element in authData) {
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


    printLog("Enabled methods", enabledMethods.toString());
    notifyListeners();
  }
}
