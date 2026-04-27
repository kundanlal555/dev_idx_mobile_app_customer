import 'dart:io';

import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geocoding/geocoding.dart';
import 'package:idx_client_app/AppUtils/google_Location_service.dart';

import '../../AppUtils/app_apple_location_service.dart';
import '../../AppUtils/app_export_file.dart';

import 'package:geolocator/geolocator.dart';

import '../../Model/location_model_response.dart';

class SetLocationPageController extends ChangeNotifier {
  SelectedPlace? _selectedPlace;
  String address = "";
  LatLng _currentPosition = const LatLng(0.0, 0.0);

  Set<Annotation> _markers = {};
  Set<Circle> _circles = {};
  double _sliderValue = 25;
  late AppleMapController _mapController;

  LatLng get currentPosition => _currentPosition;

  Set<Annotation> get markers => _markers;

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
("_currentPosition");
(_currentPosition.toString());
    searchTextController.text = description;
    address = description;
    suggestionsController.close();


    notifyListeners();
    _updateLocation(_currentPosition);
  }

  SetLocationPageController() {
    initialize();
  }


  // void setMapController(AppleMapController controller) {
  //   _mapController = controller;
  //
  // }



  Future<void> initialize() async {
    // ✅ ALWAYS set a default location, even if GPS fails
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      ("GPS disabled - using fallback services");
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
    ("Setting up map at: $_currentPosition");
    _updateLocation(_currentPosition);
    notifyListeners();
  }


  Future<void> _updateLocation(LatLng latLng) async {
    _markers = {
      Annotation(
        annotationId: AnnotationId('selected_location'),
        position: _currentPosition,
        infoWindow: InfoWindow(title: 'Selected Location'),
      ),
    };

    _circles = {
      Circle(
        circleId: CircleId('radius_circle'),
        center: latLng,
        radius: _sliderValue,
        fillColor: Colors.blue.withOpacity(0.3),
        strokeColor: Colors.blue,
        strokeWidth: 2,
      ),
    };
    _moveCameraToCurrentPosition();
    notifyListeners();
  }

  void updateSlider(double value) {
    _sliderValue = value;
    _updateLocation(_currentPosition);
  }

  void onMapTap(LatLng latLng) {
    _updateLocation(latLng);
    _moveCameraToCurrentPosition();
  }

  void _moveCameraToCurrentPosition() {
    // ✅ Safe null check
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
      ApiResponse<LocationModelResponse?> response = await _myRepo
          .locationSearchResponse(query);

      if (response.success == false) {
        showValidationDialog(response.message);
        return [];
      } else {
        return response.data?.data ?? [];
      }
    }
    return [];
  }

  void reset() {
    markers.clear();
    _currentPosition = const LatLng(0.0, 0.0);
    notifyListeners();
  }

  void setMapController(AppleMapController controller) {
    _mapController = controller;
    _updateLocation(currentPosition);
    _moveCameraToCurrentPosition();
  }

  void setAddress({
    required String description,
    required String placeId,
    required double lat,
    required double lng,
  }) {
    _markers.clear();
    ("lkdkldklklsdflksdkf${lat}");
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

