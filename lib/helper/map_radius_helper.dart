
import 'package:apple_maps_flutter/apple_maps_flutter.dart' as apple;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapRadiusHelper {
  static double kmToMeters(double km) => km * 1000;

  // FIXED: Calculate actual LatLng coordinates from distance
  static apple.LatLngBounds distanceToBounds(apple.LatLng center, double km) {
    final metersPerDegree = 111000; // Rough meters per degree latitude
    final delta = km * 1000 / metersPerDegree;

    return apple.LatLngBounds(
      southwest:apple. LatLng(
          center.latitude - delta,
          center.longitude - delta
      ),
      northeast: apple.LatLng(
          center.latitude + delta,
          center.longitude + delta
      ),
    );
  }


  // Dynamic bounds based on camera zoom + distance
  static LatLngBounds getBounds(LatLng center, double km) {
    const metersPerDegree = 111000; // Earth curvature approx
    final delta = (km * 1000) / metersPerDegree;

    return LatLngBounds(
      southwest: LatLng(center.latitude - delta, center.longitude - delta),
      northeast: LatLng(center.latitude + delta, center.longitude + delta),
    );
  }
}
