import '../../ManageNeighborhoodScreen/Controller/apple_place_controller.dart';

import '../../AppUtils/app_export_file.dart';

class AppleMapComponent extends StatefulWidget {
  const AppleMapComponent({super.key});

  @override
  State<AppleMapComponent> createState() => _AppleMapComponentState();
}

class _AppleMapComponentState extends State<AppleMapComponent> {
  @override
  void initState() {
    // TODO: implement initState
    Provider.of<ApplePlaceController>(
      context,
      listen: false,
    ).setContext(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PlaceProvider, ApplePlaceController>(
      builder: (context, placeController, anotherController, child) {
        return placeController.isSuggestList
            ? SizedBox()
            : AppleMap(
              onMapCreated: anotherController.setMapController,
              initialCameraPosition: CameraPosition(
                target: anotherController.currentPosition,
                zoom: 11.0,
              ),

              annotations: anotherController.markers,
              circles: Set<Circle>.of(anotherController.circles.values),
              onTap: (LatLng latLng) {
                anotherController.updatePosition(latLng);
              },
            );
      },
    );
  }
}
