import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flutter_cluster_manager_2/flutter_cluster_manager_2.dart' as cm;

import '../../AppUtils/app_export_file.dart';
import '../../Model/cluster_response_model.dart';

// class AppleBuildingMarkerProvider extends ChangeNotifier {
//   Set<Annotation> _annotations = {};
//   AppleMapController? _mapController;
//   List<ClusterModel> _clusterList = [];
//   bool _isBusy = false;
//   List<Boundary> boundary = [];
//   final List<PropertyModel> _propertyList = [];
//   double _currentZoom = 12.0;
//   final _myRepo = PropertyProviderAPI();
//   final Set<Polygon> _searchPolygons = {};
//
//   // Selected marker state
//   final Set<String> _selectedIds = {};
//   String? _activePropertyId;
//
//   // Cluster manager
//   cm.AppleClusterManager<ClusterModel>? _clusterManager;
//
//   // Spiderfy state
//   bool _isSpiderfied = false;
//   List<ClusterModel> _spiderfiedItems = [];
//
//   // Getters
//   Set<Annotation> get annotations => _annotations;
//   List<ClusterModel> get clusterList => _clusterList;
//   bool get isBusy => _isBusy;
//   Set<Polygon> get polygons => _searchPolygons;
//   List<PropertyModel> get propertyList => _propertyList;
//   double get currentZoom => _currentZoom;
//   Set<String> get selectedIds => _selectedIds;
//   String? get activePropertyId => _activePropertyId;
//
//   AppleBuildingMarkerProvider(this._isBusy);
//
//   ClusterModel? property;
//
//   // ─── INIT ──────────────────────────────────────────────────────────────────
//
//   Future<void> initIndividualMarkers(
//       List<ClusterModel> properties,
//       List<Boundary> boundary,
//       ) async {
//     _clusterList = List.from(properties);
//     this.boundary = List.from(boundary);
//     _isBusy = true;
//     notifyListeners();
//
//     try {
//       _initClusterManager(properties);
//       if (boundary.isNotEmpty) {
//         await _updateBoundaryPolygon(boundary);
//       }
//     } finally {
//       _isBusy = false;
//       notifyListeners();
//     }
//   }
//
//   void _initClusterManager(List<ClusterModel> properties) {
//     _clusterManager = cm.AppleClusterManager<ClusterModel>(
//       properties,
//       _onClustersReady,
//       annotationBuilder: _dummyAnnotationBuilder,
//       levels: [1, 4.25, 6.75, 8.25, 11.5, 14.5, 16.0, 16.5, 20.0],
//     );
//     if (_mapController != null) {
//       _clusterManager!.setMapController(_mapController!);
//       _clusterManager!.updateMap();
//     }
//   }
//
//   // ─── CLUSTER MANAGER CALLBACKS ─────────────────────────────────────────────
//
//   /// Called by AppleClusterManager when clusters change.
//   void _onClustersReady(Set<Annotation> _) {
//     if (_isSpiderfied) return;
//     _rebuildAnnotations();
//   }
//
//   /// Dummy builder required by AppleClusterManager constructor.
//   Future<Annotation> _dummyAnnotationBuilder(
//       cm.AppleCluster<ClusterModel> cluster,
//       ) async {
//     return Annotation(
//       annotationId: AnnotationId(cluster.getId()),
//       position: LatLng(
//         cluster.location.latitude,
//         cluster.location.longitude,
//       ),
//     );
//   }
//
//   /// Rebuilds annotations from cluster manager data.
//   Future<void> _rebuildAnnotations() async {
//     if (_clusterManager == null) return;
//
//     final clusters = await _clusterManager!.getAnnotations();
//     final Set<Annotation> next = {};
//
//     for (final cluster in clusters) {
//       final center = LatLng(
//         cluster.location.latitude,
//         cluster.location.longitude,
//       );
//
//       if (cluster.isMultiple) {
//         // Cluster marker: blue circle with count
//         next.add(
//           Annotation(
//             annotationId: AnnotationId(
//               'cluster_${center.latitude}_${center.longitude}',
//             ),
//             position: center,
//             icon: await _clusterIcon(cluster.count),
//             onTap: () => _onClusterTap(cluster),
//           ),
//         );
//       } else {
//         // Individual property marker
//         final item = cluster.items.first;
//         final markerId = item.mlsNumber;
//         final isSelected = _selectedIds.contains(markerId);
//
//         next.add(
//           Annotation(
//             annotationId: AnnotationId(markerId),
//             position: center,
//             icon: await _propertyIcon(isSelected: isSelected),
//             onTap: () => _onMarkerTap(item, markerId),
//           ),
//         );
//       }
//     }
//
//     _annotations = next;
//     notifyListeners();
//   }
//
//   // ─── SPIDERFY ──────────────────────────────────────────────────────────────
//
//   /// Spreads cluster items radially so the user can tap individual ones.
//   Future<void> _onClusterTap(cm.AppleCluster<ClusterModel> cluster) async {
//     property = null;
//     _isSpiderfied = true;
//     _spiderfiedItems = cluster.items.toList();
//
//     final center = LatLng(
//       cluster.location.latitude,
//       cluster.location.longitude,
//     );
//     final count = _spiderfiedItems.length;
//
//     // Radius shrinks as zoom increases (mirrors Google Maps logic)
//     final double radius =
//     math.max(0.00015, 0.0006 / math.max(_currentZoom, 8));
//     final double angleStep = 2 * math.pi / count;
//
//     final Set<Annotation> spreadAnnotations = {};
//     for (int i = 0; i < count; i++) {
//       final item = _spiderfiedItems[i];
//       final double angle = i * angleStep;
//       final double lat = center.latitude + radius * math.cos(angle);
//       final double lng = center.longitude + radius * math.sin(angle);
//       final String markerId = item.mlsNumber;
//       final bool isSelected = _selectedIds.contains(markerId);
//
//       spreadAnnotations.add(
//         Annotation(
//           annotationId: AnnotationId('spider_$markerId'),
//           position: LatLng(lat, lng),
//           icon: await _propertyIcon(isSelected: isSelected),
//           onTap: () => _onMarkerTap(item, markerId),
//         ),
//       );
//     }
//
//     _annotations = spreadAnnotations;
//     notifyListeners();
//   }
//
//   /// Exits spiderfy mode and lets ClusterManager redraw normal clusters.
//   void restoreClusterMode() {
//     if (!_isSpiderfied) return;
//     _isSpiderfied = false;
//     _spiderfiedItems = [];
//     _clusterManager?.updateMap();
//     _rebuildAnnotations();
//   }
//
//   // ─── MARKER TAP ────────────────────────────────────────────────────────────
//
//   void _onMarkerTap(ClusterModel tappedProperty, String markerId) {
//     if (property == null) {
//       property = tappedProperty;
//       _selectedIds.add(markerId);
//       _activePropertyId = markerId;
//     } else {
//       property = null;
//       _selectedIds.remove(markerId);
//       _activePropertyId = null;
//     }
//     notifyListeners();
//   }
//
//   void onDisableProperty() {
//     property = null;
//     _selectedIds.clear();
//     _activePropertyId = null;
//     notifyListeners();
//   }
//
//   // ─── MAP CONTROLLER ────────────────────────────────────────────────────────
//
//   void setMapController(AppleMapController controller) {
//     _mapController = controller;
//     _clusterManager?.setMapController(controller);
//     _clusterManager?.updateMap();
//
//     if (boundary.isNotEmpty) {
//       final bounds = calculateCorrectBounds(boundary);
//       controller.animateCamera(
//         CameraUpdate.newLatLngBounds(bounds, 80.0),
//       );
//     }
//
//     notifyListeners();
//   }
//
//   void onCameraMove(CameraPosition position) {
//     _currentZoom = position.zoom;
//     // Exit spiderfy as soon as camera starts moving
//     if (_isSpiderfied) {
//       _isSpiderfied = false;
//       _spiderfiedItems = [];
//     }
//     _clusterManager?.onCameraMove(position);
//   }
//
//   void onCameraIdle() {
//     _clusterManager?.updateMap();
//   }
//
//   // ─── PROPERTY DETAIL ───────────────────────────────────────────────────────
//
//   Future<void> propertyDetail(dynamic mls) async {
//     notifyListeners();
//     final ApiResponse<PropertyModel?> response =
//     await _myRepo.propertyDetailAPI(mls);
//
//     if (response.success == false) return;
//
//     final propertyModel = response.data;
//
//     // navigatorGlobalKey is app-wide; safe to use after await
//     // ignore: use_build_context_synchronously
//     Navigator.pushNamed(
//       navigatorGlobalKey.currentState!.context,
//       dashboardItemDetailRoute,
//       arguments: {
//         "propertyType": propertyModel?.propertyType ?? "",
//         "buildingPrice": propertyModel?.price ?? "",
//         "numberOfBathRoom": propertyModel?.baths ?? "",
//         "numberOfBedRoom": propertyModel?.beds ?? "",
//         "numberOfArea": propertyModel?.squareFootageMin == null
//             ? "sqft"
//             : "${propertyModel?.squareFootageMin} sqft",
//         "index": 0,
//         "address": propertyModel?.address,
//         "postTime": calculateDaysBetween(
//           propertyModel?.listedDate ?? DateTime.now(),
//         ).toString(),
//         "buildingMedia": propertyModel?.media,
//         "isLike": propertyModel?.like,
//         "propertyId": propertyModel?.id.toString(),
//         "description": propertyModel?.description,
//         "propertyList": propertyModel,
//         "mls": propertyModel?.mlmNumber,
//         "status": propertyModel?.standardStatus,
//       },
//     );
//
//     property = null;
//     notifyListeners();
//   }
//
//   // ─── BOUNDARY ──────────────────────────────────────────────────────────────
//
//   Future<void> _updateBoundaryPolygon(List<Boundary> boundary) async {
//     _searchPolygons.clear();
//
//     if (boundary.length < 3) {
//       notifyListeners();
//       return;
//     }
//
//     final String polygonId =
//         'boundary-${DateTime.now().millisecondsSinceEpoch}';
//
//     _searchPolygons.add(
//       Polygon(
//         polygonId: PolygonId(polygonId),
//         points: convertBoundaryToLatLng(boundary),
//         fillColor: Colors.purple.withValues(alpha: 0.2),
//         strokeColor: Colors.purple,
//         strokeWidth: 3,
//         zIndex: 2,
//         consumeTapEvents: false,
//       ),
//     );
//
//     if (_mapController != null) {
//       final bounds = calculateCorrectBounds(boundary);
//       await _mapController!.animateCamera(
//         CameraUpdate.newLatLngBounds(bounds, 80.0),
//       );
//     }
//
//     notifyListeners();
//   }
//
//   LatLngBounds calculateCorrectBounds(List<Boundary> boundary) {
//     if (boundary.isEmpty) {
//       return LatLngBounds(
//         southwest: LatLng(53.4, -113.5),
//         northeast: LatLng(53.7, -113.3),
//       );
//     }
//
//     final latLngs = convertBoundaryToLatLng(boundary);
//     double minLat = latLngs.first.latitude;
//     double maxLat = latLngs.first.latitude;
//     double minLng = latLngs.first.longitude;
//     double maxLng = latLngs.first.longitude;
//
//     for (final point in latLngs) {
//       minLat = math.min(minLat, point.latitude);
//       maxLat = math.max(maxLat, point.latitude);
//       minLng = math.min(minLng, point.longitude);
//       maxLng = math.max(maxLng, point.longitude);
//     }
//
//     return LatLngBounds(
//       southwest: LatLng(minLat, minLng),
//       northeast: LatLng(maxLat, maxLng),
//     );
//   }
//
//   List<LatLng> convertBoundaryToLatLng(List<Boundary> boundary) {
//     return boundary.map((b) => LatLng(b.lat, b.lng)).toList();
//   }
//
//   // ─── MARKER ICON BUILDERS ──────────────────────────────────────────────────
//
//   /// Blue circle with count — used for cluster markers.
//   static Future<BitmapDescriptor> _clusterIcon(int count) async {
//     const int size = 100;
//     final recorder = ui.PictureRecorder();
//     final canvas = Canvas(recorder);
//     const double c = size / 2;
//
//     // Outer translucent ring
//     canvas.drawCircle(
//       const Offset(c, c),
//       c,
//       Paint()..color = const Color(0x551E73FF),
//     );
//     // Solid inner circle
//     canvas.drawCircle(
//       const Offset(c, c),
//       c * 0.7,
//       Paint()..color = const Color(0xFF1E73FF),
//     );
//
//     // Count label
//     final tp = TextPainter(
//       text: TextSpan(
//         text: '$count',
//         style: const TextStyle(
//           color: Colors.white,
//           fontSize: 25,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//       textDirection: TextDirection.ltr,
//     )..layout();
//     tp.paint(canvas, Offset(c - tp.width / 2, c - tp.height / 2));
//
//     final img = await recorder.endRecording().toImage(size, size);
//     final data = await img.toByteData(format: ui.ImageByteFormat.png);
//     return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
//   }
//
//   /// Colored circle — individual property marker.
//   /// Gold when selected, red otherwise.
//   static Future<BitmapDescriptor> _propertyIcon({
//     bool isSelected = false,
//   }) async {
//     const int size = 100;
//     final recorder = ui.PictureRecorder();
//     final canvas = Canvas(recorder);
//     const double c = size / 2;
//
//     if (isSelected) {
//       canvas.drawCircle(
//         const Offset(c, c),
//         c,
//         Paint()
//           ..color = Colors.green.withValues(alpha: 0.3)
//           ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 3),
//       );
//     }
//
//     canvas.drawCircle(
//       const Offset(c, c),
//       c,
//       Paint()..color = isSelected ? const Color(0xFFFFD700) : Colors.red,
//     );
//
//     final img = await recorder.endRecording().toImage(size, size);
//     final data = await img.toByteData(format: ui.ImageByteFormat.png);
//     return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
//   }
// }

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_cluster_manager_2/flutter_cluster_manager_2.dart' as cm;

import '../../AppUtils/app_export_file.dart';
import '../../Model/cluster_response_model.dart';

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_cluster_manager_2/flutter_cluster_manager_2.dart' as cm;

import '../../AppUtils/app_export_file.dart';
import '../../Model/cluster_response_model.dart';

// class AppleBuildingMarkerProvider extends ChangeNotifier {
//   Set<Annotation> _annotations = {};
//   AppleMapController? _mapController;
//   List<ClusterModel> _clusterList = [];
//   bool _isBusy = false;
//   List<Boundary> boundary = [];
//   final List<PropertyModel> _propertyList = [];
//   double _currentZoom = 12.0;
//   final _myRepo = PropertyProviderAPI();
//   final Set<Polygon> _searchPolygons = {};
//
//   // Selected marker state
//   final Set<String> _selectedIds = {};
//   String? _activePropertyId;
//
//   // Cluster manager
//   cm.AppleClusterManager<ClusterModel>? _clusterManager;
//
//   // Spiderfy state
//   bool _isSpiderfied = false;
//   bool _isAnimatingSpiderfy = false;
//   List<ClusterModel> _spiderfiedItems = [];
//
//   // Getters
//   Set<Annotation> get annotations => _annotations;
//
//   List<ClusterModel> get clusterList => _clusterList;
//
//   bool get isBusy => _isBusy;
//
//   Set<Polygon> get polygons => _searchPolygons;
//
//   List<PropertyModel> get propertyList => _propertyList;
//
//   double get currentZoom => _currentZoom;
//
//   Set<String> get selectedIds => _selectedIds;
//
//   String? get activePropertyId => _activePropertyId;
//
//   AppleBuildingMarkerProvider(this._isBusy);
//
//   ClusterModel? property;
//
//   // ─── INIT ──────────────────────────────────────────────────────────────────
//
//   Future<void> initIndividualMarkers(
//     List<ClusterModel> properties,
//     List<Boundary> boundary,
//   ) async {
//     _clusterList = List.from(properties);
//     this.boundary = List.from(boundary);
//     _isBusy = true;
//     notifyListeners();
//
//     try {
//       _initClusterManager(properties);
//       if (boundary.isNotEmpty) {
//         await _updateBoundaryPolygon(boundary);
//       }
//     } finally {
//       _isBusy = false;
//       notifyListeners();
//     }
//   }
//
//   void _initClusterManager(List<ClusterModel> properties) {
//     // Apple's maxDist formula: merge when distance_m < epsilon / 2^zoom
//     // The distance is in meters (Haversine), but epsilon / 2^zoom uses
//     // equatorial scaling. We must correct for the operating latitude.
//     //
//     // Target: 60px merge radius (matching web).
//     // Formula: epsilon = R_px × metersPerPixelAtEquator × cos(latitude)
//     //        = 60 × 156412 × cos(51°)   [Calgary ≈ 51°N]
//     //        = 60 × 156412 × 0.629 ≈ 5,904,000
//     //
//     // This gives ~1.44 km at zoom 12, ~0.36 km at zoom 14 — matching web.
//     final double operatingLat = _getAverageLatitude(properties);
//     final double cosLat = math.cos(operatingLat * math.pi / 180);
//     final double epsilon = 60 * 156412 * cosLat;
//
//     _clusterManager = cm.AppleClusterManager<ClusterModel>(
//       properties,
//       _onClustersReady,
//       annotationBuilder: _buildAnnotation,
//       clusterAlgorithm: cm.ClusterAlgorithmApple.maxDist,
//       maxDistParams: cm.MaxDistParamsApple(epsilon),
//       stopClusteringZoom: 17.0,
//       extraPercent: 0.2,
//     );
//     if (_mapController != null) {
//       _clusterManager!.setMapController(_mapController!);
//       _clusterManager!.updateMap();
//     }
//   }
//
//   // ─── CLUSTER MANAGER CALLBACKS ─────────────────────────────────────────────
//
//   /// Called by AppleClusterManager when clusters change.
//   /// The library already built annotations via _buildAnnotation,
//   /// so we use the set directly — no second getAnnotations() call.
//   void _onClustersReady(Set<Annotation> annotations) {
//     if (_isSpiderfied) return;
//     _annotations = annotations;
//     notifyListeners();
//   }
//
//   /// Builds the real annotation with custom icon for each cluster/item.
//   /// Called by AppleClusterManager for every cluster on each map update.
//   Future<Annotation> _buildAnnotation(
//     cm.AppleCluster<ClusterModel> cluster,
//   ) async {
//     final center = LatLng(
//       cluster.location.latitude,
//       cluster.location.longitude,
//     );
//
//     if (cluster.isMultiple) {
//       return Annotation(
//         annotationId: AnnotationId(
//           'cluster_${center.latitude}_${center.longitude}',
//         ),
//         position: center,
//         icon: await _clusterIcon(cluster.count),
//         onTap: () => _onClusterTap(cluster),
//       );
//     } else {
//       final item = cluster.items.first;
//       final markerId = item.mlsNumber;
//       final isSelected = _selectedIds.contains(markerId);
//
//       return Annotation(
//         annotationId: AnnotationId(markerId),
//         position: center,
//         icon: await getClusterBitmap(
//           100,
//              text: cluster.items.first.price.toString(),
//         ),
//         onTap: () => _onMarkerTap(item, markerId),
//       );
//     }
//   }
//
//   // ─── SPIDERFY ──────────────────────────────────────────────────────────────
//
//   /// Spreads cluster items radially around the cluster center.
//   ///
//   /// 1. Centers the camera on the cluster so expanded items appear
//   ///    where the user tapped — not off-screen.
//   /// 2. Radius scales with zoom so markers are always visible.
//   /// 3. Guards against onCameraMove/onCameraIdle killing spiderfy
//   ///    during the animation.
//   Future<void> _onClusterTap(cm.AppleCluster<ClusterModel> cluster) async {
//     property = null;
//     _isSpiderfied = true;
//     _isAnimatingSpiderfy = true;
//     _spiderfiedItems = cluster.items.toList();
//
//     final center = LatLng(
//       cluster.location.latitude,
//       cluster.location.longitude,
//     );
//     final count = _spiderfiedItems.length;
//
//     // Step 1: Center camera on the cluster FIRST so the expanded
//     // markers will appear where the user tapped.
//     if (_mapController != null) {
//       // Zoom in one level to give spread markers more room.
//       final double targetZoom = math.min(_currentZoom + 1.0, 18.0);
//       await _mapController!.animateCamera(
//         CameraUpdate.newCameraPosition(
//           CameraPosition(target: center, zoom: targetZoom),
//         ),
//       );
//       // Wait for animation + layout to settle.
//       await Future.delayed(const Duration(milliseconds: 400));
//       _currentZoom = targetZoom;
//     }
//
//     // Step 2: Calculate spread radius based on the NEW zoom level.
//     final double viewportDeg = 360.0 / math.pow(2, _currentZoom);
//     // 8–12% of viewport — tight enough to stay on-screen, wide enough
//     // that markers don't overlap.
//     final double fraction = math.min(0.12, 0.06 + (count * 0.003));
//     final double radius = viewportDeg * fraction;
//     final double angleStep = 2 * math.pi / count;
//
//     // Step 3: Build spread annotations.
//     final Set<Annotation> spreadAnnotations = {};
//
//     for (int i = 0; i < count; i++) {
//       final item = _spiderfiedItems[i];
//       final double angle = i * angleStep - math.pi / 2; // start from top
//       final double lat = center.latitude + radius * math.cos(angle);
//       final double lng = center.longitude + radius * math.sin(angle);
//       final String markerId = item.mlsNumber;
//       final bool isSelected = _selectedIds.contains(markerId);
//
//       spreadAnnotations.add(
//         Annotation(
//           annotationId: AnnotationId('spider_$markerId'),
//           position: LatLng(lat, lng),
//           icon:   await getClusterBitmap(
//           100,
//           text: cluster.items.first.price.toString(),
//         ),
//           onTap: () => _onMarkerTap(item, markerId),
//         ),
//       );
//     }
//
//     _annotations = spreadAnnotations;
//     notifyListeners();
//
//     // Step 4: Release the animation guard after the map settles.
//     await Future.delayed(const Duration(milliseconds: 300));
//     _isAnimatingSpiderfy = false;
//   }
//
//   /// Exits spiderfy mode and lets ClusterManager redraw normal clusters.
//   /// updateMap() triggers _buildAnnotation → _onClustersReady automatically.
//   void restoreClusterMode() {
//     if (!_isSpiderfied) return;
//     _isSpiderfied = false;
//     _isAnimatingSpiderfy = false;
//     _spiderfiedItems = [];
//     _clusterManager?.updateMap();
//   }
//
//   // ─── MARKER TAP ────────────────────────────────────────────────────────────
//
//   void _onMarkerTap(ClusterModel tappedProperty, String markerId) {
//     if (property == null) {
//       property = tappedProperty;
//       _selectedIds.add(markerId);
//       _activePropertyId = markerId;
//     } else {
//       property = null;
//       _selectedIds.remove(markerId);
//       _activePropertyId = null;
//     }
//     notifyListeners();
//   }
//
//   void onDisableProperty() {
//     property = null;
//     _selectedIds.clear();
//     _activePropertyId = null;
//     notifyListeners();
//   }
//
//   // ─── MAP CONTROLLER ────────────────────────────────────────────────────────
//
//   void setMapController(AppleMapController controller) {
//     _mapController = controller;
//     _clusterManager?.setMapController(controller);
//     _clusterManager?.updateMap();
//
//     if (boundary.isNotEmpty) {
//       final bounds = calculateCorrectBounds(boundary);
//       controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80.0));
//     }
//
//     notifyListeners();
//   }
//
//   void onCameraMove(CameraPosition position) {
//     _currentZoom = position.zoom;
//     // Don't kill spiderfy during the fit-bounds animation we triggered.
//     // Only exit when the USER moves the camera manually afterwards.
//     if (_isSpiderfied && !_isAnimatingSpiderfy) {
//       _isSpiderfied = false;
//       _spiderfiedItems = [];
//     }
//     _clusterManager?.onCameraMove(position);
//   }
//
//   void onCameraIdle() {
//     // Don't recluster while spiderfied — it would replace
//     // the spread markers with clustered ones.
//     if (_isSpiderfied) return;
//     _clusterManager?.updateMap();
//   }
//
//   // ─── PROPERTY DETAIL ───────────────────────────────────────────────────────
//
//   Future<void> propertyDetail(dynamic mls) async {
//     notifyListeners();
//     final ApiResponse<PropertyModel?> response = await _myRepo
//         .propertyDetailAPI(mls);
//
//     if (response.success == false) return;
//
//     final propertyModel = response.data;
//
//     // navigatorGlobalKey is app-wide; safe to use after await
//     // ignore: use_build_context_synchronously
//     Navigator.pushNamed(
//       navigatorGlobalKey.currentState!.context,
//       dashboardItemDetailRoute,
//       arguments: {
//         "propertyType": propertyModel?.propertyType ?? "",
//         "buildingPrice": propertyModel?.price ?? "",
//         "numberOfBathRoom": propertyModel?.baths ?? "",
//         "numberOfBedRoom": propertyModel?.beds ?? "",
//         "numberOfArea":
//             propertyModel?.squareFootageMin == null
//                 ? "sqft"
//                 : "${propertyModel?.squareFootageMin} sqft",
//         "index": 0,
//         "address": propertyModel?.address,
//         "postTime":
//             calculateDaysBetween(
//               propertyModel?.listedDate ?? DateTime.now(),
//             ).toString(),
//         "buildingMedia": propertyModel?.media,
//         "isLike": propertyModel?.like,
//         "propertyId": propertyModel?.id.toString(),
//         "description": propertyModel?.description,
//         "propertyList": propertyModel,
//         "mls": propertyModel?.mlmNumber,
//         "status": propertyModel?.standardStatus,
//       },
//     );
//
//     property = null;
//     notifyListeners();
//   }
//
//   // ─── BOUNDARY ──────────────────────────────────────────────────────────────
//
//   Future<void> _updateBoundaryPolygon(List<Boundary> boundary) async {
//     _searchPolygons.clear();
//
//     if (boundary.length < 3) {
//       notifyListeners();
//       return;
//     }
//
//     final String polygonId =
//         'boundary-${DateTime.now().millisecondsSinceEpoch}';
//
//     _searchPolygons.add(
//       Polygon(
//         polygonId: PolygonId(polygonId),
//         points: convertBoundaryToLatLng(boundary),
//         fillColor: Colors.purple.withValues(alpha: 0.2),
//         strokeColor: Colors.purple,
//         strokeWidth: 3,
//         zIndex: 2,
//         consumeTapEvents: false,
//       ),
//     );
//
//     if (_mapController != null) {
//       final bounds = calculateCorrectBounds(boundary);
//       await _mapController!.animateCamera(
//         CameraUpdate.newLatLngBounds(bounds, 80.0),
//       );
//     }
//
//     notifyListeners();
//   }
//
//   LatLngBounds calculateCorrectBounds(List<Boundary> boundary) {
//     if (boundary.isEmpty) {
//       return LatLngBounds(
//         southwest: LatLng(53.4, -113.5),
//         northeast: LatLng(53.7, -113.3),
//       );
//     }
//
//     final latLngs = convertBoundaryToLatLng(boundary);
//     double minLat = latLngs.first.latitude;
//     double maxLat = latLngs.first.latitude;
//     double minLng = latLngs.first.longitude;
//     double maxLng = latLngs.first.longitude;
//
//     for (final point in latLngs) {
//       minLat = math.min(minLat, point.latitude);
//       maxLat = math.max(maxLat, point.latitude);
//       minLng = math.min(minLng, point.longitude);
//       maxLng = math.max(maxLng, point.longitude);
//     }
//
//     return LatLngBounds(
//       southwest: LatLng(minLat, minLng),
//       northeast: LatLng(maxLat, maxLng),
//     );
//   }
//
//   List<LatLng> convertBoundaryToLatLng(List<Boundary> boundary) {
//     return boundary.map((b) => LatLng(b.lat, b.lng)).toList();
//   }
//
//   /// Returns the average latitude of the properties, or 51.0 (Calgary)
//   /// as fallback. Used to correct the clustering epsilon for latitude.
//   double _getAverageLatitude(List<ClusterModel> properties) {
//     if (properties.isEmpty) return 51.0;
//     final sum = properties.fold<double>(
//       0.0,
//       (acc, p) => acc + p.location.latitude,
//     );
//     return sum / properties.length;
//   }
//
//   // ─── MARKER ICON BUILDERS ──────────────────────────────────────────────────
//
//   /// Blue circle with count — used for cluster markers.
//   ///
//   /// Apple Maps divides the image by UIScreen.main.scale (3x on retina).
//   /// To get a ~50pt cluster icon on screen, we draw at 150px with
//   /// proportionally sized text.
//   static Future<BitmapDescriptor> _clusterIcon(int count) async {
//     const int size = 150; // 150px / 3x = 50pt on screen
//     final recorder = ui.PictureRecorder();
//     final canvas = Canvas(recorder);
//     const double c = size / 2;
//
//     // Outer translucent ring
//     canvas.drawCircle(
//       const Offset(c, c),
//       c,
//       Paint()..color = const Color(0x551E73FF),
//     );
//     // Solid inner circle
//     canvas.drawCircle(
//       const Offset(c, c),
//       c * 0.7,
//       Paint()..color = const Color(0xFF1E73FF),
//     );
//
//     // Count label — fontSize 48 at 150px canvas = 16pt on 3x screen
//     final String label = count > 99 ? '99+' : '$count';
//     final tp = TextPainter(
//       text: TextSpan(
//         text: label,
//         style: const TextStyle(
//           color: Colors.white,
//           fontSize: 48,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//       textDirection: TextDirection.ltr,
//     )..layout();
//     tp.paint(canvas, Offset(c - tp.width / 2, c - tp.height / 2));
//
//     final img = await recorder.endRecording().toImage(size, size);
//     final data = await img.toByteData(format: ui.ImageByteFormat.png);
//     return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
//   }
//
//   /// Colored circle — individual property marker.
//   /// Gold when selected, red otherwise.
//   ///
//   /// 120px / 3x = 40pt on screen — clearly visible as a map pin.
//   static Future<BitmapDescriptor> _propertyIcon({
//     bool isSelected = false,
//   }) async {
//     const int size = 120; // 120px / 3x = 40pt on screen
//     final recorder = ui.PictureRecorder();
//     final canvas = Canvas(recorder);
//     const double c = size / 2;
//
//     if (isSelected) {
//       canvas.drawCircle(
//         const Offset(c, c),
//         c,
//         Paint()
//           ..color = Colors.green.withValues(alpha: 0.3)
//           ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8),
//       );
//     }
//
//     canvas.drawCircle(
//       const Offset(c, c),
//       c * 0.85,
//       Paint()..color = isSelected ? const Color(0xFFFFD700) : Colors.red,
//     );
//
//     final img = await recorder.endRecording().toImage(size, size);
//     final data = await img.toByteData(format: ui.ImageByteFormat.png);
//     return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
//   }
//   /// 📊 Enhanced cluster bitmap
//   static Future<BitmapDescriptor> getClusterBitmap(
//       int size, {
//         required String text,
//       }) async {
//     final PictureRecorder pictureRecorder = PictureRecorder();
//     final Canvas canvas = Canvas(pictureRecorder);
//
//     // Shadow circle (light sky-blue glow)
//     final Paint shadowPaint =
//     Paint()
//       ..color = const Color(
//         0x4080D4FF,
//       ) // Semi-transparent light sky blue (adjust alpha for glow intensity)
//       ..maskFilter = const MaskFilter.blur(
//         BlurStyle.outer,
//         4.0,
//       ); // Soft outer shadow
//     canvas.drawCircle(
//       Offset(size / 2, size / 2),
//       size / 2.2,
//       shadowPaint,
//     ); // Slightly larger radius for shadow spread
//
//     // Main circle (your blue color)
//     final Paint paint1 = Paint()..color = AppColors.blueColor;
//     canvas.drawCircle(Offset(size / 2, size / 2), size / 2.0, paint1);
//
//     // Centered text overlay
//     if (text.isNotEmpty) {
//       final TextPainter painter = TextPainter(textDirection: TextDirection.ltr);
//       painter.text = TextSpan(
//         text: text,
//         style: TextStyle(
//           fontSize: size / 3.5, // Slightly smaller for better fit
//           color: Colors.white,
//           fontWeight: FontWeight.bold, // Bolder for readability over shadow
//           shadows: const [
//             // Optional inner text shadow for extra pop
//             Shadow(color: Colors.black26, offset: Offset(1, 1), blurRadius: 2),
//           ],
//         ),
//       );
//       painter.layout();
//       painter.paint(
//         canvas,
//         Offset(size / 2 - painter.width / 2, size / 2 - painter.height / 2),
//       );
//     }
//
//     final img = await pictureRecorder.endRecording().toImage(
//       size.toInt(),
//       size.toInt(),
//     );
//     final data = await img.toByteData(format: ImageByteFormat.png);
//
//     return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
//   }
//
//
// }
class AppleBuildingMarkerProvider extends ChangeNotifier {
  Set<Annotation> _annotations = {};
  AppleMapController? _mapController;
  List<ClusterModel> _clusterList = [];
  bool _isBusy = false;
  List<Boundary> boundary = [];
  final List<PropertyModel> _propertyList = [];
  double _currentZoom = 12.0;
  final _myRepo = PropertyProviderAPI();
  final Set<Polygon> _searchPolygons = {};

  final Set<String> _selectedIds = {};
  String? _activePropertyId;

  cm.AppleClusterManager<ClusterModel>? _clusterManager;

  Set<Annotation> get annotations => _annotations;

  List<ClusterModel> get clusterList => _clusterList;

  bool get isBusy => _isBusy;

  Set<Polygon> get polygons => _searchPolygons;

  List<PropertyModel> get propertyList => _propertyList;

  double get currentZoom => _currentZoom;

  Set<String> get selectedIds => _selectedIds;

  String? get activePropertyId => _activePropertyId;
  Completer<AppleMapController>? _controller;

  AppleBuildingMarkerProvider(this._isBusy);

  ClusterModel? property;

  // ─── INIT ──────────────────────────────────────────────────────────────────

  Future<void> initIndividualMarkers(
    List<ClusterModel> properties,
    List<Boundary> boundary,
  ) async {
    _clusterList = List.from(properties);
    this.boundary = List.from(boundary);
    try {
      // 1. Zoom into the boundary first so the map is at the correct zoom level.
      if (boundary.isNotEmpty && _mapController != null) {
        final bounds = calculateCorrectBounds(boundary);
        await _mapController!.animateCamera(
          CameraUpdate.newLatLngBounds(bounds, 40.0),
        );
        await _updateBoundaryPolygon(boundary);
      }

      // 2. Wait for the camera animation to settle.
      await Future.delayed(const Duration(milliseconds: 300));

      // 3. Now init clusters at the correct zoom level.
      _initClusterManager(properties);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void _initClusterManager(List<ClusterModel> properties) {
    _clusterManager = cm.AppleClusterManager<ClusterModel>(
      properties,
      _onClustersReady,
      annotationBuilder: _buildAnnotation,

      levels: const [1, 2, 4, 6, 8, 12.5, 14.5, 16],
      stopClusteringZoom: 17.0,
      extraPercent: 0.2,
    );
    if (_mapController != null) {
      _clusterManager!.setMapController(_mapController!);
      _clusterManager!.updateMap();
    }
  }

  Future<void> _fitBoundaryOnController(List<Boundary> boundary) async {
    if (_controller?.isCompleted != true) return;
    final controller = await _controller!.future;
    final bounds = calculateCorrectBounds(boundary);

    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80.0));
    printLog("boundary", _searchPolygons.toString());
    notifyListeners();
  }

  // ─── CLUSTER MANAGER CALLBACKS ─────────────────────────────────────────────

  void _onClustersReady(Set<Annotation> annotations) {
    _annotations = annotations;
    notifyListeners();
  }

  Future<Annotation> _buildAnnotation(
    cm.AppleCluster<ClusterModel> cluster,
  ) async {
    final center = LatLng(
      cluster.location.latitude,
      cluster.location.longitude,
    );

    if (cluster.isMultiple) {
      return Annotation(
        annotationId: AnnotationId(
          'cluster_${center.latitude}_${center.longitude}',
        ),
        position: center,
        icon: await _clusterIcon(cluster.count),
        onTap: () => _onClusterTap(cluster),
      );
    } else {
      final item = cluster.items.first;
      final markerId = item.mlsNumber;

      return Annotation(
        annotationId: AnnotationId(markerId),
        position: center,
        icon: await widgetToMarkerBitmap(price: item.price.toString()),
        onTap: () => _onMarkerTap(item, markerId),
      );
    }
  }

  // ─── CLUSTER TAP ───────────────────────────────────────────────────────────

  /// Zoom into the cluster's bounds. The higher zoom triggers a geohash
  /// recluster via onCameraIdle → updateMap, splitting the cluster into
  /// smaller sub-clusters or individual markers.
  Future<void> _onClusterTap(cm.AppleCluster<ClusterModel> cluster) async {
    property = null;
    notifyListeners();

    if (_mapController == null) return;

    final items = cluster.items;
    if (items.length <= 1) return;

    double minLat = items.first.location.latitude;
    double maxLat = minLat;
    double minLng = items.first.location.longitude;
    double maxLng = minLng;

    for (final item in items) {
      final lat = item.location.latitude;
      final lng = item.location.longitude;
      minLat = math.min(minLat, lat);
      maxLat = math.max(maxLat, lat);
      minLng = math.min(minLng, lng);
      maxLng = math.max(maxLng, lng);
    }

    // All items at the same point → just zoom in +3 levels.
    if ((maxLat - minLat).abs() < 0.0001 && (maxLng - minLng).abs() < 0.0001) {
      final center = cluster.location;
      final targetZoom = math.min(_currentZoom + 3.0, 17.0);
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(center.latitude, center.longitude),
            zoom: targetZoom,
          ),
        ),
      );
      return;
    }

    final latPad = (maxLat - minLat) * 0.15;
    final lngPad = (maxLng - minLng) * 0.15;

    await _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - latPad, minLng - lngPad),
          northeast: LatLng(maxLat + latPad, maxLng + lngPad),
        ),
        50,
      ),
    );
  }

  // ─── MARKER TAP ────────────────────────────────────────────────────────────

  void _onMarkerTap(ClusterModel tappedProperty, String markerId) {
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

  // ─── MAP CONTROLLER ────────────────────────────────────────────────────────

  void setMapController(AppleMapController controller) {
    _mapController = controller;
    _clusterManager?.setMapController(controller);
    _clusterManager?.updateMap();

    if (boundary.isNotEmpty) {
      final bounds = calculateCorrectBounds(boundary);
      controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80.0));
    }

    notifyListeners();
  }

  void onCameraMove(CameraPosition position) {
    printLog("position", position.zoom.toString());
    _currentZoom = position.zoom;
    _clusterManager?.onCameraMove(position);
  }

  void onCameraIdle() {
    _clusterManager?.updateMap();
  }

  // ─── PROPERTY DETAIL ───────────────────────────────────────────────────────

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

  // ─── BOUNDARY ──────────────────────────────────────────────────────────────

  Future<void> _updateBoundaryPolygon(List<Boundary> boundary) async {
    _searchPolygons.clear();

    if (boundary.length < 3) {
      notifyListeners();
      return;
    }

    final String polygonId =
        'boundary-${DateTime.now().millisecondsSinceEpoch}';

    _searchPolygons.add(
      Polygon(
        polygonId: PolygonId(polygonId),
        points: convertBoundaryToLatLng(boundary),
        fillColor: Colors.purple.withValues(alpha: 0.2),
        strokeColor: Colors.purple,
        strokeWidth: 3,
        zIndex: 2,
        consumeTapEvents: false,
      ),
    );

    if (_mapController != null) {
      final bounds = calculateCorrectBounds(boundary);
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 80.0),
      );
    }

    notifyListeners();
  }

  LatLngBounds calculateCorrectBounds(List<Boundary> boundary) {
    if (boundary.isEmpty) {
      return LatLngBounds(
        southwest: LatLng(53.4, -113.5),
        northeast: LatLng(53.7, -113.3),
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

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  List<LatLng> convertBoundaryToLatLng(List<Boundary> boundary) {
    return boundary.map((b) => LatLng(b.lat, b.lng)).toList();
  }

  // ─── MARKER ICON BUILDERS ──────────────────────────────────────────────────

  static Future<BitmapDescriptor> _clusterIcon(int count) async {
    const int size = 150;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const double c = size / 2;

    canvas.drawCircle(
      const Offset(c, c),
      c / 1.1,
      Paint()
        ..color = const Color(0x4080D4FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 12.0),
    );

    canvas.drawCircle(
      const Offset(c, c),
      c * 0.78,
      Paint()..color = AppColors.blueColor,
    );

    final String label = '$count';
    final double fontSize = label.length > 2 ? 36 : 44;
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
    )..layout();
    tp.paint(canvas, Offset(c - tp.width / 2, c - tp.height / 2));

    final img = await recorder.endRecording().toImage(size, size);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }

  static Future<BitmapDescriptor> widgetToMarkerBitmap({
    required String price,
    double width = 200,
    double height = 70,
  }) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);

    final shadowPaint =
        Paint()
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
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }
}
