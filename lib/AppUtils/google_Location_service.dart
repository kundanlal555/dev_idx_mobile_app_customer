// lib/AppUtils/app_google_location_service.dart
import 'package:google_maps_flutter/google_maps_flutter.dart';  // ✅ Google Maps LatLng
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:idx_client_app/AppUtils/shared_preferences.dart';
import '../ManageNeighborhoodScreen/Controller/select_place_controller.dart';
import '../Model/property_model.dart';

class AppGoogleLocationService {
  static final AppGoogleLocationService _instance = AppGoogleLocationService._internal();
  factory AppGoogleLocationService() => _instance;
  AppGoogleLocationService._internal();

  LatLng? liveLocation;  // ✅ Now google_maps_flutter.LatLng
  String? currentAddress;
  String? currentCountryCode;
  int currentMlsId = 1;
  bool isLoading = false;

  // ✅ MLS locations (same coords, now Google LatLng)
  static const Map<int, LatLng> mlsLocations = {
    1: LatLng(53.5444, -113.4909), // Edmonton
    2: LatLng(40.7128, -73.9352),  // New York
  };

  static const Map<int, String> mlsAddresses = {
    1: 'Edmonton',
    2: 'New York',
  };

  static const Map<int, String> mlsCountryCodes = {
    1: 'CA',
    2: 'US',
  };

  /// 🔥 IDENTICAL LOGIC - Just Google LatLng
  Future<Map<String, dynamic>> initializeLiveLocation({bool locationOff = false}) async {
    if (isLoading) return {'latLng': null, 'address': null};

    isLoading = true;

    try {
      // ✅ 1. SAVED SEARCH (Amritsar from your log)
      final SelectedPlace? savedPlace = PrefUtils().getLocationPerson();
      if (savedPlace != null && savedPlace.description!.isNotEmpty) {
        liveLocation = LatLng(savedPlace.lat!, savedPlace.lng!);
        currentAddress = savedPlace.description;
        currentMlsId = PrefUtils().getUserModel()?.mlsIds?.first ?? 1;
        currentCountryCode = mlsCountryCodes[currentMlsId]!;

        await _saveLocation();
        return {
          'latLng': liveLocation,
          'address': currentAddress,
          'mlsId': currentMlsId,
        };
      }

      // ✅ 2. LOCATION OFF → MLS DEFAULT
      if (locationOff) return await _setMlsDefaultWithAddress();

      // ✅ 3. GPS + PERMISSIONS (identical)
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return await _setMlsDefaultWithAddress();

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
          return await _setMlsDefaultWithAddress();
        }
      }

      // ✅ 4. LIVE GPS
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );

      liveLocation = LatLng(position.latitude, position.longitude);

      // ✅ 5. REVERSE GEOCODING (identical)
      currentAddress = await _getAddressFromCoords(liveLocation!);
      if (currentAddress?.isEmpty ?? true) {
        currentAddress = "Live Location (${liveLocation!.latitude.toStringAsFixed(4)}, ${liveLocation!.longitude.toStringAsFixed(4)})";
      }

      currentCountryCode = await _getCountryCode(liveLocation!);
      await _saveLocation();

      return {
        'latLng': liveLocation,
        'address': currentAddress,
        'mlsId': currentMlsId,
      };
    } catch (e) {
      return await _setMlsDefaultWithAddress();
    } finally {
      isLoading = false;
    }
  }

  // ✅ ALL OTHER METHODS IDENTICAL (just copy-paste)
  Future<Map<String, dynamic>> _setMlsDefaultWithAddress() async {
    final List<PropertyModel> homeList = PrefUtils().getHomeModel() ?? [];

    if (homeList.isNotEmpty) {
      final PropertyModel first = homeList[0];
      if (first.lat != null && first.lng != null) {
        liveLocation = LatLng(first.lat!, first.lng!);
        currentAddress = first.address;
        await _saveLocation();
        return {'latLng': liveLocation, 'address': currentAddress, 'mlsId': currentMlsId};
      }
    }

    // Pure MLS fallback
    final companyDetail = PrefUtils().getUserModel();
    currentMlsId = companyDetail?.mlsIds?.first ?? 1;
    liveLocation = mlsLocations[currentMlsId]!;
    currentAddress = mlsAddresses[currentMlsId]!;
    currentCountryCode = mlsCountryCodes[currentMlsId]!;

    await _saveLocation();
    return {'latLng': liveLocation, 'address': currentAddress, 'mlsId': currentMlsId};
  }

  Future<String?> _getAddressFromCoords(LatLng coords) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coords.latitude, coords.longitude,
      );
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        return place.locality ?? place.administrativeArea ?? place.country ?? "Unknown";
      }
    } catch (e) {}
    return mlsAddresses[currentMlsId] ?? 'Unknown location';
  }

  Future<String?> _getCountryCode(LatLng coords) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coords.latitude, coords.longitude,
      );
      return placemarks.isNotEmpty ? placemarks.first.country : null;
    } catch (e) {
      return mlsCountryCodes[currentMlsId];
    }
  }

  Future<void> _saveLocation() async {
    if (liveLocation == null) return;
    await PrefUtils().saveSelectedPlace(
      SelectedPlace(
        lat: liveLocation!.latitude,
        lng: liveLocation!.longitude,
        description: currentAddress ?? '',
        placeId: PrefUtils().getLocationPerson()?.placeId ?? "25",
        propertyType: PrefUtils().getLocationPerson()?.propertyType ?? "",
      ),
    );
  }

  static double distanceTo(LatLng propertyLocation) {
    final service = _instance;
    if (service.liveLocation == null) return 0.0;
    return Geolocator.distanceBetween(
      service.liveLocation!.latitude,
      service.liveLocation!.longitude,
      propertyLocation.latitude,
      propertyLocation.longitude,
    ) / 1000;
  }

  // Getters
  LatLng? get location => liveLocation;
  String? get address => currentAddress;
  String? get countryCode => currentCountryCode;
  int get mlsId => currentMlsId;
  bool get loading => isLoading;
}
