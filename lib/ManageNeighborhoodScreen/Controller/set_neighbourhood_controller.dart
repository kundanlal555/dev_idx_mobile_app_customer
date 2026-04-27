import 'dart:async';

import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geolocator/geolocator.dart';
import '../../AppUtils/app_apple_location_service.dart' hide LatLng;
import '../../AppUtils/app_export_file.dart';

import '../../AppUtils/marker_change_icon.dart' show getBytesFromAsset;
import '../../Model/location_model_response.dart';
import '../../helper/map_radius_helper.dart';

class NeighborhoodProvider with ChangeNotifier {
  LatLng? _currentPosition; // ✅ Toronto (Canada default)
  Set<Annotation> _markers = {};
  final Map<CircleId, Circle> _circles = {};
  SelectedPlace? _selectedPlace;
  final _myRepo = PropertyProviderAPI();

  SelectedPlace? get selectedPlace => _selectedPlace;

  Map<CircleId, Circle> get circles => _circles;
  bool _isLoading = false;
  final SuggestionsController<LocationModelResponseDatum>
  suggestionsController = SuggestionsController();
  TextEditingController searchTextController = TextEditingController();

  bool get isLoading => _isLoading;

  Set<Annotation> get markers => _markers;
  double _sliderValue = 25;

  double get sliderValue => _sliderValue;
  String address = "";
  String propertyType = "";
  AppleMapController? _mapController;

  AppleMapController? get mapController => _mapController;

  LatLng? get currentPosition =>
      _currentPosition ?? const LatLng(43.6532, -79.3832);

  // ... getters
  void setMapController(AppleMapController controller) {
    _mapController = controller;
    determinePosition();
  }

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
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(
          MapRadiusHelper.distanceToBounds(_currentPosition!, _sliderValue),
          80,
        ),
      );
    }
  }

  Future<void> _loadSavedLocation() async {
    final saved = PrefUtils().getLocationPerson();

    if (saved != null &&
        _isValidLatLng(LatLng(saved.lat ?? 0, saved.lng ?? 0))) {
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
    }
    else {
      // ✅ SINGLE LINE - AppAppleLocationService handles GPS + MLS fallback
      final result = await AppAppleLocationService().initializeLiveLocation();

      // ✅ Extract LatLng + Address
      _currentPosition = result['latLng'];
      address = result['address'] as String ?? "";
      _selectedPlace = SelectedPlace(
        description: address,
        placeId: _sliderValue.toInt().toString(),
        lat: _currentPosition?.latitude ?? 0.0,
        lng: _currentPosition?.longitude ?? 0.0,
        propertyType: propertyType,
      );
      searchTextController.text = address;
    }
  }

  // ✅ NEW: Validate lat/lng (not 0.0,0.0 or ocean)
  bool _isValidLatLng(LatLng position) {
    return position.latitude != 0.0 &&
        position.longitude != 0.0 &&
        position.latitude >= -90 &&
        position.latitude <= 90 &&
        position.longitude >= -180 &&
        position.longitude <= 180;
  }

  void setValuePropertyType(String name) {

    if (propertyType != name) {
      propertyType = name;
      // ✅ Schedule this to run AFTER current build
      notifyListeners();
    }
  }

  // ✅ FIXED: updateMarkerAndCircle with validation
  Future<void> updateMarkerAndCircle(LatLng position) async {
    // ✅ Use valid position or Toronto fallback

    if (_mapController == null) return;

    final displayPos = _isValidLatLng(position) ? position : _currentPosition;

    printLog(
      "map",
      "Displaying: ${displayPos!.latitude.toString()}, ${displayPos.longitude.toString()}",
    );

    final Uint8List startIcon = await getBytesFromAsset(
      AssetsImage.currentLocationMarkerIcon,
      100,
    );

    _markers = {
      Annotation(
        icon: BitmapDescriptor.fromBytes(startIcon),
        annotationId: AnnotationId('selected_location'),
        position: displayPos,
        infoWindow: InfoWindow(
          title: address.isNotEmpty ? address : 'Current Location',
        ),
      ),
    };

    setSliderValue(_sliderValue);
    notifyListeners();
  }

  Future<void> setSliderValue(double value) async {
    _sliderValue = value.clamp(0.0, 100.0);
    _circles.clear();

    if (currentPosition != null) {
      _updateCircle();

      await _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(
          MapRadiusHelper.distanceToBounds(currentPosition!, sliderValue),
          80,
        ),
      );
    }

    notifyListeners();
  }

  void _updateCircle() {
    final now = DateTime.now();
    final idString = now.toIso8601String(); // e.g. "2025-05-30T15:45:00.123"
    final circle = Circle(
      circleId: CircleId(idString),
      center: currentPosition!,
      radius: MapRadiusHelper.kmToMeters(_sliderValue),
      fillColor: Colors.red.withOpacity(0.3),
      strokeColor: Colors.red,
      strokeWidth: 2,
      visible: true,
      consumeTapEvents: true,
    );
    _circles[circle.circleId] = circle;
    notifyListeners();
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
    printLog("key", description);
    _selectedPlace = SelectedPlace(
      description: description,
      placeId: placeId,
      lat: lat,
      lng: lng,
    );
    updatePosition(LatLng(lat ?? 0.0, lng ?? 0.0));
    await _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        MapRadiusHelper.distanceToBounds(currentPosition!, sliderValue),
        80,
      ),
    );
    notifyListeners();
  }

  void updatePosition(LatLng position) {
    _currentPosition = position;
    updateMarkerAndCircle(position);

    notifyListeners();
  }

  void setClearSearch(String value) {
    if (value == "") {
      addressClear();
      suggestionsController.close();
    }
    notifyListeners();
  }

  // ✅ FIXED: Proper clear
  void addressClear() {
    address = "";
    searchTextController.text = "";
    _markers.clear();
    _circles.clear();



    notifyListeners();
  }
}
