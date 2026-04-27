import 'package:google_maps_flutter/google_maps_flutter.dart' as googleMap;

import '../../AppUtils/app_export_file.dart';
import '../../Model/cluster_response_model.dart';
import '../../property_detail_marker.dart';
import '../Controller/google_building_map_controller.dart';

class MapSample extends StatefulWidget {
  final List<ClusterGoogleModel> clusterList;
  final List<Boundary> boundary;

  const MapSample({
    super.key,
    required this.clusterList,
    required this.boundary,
  });

  @override
  State<MapSample> createState() => MapSampleState();
}

class MapSampleState extends State<MapSample> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GoogleBuildingMarkerProvider>(context, listen: false)
          .initIndividualMarkers(widget.clusterList, widget.boundary);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GoogleBuildingMarkerProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: Stack(
            children: [
              googleMap.GoogleMap(
                mapType: googleMap.MapType.normal,
                initialCameraPosition: googleMap.CameraPosition(
                  target: _getInitialPosition(widget.clusterList),
                  zoom: 10,
                ),
                markers: provider.markers,
                polygons: provider.polygons,
                onMapCreated: provider.setMapController,
                onCameraMove: provider.onCameraMove,
                onCameraIdle: provider.onCameraIdle,
                // Tapping the map background closes the property card
                onTap: (_) {
                  if (provider.property != null) {
                    provider.onDisableProperty();
                  }
                },
              ),

              if (provider.isBusy)
                const Center(child: CircularProgressIndicator()),

              if (provider.property != null)
                Positioned(
                  bottom: 14,
                  left: 10,
                  right: 10,
                  child: PropertyDetailMarker(
                    onDisable: provider.onDisableProperty,
                    status: provider.property?.status ?? "",
                    lat: double.parse(provider.property?.lat ?? "0"),
                    long: double.parse(provider.property?.lng ?? "0"),
                    area: provider.property?.squareFootage ?? "",
                    address: provider.property?.clusterAddress ?? "",
                    mlmNumber: provider.property?.mlsNumber ?? "",
                    price: provider.property?.price?.toString() ?? "",
                    imageUrl: provider.property!.media,
                    numberBed: provider.property?.beds?.toString() ?? "",
                    numberBath: provider.property?.baths?.toString() ?? "",
                    onclick: () {
                      provider.propertyDetail(provider.property?.mlsNumber);
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

googleMap.LatLng _getInitialPosition(List<ClusterGoogleModel> clusters) {
  if (clusters.isNotEmpty) {
    return googleMap.LatLng(
      clusters.first.location.latitude,
      clusters.first.location.longitude,
    );
  }
  return PrefUtils().getLocationPerson()?.lng != 0.0
      ? googleMap.LatLng(
    PrefUtils().getLocationPerson()?.lat ?? 0.0,
    PrefUtils().getLocationPerson()?.lng ?? 0.0,
  )
      : const googleMap.LatLng(51.04, -114.07); // Default Calgary
}
