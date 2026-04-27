import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../Controller/google_place_controller.dart';
import '../Controller/select_place_controller.dart';

class GoogleMapComponent extends StatefulWidget {
  const GoogleMapComponent({super.key});

  @override
  State<GoogleMapComponent> createState() => _GoogleMapComponentState();
}

class _GoogleMapComponentState extends State<GoogleMapComponent> {

  @override
  void initState() {
    // TODO: implement initState
    Provider.of<GooglePlaceController>(
      context,
      listen: false,
    ).setContext(context);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<PlaceProvider, GooglePlaceController>(
      builder: (context, placeController, anotherController, child) {
        return placeController.isSuggestList
            ? SizedBox()
            : GoogleMap(
              onMapCreated: anotherController.setMapController,
              initialCameraPosition: CameraPosition(
                target: anotherController.currentPosition,
                zoom: 11.0,
              ),
              markers: Set<Marker>.of(anotherController.markers),
              circles: Set<Circle>.of(anotherController.circles),
              onTap: (LatLng latLng) {
                anotherController.updatePosition(latLng);
              },
            );
      },
    );
  }
}
