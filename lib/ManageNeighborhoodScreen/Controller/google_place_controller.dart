import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../AppUtils/app_export_file.dart' hide LatLng, Circle, CameraUpdate, BitmapDescriptor, InfoWindow, CircleId; // ✅ Add back Provider import
import '../../AppUtils/marker_change_icon.dart';

class GooglePlaceController extends ChangeNotifier {
  LatLng _currentPosition = const LatLng(0.0, 0.0);
  Set<Marker> _markers = {};
  Set<Circle> _circles = {}; // ✅ FIX 1: Set<Circle> (not Map)
  GoogleMapController? _mapController; // ✅ FIX 2: Nullable (not late)

  BuildContext? context;

  LatLng get currentPosition => _currentPosition;
  Set<Marker> get markers => _markers;
  Set<Circle> get circles => _circles; // ✅ Set<Circle>

  void updatePosition(LatLng position) {
    _currentPosition = position;
    updateMarkerAndCircle(position);
    _mapController?.animateCamera(CameraUpdate.newLatLng(position)); // ✅ Safe null check
  }

  Future<void> updateMarkerAndCircle(LatLng position) async {
    final Uint8List startIcon = await getBytesFromAsset(
      AssetsImage.currentLocationMarkerIcon,
      100,
    );

    _markers = {
      Marker(
        markerId: const MarkerId('selected_location'),
        position: position,
        icon: BitmapDescriptor.fromBytes(startIcon),
        infoWindow: const InfoWindow(title: 'Selected Location'),
      ),
    };

    // ✅ FIX 3: Set<Circle> - Direct assignment (no Map indexing)
    _circles = {
      Circle(
        circleId: const CircleId('circleId'),
        center: position,
        radius: 10,
        fillColor: Colors.red.withOpacity(0.3),
        strokeColor: Colors.red,
        strokeWidth: 2,
      ),
    };

    notifyListeners();
  }

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
    // ✅ SAME LOGIC as AppleMap
    final placeProvider = Provider.of<PlaceProvider>(context!, listen: false);
    placeProvider.initcall(context!);
  }

  void setContext(BuildContext context) {
    this.context = context;
    // ✅ Remove unnecessary notifyListeners()
  }
}
