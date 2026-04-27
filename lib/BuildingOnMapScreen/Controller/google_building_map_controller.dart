import 'dart:ui' as ui;
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_cluster_manager_2/flutter_cluster_manager_2.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as googleMap;

import '../../AppUtils/app_constant.dart';
import '../../Model/cluster_response_model.dart';
import '../../Model/property_model.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/propertyapi_provider.dart';
import '../../RouteGenerate/route_name.dart';

class GoogleBuildingMarkerProvider extends ChangeNotifier {
  Set<googleMap.Marker> _markers = {};
  Completer<googleMap.GoogleMapController>? _controller;
  List<ClusterGoogleModel> _clusterList = [];
  bool _isBusy = false;
  List<Boundary> boundary = [];
  final List<PropertyModel> _propertyList = [];
  double _currentZoom = 12.0;
  final _myRepo = PropertyProviderAPI();

  final Set<googleMap.Polygon> _searchPolygons = {};
  final Set<String> _selectedIds = {};
  String? _activePropertyId;

  // Cluster manager
  ClusterManager<ClusterGoogleModel>? _clusterManager;

  // Getters
  Set<googleMap.Marker> get markers => _markers;

  Completer<googleMap.GoogleMapController>? get controller => _controller;

  List<ClusterGoogleModel> get clusterList => _clusterList;

  bool get isBusy => _isBusy;

  Set<googleMap.Polygon> get polygons => _searchPolygons;

  List<PropertyModel> get propertyList => _propertyList;

  double get currentZoom => _currentZoom;

  Set<String> get selectedIds => _selectedIds;

  String? get activePropertyId => _activePropertyId;

  ClusterGoogleModel? property;

  // ─── INIT ────────────────────────────────────────────────────────────────────

  Future<void> initIndividualMarkers(List<ClusterGoogleModel> properties,
      List<Boundary> boundary,) async {
    _clusterList = List.from(properties);
    this.boundary = List.from(boundary);
    _isBusy = true;
    notifyListeners();

    try {
      _initClusterManager(properties);
      if (boundary.isNotEmpty) {
        // Clear previous polygons
        _searchPolygons.clear();

        // Add new polygon with validated points
        _searchPolygons.add(
          googleMap.Polygon(
            polygonId: googleMap.PolygonId(
              'boundary-${DateTime
                  .now()
                  .millisecondsSinceEpoch}',
            ),
            points: convertBoundaryToLatLng(boundary),
            fillColor: Colors.purple.withOpacity(0.2),
            strokeColor: Colors.purple,
            strokeWidth: 3,
            zIndex: 2,
            consumeTapEvents: false,
          ),
        );
        await _fitBoundaryOnController(boundary);
      }
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void _initClusterManager(List<ClusterGoogleModel> properties) {
    _clusterManager = ClusterManager<ClusterGoogleModel>(
      properties,
      _onMarkersUpdated,
      markerBuilder: _buildMarker,
      levels: const [1, 2, 4, 6, 8, 12.5, 14.5, 16],
      stopClusteringZoom: 17.0,
      extraPercent: 0.2,
    );
  }

  // ─── CLUSTER MANAGER CALLBACKS ───────────────────────────────────────────────

  void _onMarkersUpdated(Set<googleMap.Marker> markers) {
    _markers = markers;
    notifyListeners();
  }

  Future<googleMap.Marker> _buildMarker(
      Cluster<ClusterGoogleModel> cluster,) async {
    if (cluster.isMultiple) {
      return googleMap.Marker(
        markerId: googleMap.MarkerId(
          'cluster_${cluster.location.latitude}_${cluster.location.longitude}',
        ),
        position: cluster.location,
        icon: await _clusterIcon(cluster.count),
        onTap: () => _onClusterTap(cluster),
      );
    } else {
      final item = cluster.items.first;
      final markerId = item.mlsNumber;
      final isSelected = _selectedIds.contains(markerId);

      return googleMap.Marker(
        markerId: googleMap.MarkerId(markerId),
        position: cluster.location,
        icon: await widgetToMarkerBitmap(price: item.price.toString()

        ),
        onTap: () => _onMarkerTap(item, markerId),
      );
    }
  }

  // ─── CLUSTER TAP ──────────────────────────────────────────────────────────────

  /// When a cluster is tapped, zoom into its bounds so the geohash
  /// recalculates and splits it into smaller clusters or individual markers.
  Future<void> _onClusterTap(Cluster<ClusterGoogleModel> cluster) async {
    property = null;
    notifyListeners();

    if (_controller?.isCompleted != true) return;
    final controller = await _controller!.future;

    final items = cluster.items;
    if (items.length <= 1) return;

    // Calculate the bounding box of all items in this cluster.
    double minLat = items.first.location.latitude;
    double maxLat = items.first.location.latitude;
    double minLng = items.first.location.longitude;
    double maxLng = items.first.location.longitude;

    for (final item in items) {
      final lat = item.location.latitude;
      final lng = item.location.longitude;
      minLat = math.min(minLat, lat);
      maxLat = math.max(maxLat, lat);
      minLng = math.min(minLng, lng);
      maxLng = math.max(maxLng, lng);
    }

    // If all items are at the exact same point, just zoom in +3 levels.
    if ((maxLat - minLat).abs() < 0.0001 && (maxLng - minLng).abs() < 0.0001) {
      final targetZoom = math.min(_currentZoom + 3.0, 17.0);
      await controller.animateCamera(
        googleMap.CameraUpdate.newCameraPosition(
          googleMap.CameraPosition(target: cluster.location, zoom: targetZoom),
        ),
      );
      return;
    }

    // Zoom to fit the cluster's bounds with padding.
    final latPad = (maxLat - minLat) * 0.15;
    final lngPad = (maxLng - minLng) * 0.15;

    await controller.animateCamera(
      googleMap.CameraUpdate.newLatLngBounds(
        googleMap.LatLngBounds(
          southwest: googleMap.LatLng(minLat - latPad, minLng - lngPad),
          northeast: googleMap.LatLng(maxLat + latPad, maxLng + lngPad),
        ),
        50,
      ),
    );
    // onCameraIdle will fire → updateMap → recluster at new zoom
  }

  // ─── MARKER TAP ──────────────────────────────────────────────────────────────

  void _onMarkerTap(ClusterGoogleModel? tappedProperty, String markerId) {
    if (property == null) {
      property = tappedProperty;
      _selectedIds.add(markerId);
      _activePropertyId = markerId;
    } else {
      property = null;
      _selectedIds.remove(markerId);
      _activePropertyId = null;
    }
    notifyListeners();
  }

  void onDisableProperty() {
    property = null;
    _selectedIds.clear();
    _activePropertyId = null;
    notifyListeners();
  }

  // ─── MAP CONTROLLER ──────────────────────────────────────────────────────────

  void setMapController(googleMap.GoogleMapController controller) {
    _controller ??= Completer<googleMap.GoogleMapController>();
    if (!_controller!.isCompleted) {
      _controller!.complete(controller);
    }

    _clusterManager?.setMapId(controller.mapId);
    _clusterManager?.updateMap();

    if (boundary.isNotEmpty) {
      final bounds = calculateCorrectBounds(boundary);
      controller.animateCamera(
        googleMap.CameraUpdate.newLatLngBounds(bounds, 80.0),
      );
    }

    notifyListeners();
  }

  void onCameraMove(googleMap.CameraPosition position) {
    _currentZoom = position.zoom;
    _clusterManager?.onCameraMove(position);
  }

  void onCameraIdle() {
    _clusterManager?.updateMap();
  }

  // ─── PROPERTY DETAIL ─────────────────────────────────────────────────────────

  Future<void> propertyDetail(dynamic mls) async {
    notifyListeners();
    final ApiResponse<PropertyModel?> response = await _myRepo
        .propertyDetailAPI(mls);

    if (response.success == false) return;

    final propertyModel = response.data;

    // ignore: use_build_context_synchronously
    Navigator.pushNamed(
      navigatorGlobalKey.currentState!.context,
      dashboardItemDetailRoute,
      arguments: {
        "propertyType": propertyModel?.propertyType ?? "",
        "buildingPrice": propertyModel?.price ?? "",
        "numberOfBathRoom": propertyModel?.baths ?? "",
        "numberOfBedRoom": propertyModel?.beds ?? "",
        "numberOfArea":
        propertyModel?.squareFootageMin == null
            ? "sqft"
            : "${propertyModel?.squareFootageMin} sqft",
        "index": 0,
        "address": propertyModel?.address,
        "postTime":
        calculateDaysBetween(
          propertyModel?.listedDate ?? DateTime.now(),
        ).toString(),

        "isLike": propertyModel?.like,
        "propertyId": propertyModel?.id.toString(),
        "description": propertyModel?.description,
        "propertyList": propertyModel,
        "mls": propertyModel?.mlmNumber,
        "status": propertyModel?.standardStatus,
        "threeViewMedia":
        propertyModel?.threeViewMedia??[],
        "videoMedia":
        propertyModel?.videoMedia??[],
        "buildingMedia":
        propertyModel?.imageMedia,
      },
    );

    property = null;
    notifyListeners();
  }

  // ─── BOUNDARY ────────────────────────────────────────────────────────────────

  Future<void> _fitBoundaryOnController(List<Boundary> boundary) async {
    if (_controller?.isCompleted != true) return;
    final controller = await _controller!.future;
    final bounds = calculateCorrectBounds(boundary);

    await controller.animateCamera(
      googleMap.CameraUpdate.newLatLngBounds(bounds, 80.0),
    );
    printLog("boundary", _searchPolygons.toString());
    notifyListeners();
  }

  googleMap.LatLngBounds calculateCorrectBounds(List<Boundary> boundary) {
    if (boundary.isEmpty) {
      return googleMap.LatLngBounds(
        southwest: const googleMap.LatLng(53.4, -113.5),
        northeast: const googleMap.LatLng(53.7, -113.3),
      );
    }

    final latLngs = convertBoundaryToLatLng(boundary);
    double minLat = latLngs.first.latitude;
    double maxLat = latLngs.first.latitude;
    double minLng = latLngs.first.longitude;
    double maxLng = latLngs.first.longitude;

    for (final point in latLngs) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }

    return googleMap.LatLngBounds(
      southwest: googleMap.LatLng(minLat, minLng),
      northeast: googleMap.LatLng(maxLat, maxLng),
    );
  }

  List<googleMap.LatLng> convertBoundaryToLatLng(List<Boundary> boundary) {
    return boundary.map((b) => googleMap.LatLng(b.lat, b.lng)).toList();
  }

  // ─── MARKER ICON BUILDERS ────────────────────────────────────────────────────

  /// Enhanced cluster icon — blue circle with glow and full count.
  static Future<googleMap.BitmapDescriptor> _clusterIcon(int count) async {
    final int size = count > 50 ? 55 : (count > 20 ? 48 : 42);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final double c = size / 2;

    canvas.drawCircle(
      Offset(c, c),
      c / 1.1,
      Paint()
        ..color = const Color(0x4080D4FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 4.0),
    );

    canvas.drawCircle(Offset(c, c), c * 0.78, Paint()
      ..color = Colors.blue);

    final String label = '$count';
    final double fontSize = size / 3.5;
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          shadows: const [
            Shadow(
              color: Color(0x44000000),
              offset: Offset(1, 1),
              blurRadius: 2,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )
      ..layout();
    tp.paint(canvas, Offset(c - tp.width / 2, c - tp.height / 2));

    final img = await recorder.endRecording().toImage(size, size);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return googleMap.BitmapDescriptor.bytes(data!.buffer.asUint8List());
  }

/// Colored circle — individual property marker.

  static Future<googleMap.BitmapDescriptor> widgetToMarkerBitmap({
    required String price,
    double width = 200,
    double height = 70,
  }) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);

    final shadowPaint = Paint()
      ..color = Colors.white
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 2, width, height),
        Radius.circular(18),
      ),
      shadowPaint,
    );

    final bgPaint = Paint()..color = Colors.black;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, width, height),
        Radius.circular(18),
      ),
      bgPaint,
    );

    final fontSize = math.min(32, width * 5.16);
    final painter = TextPainter(textDirection: TextDirection.ltr);
    painter.text = TextSpan(
      text: "\$${formatPriceDouble(price)}",
      style: TextStyle(
        fontSize: fontSize.toDouble(),
        color: Colors.white,
        fontWeight: FontWeight.w700,
        shadows: [
          Shadow(
            color: Colors.black26,
            offset: Offset(0.5, 0.5),
            blurRadius: 1.5,
          ),
        ],
      ),
    );
    painter.layout();
    painter.paint(
      canvas,
      Offset((width - painter.width) / 2, (height - painter.height) / 2),
    );

    final img = await recorder.endRecording().toImage(
      width.toInt(),
      height.toInt(),
    );
    final data = await img.toByteData(format: ImageByteFormat.png);
    return googleMap.BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }

}