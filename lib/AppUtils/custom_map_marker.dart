import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:apple_maps_flutter/apple_maps_flutter.dart';



// FIX 1: mapBitmapsToMarkers must return a non-null List<Annotation>
List<Annotation> mapBitmapsToMarkers(
  List<Uint8List> bitmaps,
  List<LatLng> locations,
) {
  List<Annotation> annotations = [];

  for (int i = 0; i < bitmaps.length; i++) {
    annotations.add(
      Annotation(
        annotationId: AnnotationId('custom_marker_$i'),
        icon: BitmapDescriptor.fromBytes(bitmaps[i]),
        position: LatLng(
          locations[i].latitude,
          locations[i].longitude,
        ), // sample positions
      ),
    );
  }

  return annotations;
}

// // 2. FIXED mapClusterToMarkers
// List<Annotation> mapClusterToMarkers(
//   List<Uint8List> bitmaps,
//   List<ClusterModel> clusterList,
// ) {
//   final annotations = <Annotation>[];
//
//   for (int i = 0; i < bitmaps.length && i < clusterList.length; i++) {
//     annotations.add(
//       Annotation(
//         onTap: ()
//         {
//           print(clusterList[i].gridLng);
//
//           print(clusterList[i].gridLat);
//         },
//         annotationId: AnnotationId('cluster_$i'),
//         position: LatLng(
//           double.parse(clusterList[i].gridLat),
//           double.parse(clusterList[i].gridLng),
//         ),
//         icon: BitmapDescriptor.fromBytes(bitmaps[i]),
//         infoWindow: InfoWindow(title: 'markers+$i'),
//       ),
//     );
//   }
//
//   return annotations;
// }
//
// List<Circle> mapClusterToCircles(List<ClusterModel> clusterList) {
//   final circles = <Circle>[];
//
//   for (int i = 0; i < clusterList.length; i++) {
//     final now = DateTime.now();
//     final idString = clusterList[i].id.toString();
//     print(clusterList[i].radius.toDouble());
//     final circle = Circle(
//       circleId: CircleId(idString),
//       center: LatLng(
//         double.parse(clusterList[i].gridLat),
//         double.parse(clusterList[i].gridLng),
//       ),
//       // FIXED: use proper LatLng center
//       radius: 1000,
//       // km → meters
//       fillColor: Colors.blueAccent.withOpacity(0.2),
//       strokeColor: Colors.blueAccent,
//       strokeWidth: 3,
//     );
//     circles.add(circle);
//   }
//
//   return circles;
// }

// MarkerGenerator class
class MarkerGenerator {
  final Function(List<Uint8List>) callback;
  final List<Widget> markerWidgets;

  MarkerGenerator(this.markerWidgets, this.callback);

  void generate(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => afterFirstLayout(context),
    );
  }

  void afterFirstLayout(BuildContext context) {
    addOverlay(context);
  }

  void addOverlay(BuildContext context) {
    final overlayState = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) {
        return _MarkerHelper(markerWidgets: markerWidgets, callback: callback);
      },
      maintainState: true,
    );
    overlayState.insert(entry);
  }
}

class _MarkerHelper extends StatefulWidget {
  final List<Widget> markerWidgets;
  final Function(List<Uint8List>) callback;

  const _MarkerHelper({
    required this.markerWidgets,
    required this.callback,
  });

  @override
  _MarkerHelperState createState() => _MarkerHelperState();
}

class _MarkerHelperState extends State<_MarkerHelper> with AfterLayoutMixin {
  List<GlobalKey> globalKeys = []; // FIX 3: Use [] instead of List<GlobalKey>()

  @override
  void afterFirstLayout(BuildContext context) {
    _getBitmaps(context).then((list) {
      widget.callback(list);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(MediaQuery.of(context).size.width, 0),
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children:
              widget.markerWidgets.map((i) {
                final markerKey = GlobalKey();
                globalKeys.add(markerKey);
                return RepaintBoundary(key: markerKey, child: i);
              }).toList(),
        ),
      ),
    );
  }

  Future<List<Uint8List>> _getBitmaps(BuildContext context) async {
    var futures = globalKeys.map((key) => _getUint8List(key));
    return Future.wait(futures);
  }

  Future<Uint8List> _getUint8List(GlobalKey markerKey) async {
    RenderRepaintBoundary boundary =
        markerKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    var image = await boundary.toImage(pixelRatio: 2.0);
    ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
}

mixin AfterLayoutMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => afterFirstLayout(context),
    );
  }

  void afterFirstLayout(BuildContext context);
}
