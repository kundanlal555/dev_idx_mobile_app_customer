

import 'package:apple_maps_flutter/apple_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:idx_client_app/AppUtils/shared_preferences.dart';

import '../ManageNeighborhoodScreen/Controller/select_place_controller.dart';




import '../Model/property_model.dart';

class AppAppleLocationService {
  static final AppAppleLocationService _instance = AppAppleLocationService._internal();
  factory AppAppleLocationService() => _instance;
  AppAppleLocationService._internal();

  LatLng? liveLocation;
  String? currentAddress; // ✅ Address storage
  String? currentCountryCode;
  int currentMlsId = 1;
  bool isLoading = false;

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

  /// 🔥 MAIN METHOD: Returns LatLng + Address
  /// Order: 1. Saved search → 2. GPS → 3. MLS default
  Future<Map<String, dynamic>> initializeLiveLocation({
    bool locationOff = false,
  }) async {
    if (isLoading) return {'latLng': null, 'address': null};

    isLoading = true;

    try {
      // ✅ 1. FIRST PRIORITY: SAVED SEARCH LOCATION
      final SelectedPlace? savedPlace = PrefUtils().getLocationPerson();
      if (savedPlace!.description!="" ) {
        liveLocation = LatLng(savedPlace.lat!, savedPlace.lng!);
        currentAddress = savedPlace.description;
        currentMlsId = PrefUtils().getUserModel()?.mlsIds?.first ?? 1;
        currentCountryCode = mlsCountryCodes[currentMlsId];

        await _saveLocation();

        return {
          'latLng': liveLocation,
          'address': currentAddress,
          'mlsId': currentMlsId,
        };
      }

      // ✅ 2. USER SAYS “LOCATION OFF” OR NO SAVED SEARCH
      if (locationOff) return await _setMlsDefaultWithAddress();

      // ✅ 3. GPS: CHECK SERVICE & PERMISSION
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return await _setMlsDefaultWithAddress();

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.whileInUse &&
            permission != LocationPermission.always) {
          return await _setMlsDefaultWithAddress();
        }
      }

      // ✅ 4. GET LIVE LOCATION
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );

      liveLocation = LatLng(position.latitude, position.longitude);

      // ✅ 5. GET ADDRESS (empty = "Live Location")
      currentAddress = await _getAddressFromCoords(liveLocation!);
      if (currentAddress?.isEmpty != false) {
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

  /// ✅ MLS FALLBACK (if saved search is empty, GPS off, or GPS fails)
  /// ✅ MLS FALLBACK (if saved search is empty, GPS off, or GPS fails)
  Future<Map<String, dynamic>> _setMlsDefaultWithAddress() async {
    final List<PropertyModel> homeList = PrefUtils().getHomeModel()??[];

    // ✅ 1. IF saveHomeModel has a valid location → use that instead of pure MLS
    if (homeList.isNotEmpty) {
      final PropertyModel first = homeList[0];
      if (first.lat != null && first.lng != null) {
        liveLocation = LatLng(first.lat!, first.lng!);
        currentAddress = first.address;

        await _saveLocation();

        return {
          'latLng': liveLocation,
          'address': currentAddress,
          'mlsId': currentMlsId,
        };
      }
    }

    // ✅ 2. OTHERWISE: FALL BACK TO PURE MLS DEFAULT (Edmonton / New York)
    final companyDetail = PrefUtils().getUserModel();
    currentMlsId = companyDetail?.mlsIds?.first ?? 1;

    liveLocation = mlsLocations[currentMlsId]!;
    currentAddress = mlsAddresses[currentMlsId]!;
    currentCountryCode = mlsCountryCodes[currentMlsId];

    await _saveLocation();

    return {
      'latLng': liveLocation,
      'address': currentAddress,
      'mlsId': currentMlsId,
    };
  }


  /// ✅ Reverse geocoding – get address from LatLng
  Future<String?> _getAddressFromCoords(LatLng coords) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coords.latitude,
        coords.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        return place.locality ??
            place.administrativeArea ??
            place.country ??
            "Unknown";
      }
    } catch (e) {

    }
    return mlsAddresses[currentMlsId] ?? 'Unknown location';
  }

  /// ✅ Get country code from LatLng
  Future<String?> _getCountryCode(LatLng coords) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coords.latitude,
        coords.longitude,
      );
      return placemarks.isNotEmpty ? placemarks.first.country : null;
    } catch (e) {
      return mlsCountryCodes[currentMlsId];
    }
  }

  /// ✅ Save current location to shared prefs
  Future<void> _saveLocation() async {
    if (liveLocation == null) return;
    await PrefUtils().saveSelectedPlace(
      SelectedPlace(
        lat: liveLocation!.latitude,
        lng: liveLocation!.longitude,
        description: currentAddress ?? '',
        placeId: PrefUtils().getLocationPerson()?.placeId??"25",
        propertyType: PrefUtils().getLocationPerson()?.propertyType??"",
      ),
    );
  }

  /// 🔥 Distance calculation (meters → km)
  static double distanceTo(LatLng propertyLocation) {
    final service = _instance;
    if (service.liveLocation == null) return 0.0;
    return Geolocator.distanceBetween(
      service.liveLocation!.latitude,
      service.liveLocation!.longitude,
      propertyLocation.latitude,
      propertyLocation.longitude,
    ) /
        1000;
  }

  /// ✅ Getters
  LatLng? get location => liveLocation;
  String? get address => currentAddress;
  String? get countryCode => currentCountryCode;
  int get mlsId => currentMlsId;
  bool get loading => isLoading;
}

// lib/services/app_apple_location_service.dart
// import 'dart:convert';
// import 'dart:math';
//
// import 'package:apple_maps_flutter/apple_maps_flutter.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:idx_client/AppUtils/shared_preferences.dart';
//
//
// import '../ManageNeighborhoodScreen/Controller/select_place_controller.dart';
//
// // lib/utils/default_location.dart
// import 'dart:convert';
// // ✅ TOP: Add this import
//
//
// class AppAppleLocationService {
//     static final AppAppleLocationService _instance = AppAppleLocationService._internal();
//   factory AppAppleLocationService() => _instance;
//   AppAppleLocationService._internal();
//
//   LatLng? liveLocation;
//   String? currentAddress;  // ✅ NEW: Address storage
//   String? currentCountryCode;
//   int currentMlsId = 1;
//   bool isLoading = false;
//
//   static const Map<int, LatLng> mlsLocations = {
//     1: LatLng(53.5444, -113.4909), // Edmonton
//     2: LatLng(40.7128, -73.9352),  // New York
//   };
//
//   LocationBounds? currentBounds;
//
//   Future<Map<String, dynamic>> initializeLiveLocation({bool locationOff = false}) async {
//     if (isLoading) return {'latLng': null, 'address': null, 'boundsParams': {}};
//     isLoading = true;
//
//     // ✅ Fix 1: Check permission status (await if async)
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (locationOff || !serviceEnabled) {
//       return await _setMlsDefaultWithBounds();
//     }
//
//     // ✅ Rest of your GPS logic...
//     try {
//       // GPS permission check
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) return await _setMlsDefaultWithBounds();
//
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         return await _setMlsDefaultWithBounds();
//       }
//
//       // ✅ GPS success - still use MLS bounds for API
//       Position position = await Geolocator.getCurrentPosition(/* ... */);
//       liveLocation = LatLng(position.latitude, position.longitude);
//       final companyDetail = PrefUtils().getUserModel();
//      currentMlsId = companyDetail?.mlsIds?.first ?? 1;
//       // ✅ MLS bounds (independent of GPS)
//       currentBounds = getDefaultBoundsFromJson(currentMlsId==1?"crea":"newyorkgrid");
//       currentAddress = await _getAddressFromCoords(liveLocation!);
//
//       return {
//         'latLng': liveLocation,
//         'address': currentAddress,
//         'boundsParams': buildBoundsParams(currentBounds!), // ✅ Now works
//       };
//     } catch (e) {
//       return await _setMlsDefaultWithBounds();
//     } finally {
//       isLoading = false;
//     }
//   }
//     Future<String?> _getAddressFromCoords(LatLng coords) async {
//       try {
//         List<Placemark> placemarks = await placemarkFromCoordinates(
//           coords.latitude,
//           coords.longitude,
//         );
//
//         if (placemarks.isNotEmpty) {
//           Placemark place = placemarks[0];
//           return place.locality ?? place.administrativeArea ?? place.country??"Unknown";
//         }
//       } catch (e) {
//         'Address lookup failed: $e');
//       }
//       return mlsAddresses[currentMlsId] ?? 'Unknown location';
//     }
//
//
//     Future<Map<String, dynamic>> _setMlsDefaultWithBounds() async {
//     currentBounds = getDefaultBoundsFromJson(PrefUtils().getMls());
//     liveLocation = LatLng(currentBounds!.latitude, currentBounds!.longitude);
//     currentAddress = addressForBounds(currentBounds!);
//     currentCountryCode = countryCodeForBounds(currentBounds!);
//
//     return {
//       'latLng': liveLocation,
//       'address': currentAddress,
//       'boundsParams': buildBoundsParams(currentBounds!), // ✅ Now works
//     };
//   }
// }
//
// class LocationBounds {
//   final double minLat, maxLat, minLng, maxLng, latitude, longitude;
//   const LocationBounds({
//     required this.minLat, required this.maxLat,
//     required this.minLng, required this.maxLng,
//     required this.latitude, required this.longitude,
//   });
// }
//
// const LocationBounds canadaBounds = LocationBounds(
//   minLat: 41.67, maxLat: 83.11, minLng: -141.0, maxLng: -52.62,
//   latitude: 62.39, longitude: -96.81,
// );
//
// const LocationBounds newYorkBounds = LocationBounds(
//   minLat: 40.49, maxLat: 45.01, minLng: -79.76, maxLng: -71.85,
//   latitude: 43.00, longitude: -75.00,
// );
//
// class MlsItem {
//   final int? id; final String? name;
//   const MlsItem({this.id, this.name});
//   factory MlsItem.fromJson(Map<String, dynamic> json) =>
//       MlsItem(id: json['id'] as int?, name: json['name'] as String?);
// }
//
// LocationBounds getDefaultBoundsFromJson(String? mlsRaw) {
//   try {
//     if (mlsRaw == null || mlsRaw.isEmpty) return canadaBounds;
//     final decoded = jsonDecode(mlsRaw);
//     if (decoded is! List) return canadaBounds;
//     final mlsList = decoded.whereType<Map<String, dynamic>>().map(MlsItem.fromJson).toList();
//     final names = mlsList.map((m) => (m.name ?? '').toLowerCase().trim()).toList();
//     if (names.contains('crea')) return canadaBounds;
//     if (names.contains('newyorkgrid')) return newYorkBounds;
//     return canadaBounds;
//   } catch (_) { return canadaBounds; }
// }
//
// Map<String, String> buildBoundsParams(LocationBounds bounds) {
//   final centerLat = (bounds.minLat + bounds.maxLat) / 2;
//   final centerLng = (bounds.minLng + bounds.maxLng) / 2;
//   return {
//     'lat_min': bounds.minLat.toString(), 'lat_max': bounds.maxLat.toString(),
//     'lng_min': bounds.minLng.toString(), 'lng_max': bounds.maxLng.toString(),
//     'center_lat': centerLat.toString(), 'center_lng': centerLng.toString(),
//   };
// }
//
// String addressForBounds(LocationBounds bounds) =>
//     bounds == newYorkBounds ? 'New York' : 'Canada';
//
// String countryCodeForBounds(LocationBounds bounds) =>
//     bounds == newYorkBounds ? 'US' : 'CA';
//
//
//
//
// ─── Stub types (replaced by real Flutter/plugin types in the actual app) ────
// //
// // class LatLng {
// //   final double latitude;
// //   final double longitude;
// //   const LatLng(this.latitude, this.longitude);
// //
// //   @override
// //   bool operator ==(Object other) =>
// //       other is LatLng &&
// //           other.latitude == latitude &&
// //           other.longitude == longitude;
// //
// //   @override
// //   int get hashCode => Object.hash(latitude, longitude);
// //
// //   @override
// //   String toString() => 'LatLng($latitude, $longitude)';
// // }
// //
// // // ─────────────────────────────────────────────────────────────────────────────
// // // AppAppleLocationService
// // // ─────────────────────────────────────────────────────────────────────────────
// //
// // // lib/AppUtils/app_apple_location_service.dart
// //
// // // ✅ LocationBounds (inline - no separate file needed)
// // class LocationBounds {
// //   final double minLat, maxLat, minLng, maxLng, latitude, longitude;
// //   const LocationBounds({
// //     required this.minLat, required this.maxLat,
// //     required this.minLng, required this.maxLng,
// //     required this.latitude, required this.longitude,
// //   });
// // }
// //
// // const LocationBounds canadaBounds = LocationBounds(
// //   minLat: 41.67, maxLat: 83.11, minLng: -141.0, maxLng: -52.62,
// //   latitude: 62.39, longitude: -96.81,
// // );
// //
// // const LocationBounds newYorkBounds = LocationBounds(
// //   minLat: 40.49, maxLat: 45.01, minLng: -79.76, maxLng: -71.85,
// //   latitude: 43.00, longitude: -75.00,
// // );
// //
// // class AppAppleLocationService {
// //   static final AppAppleLocationService _instance = AppAppleLocationService._internal();
// //   factory AppAppleLocationService() => _instance;
// //   AppAppleLocationService._internal();
// //
// //   LatLng? liveLocation;
// //   String? currentAddress;
// //   String? currentCountryCode;
// //   int currentMlsId = 1;
// //   bool isLoading = false;
// //   LocationBounds? currentBounds;
// //
// //   // ✅ YOUR ORIGINAL mlsLocations (kept for fallback)
// //   static const Map<int, LatLng> mlsLocations = {
// //     1: LatLng(53.5444, -113.4909), // Edmonton
// //     2: LatLng(40.7128, -73.9352),  // New York
// //   };
// //
// //   static const Map<int, String> mlsAddresses = {
// //     1: 'Edmonton', 2: 'New York',
// //   };
// //
// //   // 🔥 MAIN METHOD WITH BOUNDS SUPPORT
// //   Future<Map<String, dynamic>> initializeLiveLocation({bool locationOff = false}) async {
// //     if (isLoading) return {'latLng': null, 'address': null, 'boundsParams': {}};
// //     isLoading = true;
// //
// //     try {
// //       // STEP 1: Saved location
// //       String? savedAddress = PrefUtils().getLocationPerson()?.description;
// //       if (savedAddress?.isNotEmpty == true) {
// //         SelectedPlace? savedPlace = PrefUtils().getLocationPerson();
// //         if (savedPlace != null) {
// //           liveLocation = LatLng(savedPlace.lat ?? 0.0, savedPlace.lng ?? 0.0);
// //           currentAddress = savedAddress;
// //           currentBounds = _getBoundsFromMlsId(currentMlsId);
// //         }
// //         isLoading = false;
// //         return {
// //           'latLng': liveLocation,
// //           'address': currentAddress,
// //           'boundsParams': _buildBoundsParams(currentBounds!),
// //         };
// //       }
// //
// //       // STEP 2: LOCATION OFF → MLS bounds immediately
// //       if (locationOff) return await _setMlsDefaultWithBounds();
// //
// //       // STEP 3: GPS flow (your original logic)
// //       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
// //       if (!serviceEnabled) return await _setMlsDefaultWithBounds();
// //
// //       LocationPermission permission = await Geolocator.checkPermission();
// //       if (permission == LocationPermission.denied) {
// //         permission = await Geolocator.requestPermission();
// //         if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
// //           return await _setMlsDefaultWithBounds();
// //         }
//       }
//
//       Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//         timeLimit: Duration(seconds: 10),
//       );
//
//       liveLocation = LatLng(position.latitude, position.longitude);
//       currentBounds = _getBoundsFromMlsId(currentMlsId);
//       currentAddress = await _getAddressFromCoords(liveLocation!);
//       currentCountryCode = await _getCountryCode(liveLocation!);
//
//       await _saveLocation();
//
//       return {
//         'latLng': liveLocation,
//         'address': currentAddress,
//         'boundsParams': _buildBoundsParams(currentBounds!),
//       };
//
//     } catch (e) {
//       'Location failed: $e');
//       return await _setMlsDefaultWithBounds();
//     } finally {
//       isLoading = false;
//     }
//   }
//
//   // ✅ MLS FALLBACK (location off)
//   Future<Map<String, dynamic>> _setMlsDefaultWithBounds() async {
//     final companyDetail = PrefUtils().getUserModel();
//     currentMlsId = companyDetail?.mlsIds?.first ?? 1;
//     currentBounds = _getBoundsFromMlsId(currentMlsId);
//
//     liveLocation = LatLng(currentBounds!.latitude, currentBounds!.longitude);
//     currentAddress = currentMlsId == 1 ? 'Edmonton' : 'New York';
//     currentCountryCode = currentMlsId == 1 ? 'CA' : 'US';
//
//     await _saveLocation();
//
//     return {
//       'latLng': liveLocation,
//       'address': currentAddress,
//       'boundsParams': _buildBoundsParams(currentBounds!),
//       'locationOff': true,
//     };
//   }
//
//   LocationBounds _getBoundsFromMlsId(int mlsId) {
//     return mlsId == 2 ? newYorkBounds : canadaBounds;
//   }
//
//   Map<String, String> _buildBoundsParams(LocationBounds bounds) {
//     final centerLat = (bounds.minLat + bounds.maxLat) / 2;
//     final centerLng = (bounds.minLng + bounds.maxLng) / 2;
//     return {
//       'lat_min': bounds.minLat.toString(),
//       'lat_max': bounds.maxLat.toString(),
//       'lng_min': bounds.minLng.toString(),
//       'lng_max': bounds.maxLng.toString(),
//       'center_lat': centerLat.toString(),
//       'center_lng': centerLng.toString(),
//     };
//   }
//
//   // YOUR ORIGINAL METHODS (unchanged)
//   Future<String?> _getAddressFromCoords(LatLng coords) async {
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         coords.latitude, coords.longitude,
//       );
//       if (placemarks.isNotEmpty) {
//         Placemark place = placemarks[0];
//         return place.locality ?? place.administrativeArea ?? place.country ?? "Unknown";
//       }
//     } catch (e) {
//       'Address lookup failed: $e');
//     }
//     return mlsAddresses[currentMlsId] ?? 'Unknown location';
//   }
//
//   Future<String?> _getCountryCode(LatLng coords) async {
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         coords.latitude, coords.longitude,
//       );
//       return placemarks.isNotEmpty ? placemarks.first.country : null;
//     } catch (e) {
//       return mlsCountryCodes[currentMlsId];
//     }
//   }
//
//   Future<void> _saveLocation() async {
//     if (liveLocation == null) return;
//     await PrefUtils().saveSelectedPlace(
//       SelectedPlace(
//         lat: liveLocation!.latitude,
//         lng: liveLocation!.longitude,
//         description: currentAddress ?? '',
//         placeId: '25',
//       ),
//     );
//   }
//
//   static const Map<int, String> mlsCountryCodes = {1: 'CA', 2: 'US'};
//
//   static double distanceTo(LatLng propertyLocation) {
//     final service = _instance;
//     if (service.liveLocation == null) return 0.0;
//     return Geolocator.distanceBetween(
//       service.liveLocation!.latitude,
//       service.liveLocation!.longitude,
//       propertyLocation.latitude,
//       propertyLocation.longitude,
//     ) / 1000;
//   }
//
//   Map<String, String> get boundsParams =>
//       currentBounds != null ? _buildBoundsParams(currentBounds!) : _buildBoundsParams(canadaBounds);
//
//   // Getters
//   LatLng? get location => liveLocation;
//   String? get address => currentAddress;
//   String? get countryCode => currentCountryCode;
//   bool get loading => isLoading;
// }
