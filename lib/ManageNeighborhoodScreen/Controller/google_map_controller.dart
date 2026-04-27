import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../AppUtils/google_Location_service.dart';
import '../../AppUtils/app_constant.dart';
import '../../ManageNeighborhoodScreen/Controller/select_place_controller.dart';
import '../../AppUtils/app_image.dart';
import '../../AppUtils/marker_change_icon.dart';
import '../../AppUtils/shared_preferences.dart';
import '../../CommonWidget/common_loading.dart';
import '../../Model/location_model_response.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/propertyapi_provider.dart';
import '../../helper/map_radius_helper.dart';

class GoogleMapComponentController extends ChangeNotifier {
  LatLng _currentPosition = const LatLng(0.0, 0.0);

  Set<Marker> _markers = {};
  final Set<Circle> _circles = {};
  double _sliderValue = 25;
  String address = "";
  String propertyType = "";
  bool _isLoading = false;
  final _myRepo = PropertyProviderAPI();

  LatLng get currentPosition => _currentPosition;
  final SuggestionsController<LocationModelResponseDatum>
  suggestionsController = SuggestionsController();
  TextEditingController searchTextController = TextEditingController();

  Set<Marker> get markers => _markers;
  SelectedPlace? _selectedPlace;

  SelectedPlace? get selectedPlace => _selectedPlace;

  Set<Circle> get circles => _circles;

  double get sliderValue => _sliderValue;

  bool get isLoading => _isLoading;

  late GoogleMapController _mapController;
  static const CircleId _circleId = CircleId('search_circle'); // ✅ Fixed ID

  // GoogleMapComponentController() {
  //   WidgetsBinding.instance.addPostFrameCallback((_) => determinePosition());
  // }

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
    // 🔥 CALL HERE - Safe after map ready

    determinePosition();
  }

  // ✅ FIXED: Single circle (no accumulation!)
  void _updateCircle(double newRadius) {
    _circles.removeWhere((circle) => circle.circleId == _circleId);

    _circles.add(
      Circle(
        circleId: _circleId,
        center: _currentPosition,
        radius: MapRadiusHelper.kmToMeters(sliderValue),
        fillColor: Colors.red.withOpacity(0.3),
        strokeColor: Colors.red,
        strokeWidth: 2,
        visible: true,
        consumeTapEvents: true,
      ),
    );

    notifyListeners();
  }

  Future<void> setSliderValue(double value) async {
    _sliderValue = value.clamp(0.0, 100.0);
    _circles.clear();

    _updateCircle(_sliderValue);

    await _mapController.animateCamera(
      CameraUpdate.newLatLngBounds(
        MapRadiusHelper.getBounds(currentPosition, sliderValue),
        80,
      ),
    );

    notifyListeners();
  }

  // ✅ Optimized math (cached constants)
  static const double _zoomBase = 16.8;
  static const double _zoomScale = 0.1;
  static const double _radiusBase = 200;
  static const double _radiusZoomRef = 16.5;

  double sliderToZoom(double sliderValue) =>
      (_zoomBase - (sliderValue * _zoomScale)).clamp(7.0, 18.0);

  double zoomToRadius(double zoom) =>
      (_radiusBase * pow(2, (_radiusZoomRef - zoom))).clamp(100, 50000);

  Future<void> determinePosition() async {
    _isLoading = true;
    notifyListeners(); // UI shows loader

    try {
      // ✅ 1. Load saved location FIRST
      await _loadSavedLocation();

      printLog("location", "✅ Service: $_currentPosition | $address");
      // ✅ 5. Update map markers
      if (_currentPosition != null) {
        updateMarkerAndCircle(_currentPosition!);
      }
    } catch (e) {
      printLog("location", "❌ Error → MLS fallback: $e");
      // Service already handles MLS fallback
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    // ✅ Your existing camera animation
    await Future.delayed(Duration(milliseconds: 300));
    if (_mapController != null && _currentPosition != null) {
      await _mapController.animateCamera(
        CameraUpdate.newLatLngBounds(
          MapRadiusHelper.getBounds(currentPosition, _sliderValue),
          80,
        ),
      );
    }
  }

  Future<void> _loadSavedLocation() async {
    final saved = PrefUtils().getLocationPerson();

    if (saved != null &&
        _isValidPosition(LatLng(saved.lat ?? 0, saved.lng ?? 0))) {
      _currentPosition = LatLng(saved.lat!, saved.lng!);
      address = saved.description ?? "";
      propertyType = saved.propertyType ?? "";
      _sliderValue = double.tryParse(saved.placeId ?? "25") ?? 25;
      printLog("location", "✅ Loaded saved: $address");
      searchTextController.text = address;
      _selectedPlace = SelectedPlace(
        description: address,
        placeId: _sliderValue.toInt().toString(),
        lat: saved.lat,
        lng: saved.lng,
        propertyType: propertyType,
      );
    } else {
      // ✅ SINGLE LINE - AppAppleLocationService handles GPS + MLS fallback
      final result = await AppGoogleLocationService().initializeLiveLocation();

      // ✅ Extract LatLng + Address
      _currentPosition = result['latLng'];
      address = result['address'] as String ?? "";
      _selectedPlace = SelectedPlace(
        description: address,
        placeId: _sliderValue.toInt().toString(),
        lat: _currentPosition.latitude,
        lng: _currentPosition.longitude,
        propertyType: propertyType,
      );
      searchTextController.text = address;
    }
  }

  bool _isValidPosition(LatLng pos) {
    return pos.latitude != 0 &&
        pos.longitude != 0 &&
        pos.latitude.abs() <= 90 &&
        pos.longitude.abs() <= 180;
  }

  // ✅ FIXED: Single circle, no duplicates
  Future<void> updateMarkerAndCircle(LatLng position) async {
    final displayPos = _isValidPosition(position) ? position : _currentPosition;

    // Marker
    final iconBytes = await getBytesFromAsset(
      AssetsImage.currentLocationMarkerIcon,
      100,
    );
    _markers = {
      Marker(
        markerId: const MarkerId('current_location'),
        position: displayPos,
        icon: BitmapDescriptor.fromBytes(iconBytes),
        infoWindow: InfoWindow(
          title: address.isNotEmpty ? address : 'Current Location',
        ),
      ),
    };
    _updateCircle(_sliderValue);
    await _mapController.animateCamera(
      CameraUpdate.newLatLngBounds(
        MapRadiusHelper.getBounds(currentPosition, sliderValue),
        80,
      ),
    );
    // // Single circle
    // if (address.isNotEmpty) {
    //   _updateCircle(_sliderValue);
    //   await _mapController.animateCamera(
    //     CameraUpdate.newLatLngBounds(
    //       MapRadiusHelper.getBounds(currentPosition, sliderValue),
    //       80,
    //     ),
    //   );
    // } else {
    //   _circles.clear();
    // }

    notifyListeners();
  }

  void _moveToCurrentPosition() {
    _mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _currentPosition,
          zoom: sliderToZoom(_sliderValue),
        ),
      ),
    );
  }

  void updatePosition(LatLng position) {
    _currentPosition = position;
    updateMarkerAndCircle(position);

    notifyListeners();
  }

  void setAddressofLocation(double lat, double lng, String newAddress) {
    if (!_isValidPosition(LatLng(lat, lng))) return;

    address = newAddress;
    _currentPosition = LatLng(lat, lng);

    PrefUtils().saveSelectedPlace(
      SelectedPlace(
        description: address,
        placeId: _sliderValue.toInt().toString(),
        propertyType: propertyType,
        lat: lat,
        lng: lng,
      ),
    );

    updateMarkerAndCircle(_currentPosition);
    notifyListeners();
  }

  // ✅ FIXED: Proper clear
  void addressClear() {
    address = "";

    searchTextController.text = "";
    _markers.clear();
    _circles.clear();
    _sliderValue = 25;

    PrefUtils().saveSelectedPlace(
      SelectedPlace(
        description: "",
        placeId: "",
        lat: 0.0,
        lng: 0.0,
        propertyType: propertyType,
      ),
    );

    _currentPosition = const LatLng(43.6532, -79.3832);
    notifyListeners();
  }

  Future<void> initCall() async {
    final location = PrefUtils().getLocationPerson();
    if (location?.description == "Clear") {
      addressClear();
    } else if (location != null &&
        _isValidPosition(LatLng(location.lat ?? 0, location.lng ?? 0))) {
      address = location.description ?? "";
      propertyType = location.propertyType ?? "";
      _sliderValue = double.tryParse(location.placeId ?? "25") ?? 25;
      _currentPosition = LatLng(location.lat!, location.lng!);
      await updateMarkerAndCircle(_currentPosition);
    }
    notifyListeners();
  }

  void setValuePropertyType(String name) {
    if (propertyType != name) {
      propertyType = name;
      notifyListeners();
    }
  }

  Future<List<LocationModelResponseDatum>> getLocationSuggestions(
    String query,
  ) async {
    if (query.isNotEmpty && query.trim() != "") {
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

  Future<void> setSelectedPlace({
    required String description,
    required String placeId,
    required BuildContext context,
    double? lng,
    double? lat,
  }) async {
    printLog("key", "$lat$lng");
    _selectedPlace = SelectedPlace(
      description: description,
      placeId: placeId,
      lat: lat,
      lng: lng,
    );
    updatePosition(LatLng(lat ?? 0.0, lng ?? 0.0));
    await _mapController.animateCamera(
      CameraUpdate.newLatLngBounds(
        MapRadiusHelper.getBounds(currentPosition, sliderValue),
        80,
      ),
    );
    notifyListeners();
  }

  void setClearSearch(String value) {
    if (value == "") {

      addressClear();
      suggestionsController.close();
    }
    notifyListeners();
  }
}
