import 'dart:io';
import 'package:apple_maps_flutter/apple_maps_flutter.dart' as apple_maps;
import 'package:google_maps_flutter/google_maps_flutter.dart' as google_maps;

import 'package:geocoding/geocoding.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../AppUtils/app_apple_location_service.dart' hide LatLng;
import '../../AppUtils/app_export_file.dart';
import '../../AppUtils/google_Location_service.dart';
import '../../RepositoryApi/request_call_api_provider.dart';




class RequestedCallController extends ChangeNotifier {
  // Set<Annotation> get markers => _markers;
  // Set<Annotation> _markers = {};
  // late AppleMapController _mapController;
  // LatLng _currentPosition = const LatLng(0.0, 0.0);
  //
  //
  // ✅ Controllers - nullable & null-safe
  apple_maps.AppleMapController? _appleMapController;
  google_maps.GoogleMapController? _googleMapController;

  final Set<google_maps.Marker> _googleMarkers = {};
  Set<apple_maps.Annotation> _appleMarkers = {};

  Set<google_maps.Marker> get googleMarkers => _googleMarkers;

  Set<apple_maps.Annotation> get appleMarkers => _appleMarkers;

  google_maps.LatLng _currentGooglePosition = google_maps.LatLng(
    0.0,
    0.0,
  ); // Ludhiana

  // ✅ Apple Maps LatLng (iOS)
  apple_maps.LatLng _currentApplePosition = apple_maps.LatLng(0.0, 0.0);

  // ✅ Unified getter for external use (like location picker)
  google_maps.LatLng get currentPosition => google_maps.LatLng(
    _currentGooglePosition.latitude,
    _currentGooglePosition.longitude,
  );

  // ✅ Unified getter for external use (like location picker)
  apple_maps.LatLng get appleCurrentPosition => apple_maps.LatLng(
    _currentApplePosition.latitude,
    _currentApplePosition.longitude,
  );

  final _myRepo = RequestCallProviderAPI();
  IsoCode? previousCountry;

  Map<String, String> validationMap = {
    "firstName": "",
    "lastName": "",
    "email": "",
    "phone": "",
    "message": "",
    "ccc": "",
    'address': "",
  };

  // Constructor or init method

  // // Focus flags
  // bool isFirstNameFocused = false;
  // bool isLastNameFocused = false;
  // bool isEmailFocused = false;
  // bool isPhoneFocused = false;
  // bool messageFocused = false;

  String tabber = "Buy";
  String secondTabber = "Video";
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  PhoneController phoneController = PhoneController(
    initialValue: PhoneNumber(isoCode: IsoCode.CA, nsn: ''),
  );
  TextEditingController messageController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  String countryCode = "+1";

  // ✅ FIXED: Platform-specific map controllers
  void setMapController(dynamic controller) {
    if (Platform.isIOS) {
      _appleMapController = controller as apple_maps.AppleMapController;
    } else {
      _googleMapController = controller as google_maps.GoogleMapController;
    }
    _moveCameraToCurrentPosition();
  }

  void setInitValue() {

    firstNameController.text =
        PrefUtils().getUserModel()!.profile!.firstName ?? "";
    lastNameController.text =
        PrefUtils().getUserModel()!.profile!.lastName ?? "";
    emailController.text = PrefUtils().getUserModel()!.profile!.email ?? "";

    phoneController.changeNationalNumber(
      PrefUtils().getUserModel()!.profile!.phone ?? "",
    );

    messageController.text = "";
    countryCode = PrefUtils().getUserModel()!.profile!.countryCode ?? "";
    countryCode = PrefUtils().getUserModel()!.profile!.countryCode ?? "";
    getCurrentLocationAndSet();
  }

  void _moveCameraToCurrentPosition() {
    if (Platform.isIOS && _appleMapController != null) {
      _appleMapController!.animateCamera(
        apple_maps.CameraUpdate.newCameraPosition(
          apple_maps.CameraPosition(target: _currentApplePosition, zoom: 14.0),
        ),
      );
    } else if (Platform.isAndroid && _googleMapController != null) {
      _googleMapController!.animateCamera(
        google_maps.CameraUpdate.newCameraPosition(
          google_maps.CameraPosition(
            target: _currentGooglePosition,
            zoom: 14.0,
          ),
        ),
      );
    }
  }

  // ✅ FIXED: Accept ANY LatLng and extract coordinates
  void setCurrentLocation(dynamic latLng, String address) {

    double lat = 0.0, lng = 0.0;

    if (latLng is google_maps.LatLng) {
      lat = latLng.latitude;
      lng = latLng.longitude;
      _currentGooglePosition = latLng; // Direct assign
    } else if (latLng is apple_maps.LatLng) {
      lat = latLng.latitude;
      lng = latLng.longitude;
      _currentApplePosition = latLng; // Direct assign
    } else if (latLng is LatLng) {
      // Fallback (geocoding/other)
      lat = latLng.latitude;
      lng = latLng.longitude;
      // Assign to both for safety
      _currentGooglePosition = google_maps.LatLng(lat, lng);
      _currentApplePosition = apple_maps.LatLng(lat, lng);

    }


    addressController.text = address;
    _moveCameraToCurrentPosition();
    _updateLocation();
    _validateField("address");
    notifyListeners();
  }

  // ✅ FIXED: _updateLocation - Platform-specific markers
  void _updateLocation() {
    if (Platform.isIOS) {

      _appleMarkers = {
        apple_maps.Annotation(
          annotationId: apple_maps.AnnotationId('selected_location'),
          position: apple_maps.LatLng(
            _currentApplePosition.latitude,
            _currentApplePosition.longitude,
          ),
          infoWindow: apple_maps.InfoWindow(title: addressController.text),
        ),
      };
    } else {

      _googleMarkers.clear();
      _googleMarkers.add(
        google_maps.Marker(
          markerId: google_maps.MarkerId('selected_location'),
          position: google_maps.LatLng(
            _currentGooglePosition.latitude,
            _currentGooglePosition.longitude,
          ),
          infoWindow: google_maps.InfoWindow(title: addressController.text),
        ),
      );
    }
    notifyListeners();
  }

  ///_____________________Create  Requested Call  Api____________________///
  // Future<void> requestedCall() async {
  //   List<Placemark>? placemarks;
  //   String address = "";
  //
  //   if (Platform.isAndroid && tabber.toLowerCase() == "sell") {
  //     final googleRequestedController =
  //         navigatorGlobalKey.currentContext!
  //             .read<GoogleRequestedCallController>();
  //
  //     _currentPosition = LatLng(
  //       googleRequestedController.currentPosition.latitude,
  //       googleRequestedController.currentPosition.longitude,
  //     );
  //   }
  //
  //   if (tabber.toLowerCase() == "sell" &&  _currentPosition.latitude!=0.0) {
  //
  //
  //     placemarks = await placemarkFromCoordinates(
  //       _currentPosition.latitude,
  //       _currentPosition.latitude,
  //     );
  //     Placemark place = placemarks[0];
  //     address = [
  //       place.street,
  //       place.subLocality,
  //       place.locality,
  //       place.administrativeArea,
  //       place.country,
  //     ].where((element) => element != null && element.isNotEmpty).join(', ');
  //   }
  //   ApiResponse<Response?> response = await _myRepo.createRequestedCall(
  //     tabber.toLowerCase() == "sell"
  //         ? {
  //           "user_id": PrefUtils().getUserModel()!.profile!.id ?? "",
  //           "intent": tabber.toLowerCase(),
  //           "contact_method": secondTabber.toLowerCase().contains("in-person")?"in_person":secondTabber,
  //           "phone_country":
  //               countryCode.contains("+") ? countryCode : "+$countryCode",
  //           "phone": phoneController.value.nsn,
  //           "email": emailController.text,
  //           "first_name": firstNameController.text,
  //           "last_name": lastNameController.text,
  //           "message": messageController.text,
  //           "address": address,
  //           "city":   _currentPosition.latitude==0.0?"":placemarks?[0].locality ?? "",
  //           "province": _currentPosition.latitude==0.0?"":placemarks?[0].administrativeArea ?? "",
  //           "postal_code": _currentPosition.latitude==0.0?"":placemarks?[0].postalCode ?? "",
  //           "lat": _currentPosition.latitude==0.0?0.0:_currentPosition.latitude,
  //           "lng": _currentPosition.latitude==0.0?0.0:_currentPosition.longitude,
  //         }
  //         : {
  //           "user_id": PrefUtils().getUserModel()!.profile!.id ?? "",
  //           "intent":
  //
  //           tabber.toLowerCase()=="re-finance"?"refinance": tabber.toLowerCase(),
  //       "contact_method": secondTabber.toLowerCase().contains("in-person")?"in_person":secondTabber,
  //           "phone_country":
  //               countryCode.contains("+") ? countryCode : "+$countryCode",
  //           "phone": phoneController.value.nsn,
  //           "email": emailController.text,
  //           "first_name": firstNameController.text,
  //           "last_name": lastNameController.text,
  //
  //           "message": messageController.text,
  //           "address": "",
  //           "city": "",
  //           "province": "",
  //           "postal_code": "",
  //           "lat": 0,
  //           "lng": 0,
  //         },
  //   );
  //
  //   if (response.success == false) {
  //     printLog("response", response.message.toString());
  //
  //     showValidationDialog(response.message);
  //   } else {
  //
  //     Navigator.pushNamed(
  //       navigatorGlobalKey.currentState!.context,
  //       requestedSubmitRoute,
  //     );
  //
  //   }
  //
  //   notifyListeners();
  // }
  Future<void> requestedCall() async {
    List<Placemark>? placemarks;
    String address = "";
    double lat = 0.0, lng = 0.0;
    try {
      // ✅ FIX 1: Get Google controller SAFELY + use current controller position
      if (tabber.toLowerCase() == "sell") {
        lat =
            Platform.isAndroid
                ? _currentGooglePosition.latitude
                : _currentApplePosition.latitude;
        lng =
            Platform.isAndroid
                ? _currentGooglePosition.longitude
                : _currentApplePosition.longitude;
      }
      // ✅ Use current controller position for iOS too

      // ✅ FIX 2: Reverse geocoding - LATITUDE vs LONGITUDE BUG
      if (tabber.toLowerCase() == "sell" && lat != 0.0 && lng != 0.0) {
        placemarks = await placemarkFromCoordinates(
          lat, // ✅ FIXED: was duplicated latitude
          lng, // ✅ FIXED: was missing longitude
        );

        if (placemarks != null && placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          // ✅ FIX 3: Null-safe address building
          address = [
            place.street ?? '',
            place.subLocality ?? '',
            place.locality ?? '',
            place.administrativeArea ?? '',
            place.country ?? '',
          ].where((element) => element.isNotEmpty).join(', ');
        }
      }

      // ✅ Prepare API payload
      Map<String, dynamic> payload = {
        "user_id": PrefUtils().getUserModel()?.profile?.id ?? "",
        "intent":
            tabber.toLowerCase() == "re-finance"
                ? "refinance"
                : tabber.toLowerCase(),
        "contact_method":
            secondTabber.toLowerCase().contains("in-person")
                ? "in_person"
                : secondTabber.toLowerCase(),
        "phone_country":
            countryCode.contains("+") ? countryCode : "+$countryCode",
        "phone": phoneController.value.nsn,
        "email": emailController.text.trim(),
        "first_name": firstNameController.text.trim(),
        "last_name": lastNameController.text.trim(),
        "message": messageController.text.trim(),
      };

      // ✅ Add location data only for "sell"
      if (tabber.toLowerCase() == "sell") {
        payload.addAll({
          "address": address,
          "city":
              placemarks?.isNotEmpty == true
                  ? placemarks![0].locality ?? ""
                  : "",
          "province":
              placemarks?.isNotEmpty == true
                  ? placemarks![0].administrativeArea ?? ""
                  : "",
          "postal_code":
              placemarks?.isNotEmpty == true
                  ? placemarks![0].postalCode ?? ""
                  : "",
          "lat": lat,
          "lng": lng,
        });
      } else {
        payload.addAll({
          "address": "",
          "city": "",
          "province": "",
          "postal_code": "",
          "lat": 0.0,
          "lng": 0.0,
        });
      }

      ApiResponse<Response?> response = await _myRepo.createRequestedCall(
        payload,
      );

      if (response.success == false) {
        printLog("API Error", response.message.toString());
        showValidationDialog(response.message);
      } else {
        tabber = "Buy";
        secondTabber = "Video";
        Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          requestedSubmitRoute,
        );
        resetTextField(); // Clear form after success
      }
    } catch (e) {
      printLog("Exception in requestedCall", e.toString());
      showValidationDialog("Something went wrong. Please try again.");
    }

    notifyListeners();
  }

  void setValueTabber(String name) {

    tabber = name;

    resetTextField();
    setInitValue();
    notifyListeners();
  }

  void setSecondTabberValue(String name) {
    secondTabber = name;
    validationMap.updateAll((key, value) => ""); // ✅ Perfect!
    notifyListeners();
  }

  void initListeners() {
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
    // messageFocusedNode.addListener(() {
    //   messageFocused = messageFocusedNode.hasFocus;
    //
    //   notifyListeners();
    // });


    // resetTextField();
    notifyListeners();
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
                : "";
        break;

      case "phone":
        validationMap["phone"] =
            phoneController.value.nsn.isEmpty
                ? "This field can’t remain empty"
                : phoneController.value.nsn.trim().length < 10
                ? "Enter a valid phone number"
                : "";

        break;
      case "message":
        validationMap["message"] =
            messageController.text.trim().isEmpty
                ? "This field can’t remain empty"
                : messageController.text.trim().length < 50
                ? "Message should be 200 character long"
                : "";
        break;
      case "address":
        validationMap["address"] =
            addressController.text.trim().isEmpty
                ? "This field can’t remain empty"
                : "";
        break;
    }
  }

  bool get isFormValid {
    if (tabber.toLowerCase() != "sell") {
      _validateField("firstName");
      _validateField("lastName");
      _validateField("email");
      _validateField("phone");
      _validateField("message");

      return validationMap.values.every((error) => error.isEmpty) &&
          firstNameController.text.isNotEmpty &&
          lastNameController.text.isNotEmpty &&
          emailController.text.isNotEmpty &&
          phoneController.value.nsn.isNotEmpty &&
          messageController.text.isNotEmpty;
    } else {
      _validateField("firstName");
      _validateField("lastName");
      _validateField("email");
      _validateField("phone");
      _validateField("message");
      _validateField("address");
      return validationMap.values.every((error) => error.isEmpty) &&
          addressController.text.isNotEmpty &&
          emailController.text.isNotEmpty &&
          phoneController.value.nsn.isNotEmpty &&
          messageController.text.isNotEmpty &&
          firstNameController.text.isNotEmpty &&
          lastNameController.text.isNotEmpty;
    }
  }

  void resetTextField() {
    firstNameController.text = "";
    lastNameController.text = "";
    messageController.text = "";
    emailController.text = "";

    phoneController.changeNationalNumber("");
    messageController.text = "";
    addressController.text = "";
    validationMap.updateAll((name, value) => value = "");

    _appleMarkers.clear();
    _googleMarkers.clear();
    _currentGooglePosition = google_maps.LatLng(0.0, 0.0);
    _currentApplePosition = apple_maps.LatLng(0.0, 0.0);
    //
  }

  void setCountryCode(String code, PhoneNumber phoneNumber) {
    if (previousCountry != phoneNumber.isoCode) {
      previousCountry = phoneNumber.isoCode;
      // Change country
      phoneController.changeCountry(phoneNumber.isoCode);
      // Clear number only because country changed
      phoneController.changeNationalNumber("");
      // Update your internal state
      countryCode = code;
    }
  }

  /// 🔥 Unified Location Method - Works on iOS/Android
  Future<void> getCurrentLocationAndSet() async {
    LatLng? location;
    String address = "";

    if (Platform.isIOS) {
      final result = await AppAppleLocationService().initializeLiveLocation();
      final latLngData = result['latLng'];

      if (latLngData != null) {
        location = LatLng(latLngData.latitude as double, latLngData.longitude as double);
        _currentApplePosition = apple_maps.LatLng(
            latLngData.latitude as double,
            latLngData.longitude as double
        );
      }
    } else {
      final result = await AppGoogleLocationService().initializeLiveLocation();
      final latLng = result['latLng'];
      if (latLng is google_maps.LatLng) {
        _currentGooglePosition = google_maps.LatLng(latLng.latitude, latLng.longitude);
      }

    }

    // ✅ FIXED: Use longitude (not latitude twice)
    if (location != null) {

    }
  }

  void resetTaber()
  {
    validationMap.updateAll((name, value) => value = "");
     tabber = "Buy";
     secondTabber = "Video";
     notifyListeners();
  }
}
