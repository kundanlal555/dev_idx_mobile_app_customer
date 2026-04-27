import '../../AppUtils/app_export_file.dart';
import '../../AppUtils/marker_change_icon.dart';

class ApplePlaceController extends ChangeNotifier {
  LatLng _currentPosition = const LatLng(0.0, 0.0);
  Set<Annotation> _markers = {};
  final Map<CircleId, Circle> _circles = {};
  late AppleMapController _mapController;

  LatLng get currentPosition => _currentPosition;
  BuildContext? context;

  Set<Annotation> get markers => _markers;

  Map<CircleId, Circle> get circles => _circles;

  void updatePosition(LatLng position) {
    _currentPosition = position;
    updateMarkerAndCircle(position);
    _mapController.moveCamera(CameraUpdate.newLatLng(position));
  }

  Future<void> updateMarkerAndCircle(LatLng position) async {
    final Uint8List startIcon = await getBytesFromAsset(
      AssetsImage.currentLocationMarkerIcon,
      100,
    );
    _markers = {
      Annotation(
        icon: BitmapDescriptor.fromBytes(startIcon),
        annotationId: AnnotationId('selected_location'),
        position: position,
        infoWindow: InfoWindow(title: 'Selected Location'),
      ),
    };
    _circles.clear();
    final circle = Circle(
      circleId: CircleId('circleId'),
      center: position,
      radius: 10,

      fillColor: Colors.red.withOpacity(0.3),
      strokeColor: Colors.red,

      strokeWidth: 2,
    );
    // Ensure only one circle
    _circles[circle.circleId] = circle;

    notifyListeners();
  }

  void setMapController(AppleMapController controller) {
    _mapController = controller;
    final placeProvider = Provider.of<PlaceProvider>(context!, listen: false);
    placeProvider.initcall(context!);
  }

  void setContext(BuildContext context) {
    this.context = context;
  }
}
