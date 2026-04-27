
import 'package:flutter/material.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:phone_form_field/phone_form_field.dart';



import '../../AppUtils/shared_preferences.dart';

import '../../RepositoryApi/request_call_api_provider.dart';

// other imports...

class GoogleRequestedCallController extends ChangeNotifier {
  Set<Marker> get markers => _markers;
  Set<Marker> _markers = {};
  late GoogleMapController _mapController;
  LatLng _currentPosition = const LatLng(0.0, 0.0);

  LatLng get currentPosition => _currentPosition;
  final _myRepo = RequestCallProviderAPI();

  Map<String, String> validationMap = {
    "firstName": "",
    "lastName": "",
    "email": "",
    "phone": "",
    "message": "",
    "ccc": "",
    'address':""
  };

  // Constructor or init method

  // Focus flags
  bool isFirstNameFocused = false;
  bool isLastNameFocused = false;
  bool isEmailFocused = false;
  bool isPhoneFocused = false;
  bool messageFocused = false;

  String tabber = "Buy";
  String secondTabber = "Video";
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  PhoneController phoneController = PhoneController(
    initialValue: PhoneNumber(isoCode: IsoCode.CA, nsn: ''),
  );
  TextEditingController messageController = TextEditingController();
  String countryCode = "+1";



  void _moveCameraToCurrentPosition() {
    _mapController.moveCamera(CameraUpdate.newLatLng(_currentPosition));
    }

  void setCurrentLocation(LatLng latLng, address) {
    _currentPosition = latLng;
    messageController.text=address;

    _moveCameraToCurrentPosition();
    _updateLocation(latLng);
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

    countryCode = PrefUtils().getUserModel()!.profile!.countryCode ?? "";
    countryCode = PrefUtils().getUserModel()!.profile!.countryCode ?? "";
  }



  void setValueTabber(String name) {
    tabber = name;

    notifyListeners();
  }

  void setSecondTabberValue(String name) {
    secondTabber = name;
    notifyListeners();
  }








  // FocusNodes and other variables as before...

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
    _moveCameraToCurrentPosition();
  }




  void _updateLocation(LatLng latLng) {
    _currentPosition = latLng;
    _markers = {
      Marker(
        markerId: MarkerId('selected_location'),
        position: latLng,
        infoWindow: InfoWindow(title: 'Selected Location'),
      ),
    };
    notifyListeners();
  }

// ...All other logic remains unchanged...

}
