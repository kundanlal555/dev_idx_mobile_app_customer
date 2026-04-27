import 'dart:math';

import 'package:apple_maps_flutter/apple_maps_flutter.dart';

class MapUtils {
  static double haversine(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371.0 * 1000;  // Earth radius in meters
    final dLat = (lat2 - lat1).toRadians();
    final dLon = (lon2 - lon1).toRadians();
    final lat1Rad = lat1.toRadians();
    final lat2Rad = lat2.toRadians();

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static Map<String, dynamic> findCenterAndRadius(
      double gridLatPos, double gridLngPos,
      double gridLat, double gridLng,
      ) {
    final center = LatLng(gridLat, gridLng);
    final distance = haversine(gridLat, gridLng, gridLatPos, gridLngPos);
    final radius = max(1000.0, distance * 1.1);  // Buffer for full coverage
    return {
      'center': center,
      'distance': distance.toStringAsFixed(2),
      'radius': radius.toInt(),
    };
  }
}

// Extension for degrees to radians
extension on num {
  num toRadians() => this * (pi / 180);
}
