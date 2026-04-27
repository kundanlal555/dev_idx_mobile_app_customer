// lib/screens/map/apple_map_cluster_screen.dart
//
// ┌─────────────────────────────────────────────────────────────────────────┐
// │  Apple Maps  +  Cluster  +  Spiderfy on tap  [PRODUCTION-READY v2]     │
// │                                                                         │
// │  Changes from v1:                                                       │
// │   FIX  radius formula now scales with pin count → no overlap ever       │
// │   NEW  connector lines drawn from cluster center to each spread pin     │
// │   NEW  spread-in / collapse animation (280ms ease-out)                  │
// │   NEW  icon cache → avoids redundant Canvas redraws                     │
// │   NEW  connector screen pts cleared on camera move, recomputed on idle  │
// │                                                                         │
// │  pubspec.yaml:                                                          │
// │    apple_maps_flutter: ^1.0.1                                           │
// │    google_maps_cluster_manager_2: ^3.2.2                               │
// └─────────────────────────────────────────────────────────────────────────┘

import 'dart:math';
import 'dart:ui' as ui;

import 'package:apple_maps_flutter/apple_maps_flutter.dart' as c;

import 'package:flutter_cluster_manager_2/flutter_cluster_manager_2.dart' as cm;
import '../../AppUtils/app_export_file.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  CONSTANTS
// ─────────────────────────────────────────────────────────────────────────────

const double kPinDiameterDeg = 0.00008;
const double kSafetyMargin = 1.5;
const double kBaseRadius = 0.00015;

// FIXED radius formula (replaces buggy web formula)
// Web bug: max(0.00015, 0.0006/max(z,8)) always returns 0.00015 regardless of zoom or count.
// Fix: radius scales with count so arc-distance > pin diameter always holds.
double _spreadRadius(int count) {
  final minRadius = (count * kPinDiameterDeg * kSafetyMargin) / (2 * pi);
  return max(kBaseRadius, minRadius);
}

// ─────────────────────────────────────────────────────────────────────────────
//  DATA MODEL
// ─────────────────────────────────────────────────────────────────────────────

class PropertyPin with cm.AppleClusterItem {
  final String id;
  final double price;
  final String address;
  final LatLng latLng;

  PropertyPin({
    required this.id,
    required this.price,
    required this.address,
    required this.latLng,
  });

  @override
  LatLng get location => LatLng(latLng.latitude, latLng.longitude);

  String get priceLabel {
    if (price >= 1000000) {
      final m = price / 1000000;
      return '\$${_trim(m)}M';
    }
    if (price >= 1000) {
      final k = price / 1000;
      return '\$${_trim(k)}K';
    }
    return '\$${price.toStringAsFixed(0)}';
  }

  static String _trim(double v) =>
      v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
}

// ─────────────────────────────────────────────────────────────────────────────
//  SAMPLE DATA
// ─────────────────────────────────────────────────────────────────────────────

final _kPins = <PropertyPin>[
  PropertyPin(
    id: 'a1',
    price: 780000,
    address: '10 Church St',
    latLng: LatLng(43.6533, -79.3750),
  ),
  PropertyPin(
    id: 'a2',
    price: 820000,
    address: '12 Church St',
    latLng: LatLng(43.6534, -79.3751),
  ),
  PropertyPin(
    id: 'a3',
    price: 860000,
    address: '14 Church St',
    latLng: LatLng(43.6535, -79.3752),
  ),
  PropertyPin(
    id: 'a4',
    price: 910000,
    address: '16 Church St',
    latLng: LatLng(43.6536, -79.3753),
  ),
  PropertyPin(
    id: 'a5',
    price: 675000,
    address: '18 Church St',
    latLng: LatLng(43.6537, -79.3754),
  ),
  PropertyPin(
    id: 'a6',
    price: 740000,
    address: '20 Church St',
    latLng: LatLng(43.6538, -79.3755),
  ),
  PropertyPin(
    id: 'a7',
    price: 995000,
    address: '22 Church St',
    latLng: LatLng(43.6539, -79.3756),
  ),
  PropertyPin(
    id: 'b1',
    price: 850000,
    address: '12 King St',
    latLng: LatLng(43.6490, -79.3810),
  ),
  PropertyPin(
    id: 'b2',
    price: 1200000,
    address: '34 Queen St',
    latLng: LatLng(43.6545, -79.3900),
  ),
  PropertyPin(
    id: 'b3',
    price: 650000,
    address: '56 Bay St',
    latLng: LatLng(43.6480, -79.3820),
  ),
  PropertyPin(
    id: 'b4',
    price: 975000,
    address: '78 Yonge St',
    latLng: LatLng(43.6600, -79.3838),
  ),
  PropertyPin(
    id: 'b5',
    price: 430000,
    address: '90 Bloor St',
    latLng: LatLng(43.6700, -79.3950),
  ),
  PropertyPin(
    id: 'b6',
    price: 1550000,
    address: '22 Front St',
    latLng: LatLng(43.6420, -79.3780),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  CONNECTOR LINES PAINTER
// ─────────────────────────────────────────────────────────────────────────────

class _ConnectorPainter extends CustomPainter {
  final Offset? center;
  final List<Offset> targets;
  final double opacity;

  const _ConnectorPainter({
    required this.center,
    required this.targets,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (center == null || targets.isEmpty || opacity <= 0) return;

    final paint =
        Paint()
          ..color = Colors.black.withOpacity(0.35 * opacity)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    for (final t in targets) {
      _drawDashed(canvas, center!, t, paint);
    }

    canvas.drawCircle(
      center!,
      4,
      Paint()..color = const Color(0xFF1E73FF).withOpacity(opacity),
    );
  }

  void _drawDashed(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dashLen = 6.0;
    const gapLen = 4.0;
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final total = sqrt(dx * dx + dy * dy);
    if (total == 0) return;
    final ux = dx / total;
    final uy = dy / total;
    double dist = 0;
    bool drawing = true;
    while (dist < total) {
      final seg = drawing ? dashLen : gapLen;
      final end = (dist + seg).clamp(0.0, total);
      if (drawing) {
        canvas.drawLine(
          Offset(from.dx + ux * dist, from.dy + uy * dist),
          Offset(from.dx + ux * end, from.dy + uy * end),
          paint,
        );
      }
      dist += seg;
      drawing = !drawing;
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.center != center || old.targets != targets || old.opacity != opacity;
}

// ─────────────────────────────────────────────────────────────────────────────
//  SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class AppleMapClusterScreen extends StatefulWidget {
  const AppleMapClusterScreen({super.key});

  @override
  State<AppleMapClusterScreen> createState() => _AppleMapClusterScreenState();
}

class _AppleMapClusterScreenState extends State<AppleMapClusterScreen>
    with TickerProviderStateMixin {
  AppleMapController? _mapController;
  double _currentZoom = 12.0;

  late cm.AppleClusterManager<
      PropertyPin> _clusterManager; // ✅ Proper Apple type

  Set<Annotation> _baseAnnotations = {};
  Set<Annotation> _spreadAnnotations = {};

  List<PropertyPin> _drilledPins = [];
  LatLng? _drilledCenter;
  List<LatLng> _spreadPositions = [];

  bool get _isDrilled => _spreadAnnotations.isNotEmpty;

  Offset? _centerScreenPt;
  List<Offset> _targetScreenPts = [];

  late AnimationController _animCtrl;
  late Animation<double> _anim;

  PropertyPin? _selectedPin;

  final Map<String, BitmapDescriptor> _iconCache = {};

  @override
  @override
  void initState() {
    super.initState();

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _anim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);

    _clusterManager = cm.AppleClusterManager<PropertyPin>(
      _kPins,
      _onClustersReady,
      annotationBuilder: _dummyBuilder,
      levels: const [1, 4.25, 6.75, 8.25, 11.5, 14.5, 16.0, 16.5, 20.0],
      extraPercent: 0.2,
      stopClusteringZoom: 17.0,
    ); // ✅ No type cast needed
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }


  void _onClustersReady(Set<Annotation> _) {
    if (_isDrilled) _restoreClusterMode(rebuild: false);
    _rebuildAnnotations();
  }

  // ── Build base annotations ────────────────────────────────────────────────

  Future<void> _rebuildAnnotations() async {
    final Set<Annotation> next = {};
    final clusters = await _clusterManager.getAnnotations(); // or
    for (final cluster in clusters) {
      final center = LatLng(
        cluster.location.latitude,
        cluster.location.longitude,
      );
      if (cluster.isMultiple) {
        next.add(
          Annotation(
            annotationId: AnnotationId('cluster_${cluster.getId()}'),
            position: center,
            icon: await _clusterIcon(cluster.count),
            onTap: () => _drillIntoCluster(cluster, center),
          ),
        );
      } else {
        final pin = cluster.items.first;
        next.add(
          Annotation(
            annotationId: AnnotationId('pin_${pin.id}'),
            position: center,
            icon: await _pricePinIcon(pin.priceLabel, isSpread: false),
            onTap: () => _onPinTapped(pin),
          ),
        );
      }
    }
    if (!mounted) return;
    setState(() => _baseAnnotations = next);
  }

  // ── Drill (spiderfy) ──────────────────────────────────────────────────────

  Future<void> _drillIntoCluster(cm.AppleCluster<PropertyPin> cluster,
      LatLng center) async {
    final pins = cluster.items.toList();
    if (pins.length <= 1) return;
    if (_isDrilled) _restoreClusterMode(rebuild: false);

    _drilledPins = pins;
    _drilledCenter = center;

    // FIXED: count-aware radius guarantees no overlap for any cluster size
    final double radius = _spreadRadius(pins.length);
    final double step = (2 * pi) / pins.length;

    final Set<Annotation> spread = {};
    final List<LatLng> positions = [];

    for (int i = 0; i < pins.length; i++) {
      final angle = i * step;
      final pos = LatLng(
        center.latitude + radius * cos(angle),
        center.longitude + radius * sin(angle),
      );
      positions.add(pos);
      spread.add(
        Annotation(
          annotationId: AnnotationId('spread_${pins[i].id}'),
          position: pos,
          icon: await _pricePinIcon(pins[i].priceLabel, isSpread: true),
          onTap: () => _onPinTapped(pins[i]),
        ),
      );
    }

    _spreadPositions = positions;
    _baseAnnotations.removeWhere(
          (a) => a.annotationId.value == 'cluster_${cluster.getId()}',
    );

    setState(() => _spreadAnnotations = spread);
    _animCtrl.forward(from: 0);

    await _fitBoundsToPositions(positions);
    await _updateConnectorPoints(center, positions);
  }

  // ── Connector screen-point conversion ─────────────────────────────────────

  Future<void> _updateConnectorPoints(LatLng center,
      List<LatLng> positions,) async {
    final ctrl = _mapController;
    if (ctrl == null || !mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final cPt = await ctrl.getScreenCoordinate(center);
    final tPts = <Offset>[];
    for (final p in positions) {
      final pt = await ctrl.getScreenCoordinate(p);
      tPts.add(Offset(pt!.dx.toDouble(), pt!.dy.toDouble()));
    }
    if (!mounted) return;
    setState(() {
      _centerScreenPt = Offset(cPt!.dx.toDouble(), cPt.dy.toDouble());
      _targetScreenPts = tPts;
    });
  }

  // ── Restore cluster mode ───────────────────────────────────────────────────

  void _restoreClusterMode({bool rebuild = true}) {
    _animCtrl.reverse().then((_) {
      if (!mounted) return;
      _drilledPins = [];
      _drilledCenter = null;
      _spreadPositions = [];
      setState(() {
        _spreadAnnotations = {};
        _centerScreenPt = null;
        _targetScreenPts = [];
      });
      if (rebuild) _rebuildAnnotations();
    });
  }

  // ── Fit bounds ─────────────────────────────────────────────────────────────

  Future<void> _fitBoundsToPositions(List<LatLng> positions) async {
    if (_mapController == null || positions.isEmpty) return;
    double minLat = 90,
        maxLat = -90,
        minLng = 180,
        maxLng = -180;
    for (final p in positions) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    final lp = (maxLat - minLat) * 0.35;
    final lnp = (maxLng - minLng) * 0.35;
    await _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - lp, minLng - lnp),
          northeast: LatLng(maxLat + lp, maxLng + lnp),
        ),
        60,
      ),
    );
  }

  void _onPinTapped(PropertyPin pin) {
    if (_isDrilled) _restoreClusterMode();
    setState(() => _selectedPin = pin);
  }

  // ── Icon builders (cached) ─────────────────────────────────────────────────

  Future<BitmapDescriptor> _clusterIcon(int count) async {
    final key = 'c_$count';
    if (_iconCache.containsKey(key)) return _iconCache[key]!;
    const sz = 1000;
    final rec = ui.PictureRecorder();
    final cv = Canvas(rec);
    const o = Offset(sz / 2, sz / 2);
    cv.drawCircle(o, 38, Paint()
      ..color = const Color(0x551E73FF));
    cv.drawCircle(o, 28, Paint()
      ..color = const Color(0xFF1E73FF));
    cv.drawCircle(o, 20, Paint()
      ..color = const Color(0xCC1E73FF));
    final tp = TextPainter(
      text: TextSpan(
        text: '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )
      ..layout();
    tp.paint(cv, Offset(o.dx - tp.width / 2, o.dy - tp.height / 2));
    final img = await rec.endRecording().toImage(sz, sz);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    final desc = BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
    return _iconCache[key] = desc;
  }

  Future<BitmapDescriptor> _pricePinIcon(String label, {
    required bool isSpread,
  }) async {
    final key = '${isSpread ? "s" : "p"}_$label';
    if (_iconCache.containsKey(key)) return _iconCache[key]!;
    const pillH = 30.0;
    const triH = 9.0;
    const padH = 14.0;
    const txSz = 12.0;
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: txSz,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )
      ..layout();
    final pillW = (tp.width + padH * 2).ceilToDouble();
    final rec = ui.PictureRecorder();
    final cv = Canvas(rec, Rect.fromLTWH(0, 0, pillW, pillH + triH));
    final bg = isSpread ? const Color(0xFFFF6B35) : const Color(0xFF000000);
    final pnt = Paint()
      ..color = bg;
    cv.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, pillW, pillH),
        const Radius.circular(6),
      ),
      pnt,
    );
    cv.drawPath(
      Path()
        ..moveTo(pillW / 2 - 6, pillH)
        ..lineTo(pillW / 2 + 6, pillH)..lineTo(pillW / 2, pillH + triH)
        ..close(),
      pnt,
    );
    tp.paint(cv, Offset(padH, (pillH - tp.height) / 2));
    final img = await rec.endRecording().toImage(
      pillW.ceil(),
      (pillH + triH).ceil(),
    );
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    final desc = BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
    return _iconCache[key] = desc;
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 500,
      child: Stack(
    children: [
    SizedBox(
      width: double.infinity,
      height: 800,
      child: AppleMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(43.6533, -79.3750),
          zoom: 12,
        ),
        annotations: {..._baseAnnotations, ..._spreadAnnotations},
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        compassEnabled: true,
        onMapCreated: (ctrl) {
          _mapController = ctrl;
           _clusterManager.setMapController(ctrl);// ✅ CRITICAL: Initializes clustering!
          _clusterManager.updateMap();

        },
        onCameraMove: (pos) {
          _currentZoom = pos.zoom;
          _clusterManager.onCameraMove(CameraPosition(
            target: LatLng(pos.target.latitude, pos.target.longitude),
            zoom: pos.zoom,
          ));
          // Clear stale connector pts while camera moves
          if (_isDrilled && _centerScreenPt != null) {
            setState(() {
              _centerScreenPt = null;
              _targetScreenPts = [];
            });
          }
        },
        onCameraIdle: () {
          _clusterManager.updateMap();
          // Recompute connector pts after camera settles
          if (_isDrilled && _drilledCenter != null) {
            _updateConnectorPoints(_drilledCenter!, _spreadPositions);
          }
        },
        onTap: (_) {
          if (_isDrilled) _restoreClusterMode();
          setState(() => _selectedPin = null);
        },
      )),


        // Connector dashed lines overlay (pointer-transparent)
        if (_isDrilled)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _anim,
              builder:
                  (_, __) => CustomPaint(
                    size: MediaQuery.of(context).size,
                    painter: _ConnectorPainter(
                      center: _centerScreenPt,
                      targets: _targetScreenPts,
                      opacity: _anim.value,
                    ),
                  ),
            ),
          ),

        // Collapse hint (fades in with spread)
        if (_isDrilled)
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _anim,
              builder:
                  (_, child) => Opacity(opacity: _anim.value, child: child),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Tap map to collapse',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ),
          ),

        // Property info card
        if (_selectedPin != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 32,
            child: _PropertyCard(
              pin: _selectedPin!,
              onClose: () => setState(() => _selectedPin = null),
              onView: () => debugPrint('Navigate to ${_selectedPin!.id}'),
            ),
          ),


    ]
    )
    ,
    );
  }


  Future<c.Annotation> _dummyBuilder(cm.AppleCluster<PropertyPin> cluster) async {

      return Annotation(
        annotationId: AnnotationId(cluster.getId()),
        position: LatLng(cluster.location.latitude, cluster.location.longitude),
        icon: cluster.isMultiple
            ? await _clusterIcon(cluster.count)
            : await _pricePinIcon(cluster.items.first.priceLabel, isSpread: false),
      );
    }

  }

// ─────────────────────────────────────────────────────────────────────────────
//  PROPERTY CARD
// ─────────────────────────────────────────────────────────────────────────────

class _PropertyCard extends StatelessWidget {
  final PropertyPin pin;
  final VoidCallback onClose;
  final VoidCallback onView;

  const _PropertyCard({
    required this.pin,
    required this.onClose,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pin.priceLabel,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pin.address,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onView,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E73FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
              ),
              child: const Text('View'),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onClose,
              child: Icon(Icons.close, color: Colors.grey.shade400, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
