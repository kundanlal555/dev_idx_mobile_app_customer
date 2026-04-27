import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:idx_client_app/AppUtils/app_constant.dart';

import '../../AppUtils/app_apple_location_service.dart';
import '../../AppUtils/google_Location_service.dart';
import '../../CommonWidget/common_loading.dart';
import '../../ManageNeighborhoodScreen/Controller/select_place_controller.dart';
import '../../Model/location_model_response.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/propertyapi_provider.dart';
class GoogleSetLocationController extends ChangeNotifier {
  SelectedPlace? _selectedPlace;
  String address = "";
  LatLng _currentPosition = const LatLng(0.0, 0.0);

  Set<Marker> _markers = {};
  final Set<Circle> _circles = {};
  double _sliderValue = 25;
  late GoogleMapController _mapController;

  LatLng get currentPosition => _currentPosition;

  Set<Marker> get markers => _markers;

  Set<Circle> get circles => _circles;

  double get sliderValue => _sliderValue;

  SelectedPlace? get selectedPlace => _selectedPlace;

  final _myRepo = PropertyProviderAPI();

  final SuggestionsController<LocationModelResponseDatum>
  suggestionsController = SuggestionsController();
  TextEditingController searchTextController = TextEditingController();

  void setSelectedPlace({
    required String description,
    required String placeId,
    required double lat,
    required double lng,
  }) {
    _markers.clear();
    _selectedPlace = SelectedPlace(
      description: description,
      placeId: placeId,
      lat: lat,
      lng: lng,
    );

    final LatLng selectedLatLng = LatLng(lat, lng);
    _currentPosition = selectedLatLng;

    searchTextController.text = description;
    address = description;
    suggestionsController.close();


    notifyListeners();
_updateLocation(_currentPosition);
  }

  GoogleSetLocationController() {
    initialize();
  }

  Future<void> initialize() async {
    // ✅ ALWAYS set a default location, even if GPS fails
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      print("GPS disabled - using fallback services");
      if (Platform.isIOS) {
        final result = await AppAppleLocationService().initializeLiveLocation();
        if (result['latLng'] != null) {
          final currentPosition = result['latLng']!;
          _currentPosition = LatLng(currentPosition.latitude, currentPosition.longitude);
        } else {
          // ✅ CRITICAL: Set Edmonton default (your work location)
          _currentPosition = LatLng(53.5444, -113.4909); // Edmonton, AB
        }
      } else {
        final result = await AppGoogleLocationService().initializeLiveLocation();
        if (result['latLng'] != null) {
          final currentPosition = result['latLng']!;
          _currentPosition = LatLng(currentPosition.latitude, currentPosition.longitude);
        } else {
          _currentPosition = LatLng(53.5444, -113.4909); // Edmonton fallback
        }
      }
      // ✅ DON'T RETURN - continue to setup map
      _setupMap();
      return;
    }

    // GPS enabled - normal flow
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
        // ✅ Permission denied - use Edmonton default
        _currentPosition = LatLng(53.5444, -113.4909);
        _setupMap();
        return;
      }
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _currentPosition = LatLng(position.latitude, position.longitude);
    } catch (e) {
      // ✅ GPS error fallback
      _currentPosition = LatLng(53.5444, -113.4909);
    }

    _setupMap();
  }
  void _setupMap() {
    print("Setting up map at: $_currentPosition");
    _updateLocation(_currentPosition);
    notifyListeners();
  }
  Future<void> _updateLocation(LatLng latLng) async {
    _currentPosition = latLng;

    _markers = {
      Marker(
        markerId: const MarkerId('selected_location'),
        position: latLng,
        infoWindow: const InfoWindow(title: 'Selected Location'),
      ),
    };

    // _circles = {
    //   Circle(
    //     circleId: const CircleId('radius_circle'),
    //     center: latLng,
    //     radius: _sliderValue,
    //     fillColor: Colors.blue.withOpacity(0.3),
    //     strokeColor: Colors.blue,
    //     strokeWidth: 2,
    //   ),
    // };
    _moveCameraToCurrentPosition();
    notifyListeners();
  }

  void updateSlider(double value) {
    _sliderValue = value;
    if (_currentPosition.latitude != 0.0) {
      _updateLocation(_currentPosition);
    }
  }

  void onMapTap(LatLng latLng) {
    _updateLocation(latLng);
  }

  void _moveCameraToCurrentPosition() {
    if (_mapController != null && _currentPosition.latitude != 0.0) {
      _mapController.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: _currentPosition, zoom: 16.0),
        ),
      );
    }
  }

  Future<List<LocationModelResponseDatum>> getLocationSuggestions(
      String query,
      ) async {
    if (query.isNotEmpty) {
      ApiResponse<LocationModelResponse?> response =
      await _myRepo.locationSearchResponse(query);

      if (response.success == false) {
        getFailedMessage(response.message);
        return [];
      } else {
        return response.data?.data ?? [];
      }
    }
    return [];
  }

  void reset() {
    _markers.clear();
    _circles.clear();
    _currentPosition = const LatLng(0.0, 0.0);
    _selectedPlace = null;
    address = "";
    notifyListeners();
  }

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
    if (_currentPosition.latitude != 0.0) {
      _updateLocation(currentPosition);
      _moveCameraToCurrentPosition();
    }
  }

  void setAddress({
    required String description,
    required String placeId,
    required double lat,
    required double lng,
}) {
    _markers.clear();
    _selectedPlace = SelectedPlace(
      description: description,
      placeId: placeId,
      lat: lat,
      lng: lng,
    );

    final LatLng selectedLatLng = LatLng(lat, lng);
    _currentPosition = selectedLatLng;

    searchTextController.text = description;
    address = description;
    suggestionsController.close();


    notifyListeners();
  }
}
// class GoogleSetLocationController extends ChangeNotifier
// {
//   SelectedPlace? _selectedPlace;
// String address="";
//   SelectedPlace? get selectedPlace => _selectedPlace;
//   final TextEditingController controller = TextEditingController();
//   void setSelectedPlace({
//     required String description,
//     required String placeId,
//     double? lat,
//     double? lng,
//   }) {
//     _selectedPlace = SelectedPlace(
//       description: description,
//       placeId: placeId,
//       lat: lat,
//       lng: lng,
//     );
//     final LatLng selectedLatLng = LatLng(lat??0, lng??0);
//     _updateLocation(selectedLatLng);
//     _currentPosition= selectedLatLng;
//     address=description;
//     print(address);
//     notifyListeners();
//   }
//   LatLng _currentPosition = const LatLng(0.0, 0.0);
//
//   Set<Marker> _markers = {};
//   Set<Circle> _circles = {};
//   double _sliderValue = 25;
//   late GoogleMapController _mapController;
//
//   LatLng get currentPosition => _currentPosition;
//   Set<Marker> get markers => _markers;
//   Set<Circle> get circles => _circles;
//   double get sliderValue => _sliderValue;
//
//   void setMapController(GoogleMapController controller) {
//     _mapController = controller;
//     _moveCameraToCurrentPosition();
//   }
//
//   void SetLocationPageController() {
//     initialize();
//   }
//
//   Future<void> initialize() async {
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) return;
//
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission != LocationPermission.whileInUse &&
//           permission != LocationPermission.always) {
//         return;
//       }
//     }
//
//     Position position = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );
//     LatLng latLng = LatLng(position.latitude, position.longitude);
//
//     _updateLocation(latLng);
//     _moveCameraToCurrentPosition();
//   }
//
//   Future<void> _updateLocation(LatLng latLng) async {
//     _currentPosition = latLng;
//     List<Placemark> placemarks = await placemarkFromCoordinates(
//         _currentPosition.latitude, _currentPosition.latitude);
//
//     _markers = {
//       Marker(
//         markerId: MarkerId('selected_location'),
//         position: latLng,
//         infoWindow: InfoWindow(title: 'Selected Location'),
//       ),
//     };
//
//     _circles = {
//       Circle(
//         circleId: CircleId('radius_circle'),
//         center: latLng,
//         radius: _sliderValue,
//         fillColor: Colors.blue.withOpacity(0.3),
//         strokeColor: Colors.blue,
//         strokeWidth: 2,
//       ),
//     };
//     _moveCameraToCurrentPosition();
//     notifyListeners();
//   }
//
//   void updateSlider(double value) {
//     _sliderValue = value;
//     _updateLocation(_currentPosition);
//   }
//
//   void onMapTap(LatLng latLng) {
//     _updateLocation(latLng);
//     _moveCameraToCurrentPosition();
//   }
//
//   void _moveCameraToCurrentPosition() {
//     _mapController.moveCamera(CameraUpdate.newLatLng(_currentPosition));
//     }
// }