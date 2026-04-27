import '../../AppUtils/app_export_file.dart';

import '../../Model/cluster_response_model.dart';
import '../../property_detail_marker.dart';
import '../Controller/apple_bulding_map_controller.dart';

class AppleMapBuildingComponent extends StatefulWidget {
  final List<ClusterModel> clusterList;
  final List<Boundary> boundary;

  const AppleMapBuildingComponent({
    super.key,
    required this.clusterList,
    required this.boundary,
  });

  @override
  State<AppleMapBuildingComponent> createState() =>
      _AppleMapBuildingComponentState();
}

class _AppleMapBuildingComponentState extends State<AppleMapBuildingComponent> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppleBuildingMarkerProvider>(
      builder: (context, provider, child) => Stack(
        children: [
          AppleMap(
            initialCameraPosition: CameraPosition(
              target: _getInitialPosition(widget.clusterList),
              zoom: 12,
            ),
            annotations: provider.annotations,
            minMaxZoomPreference: MinMaxZoomPreference.unbounded,
            polygons: provider.polygons,
            onMapCreated: (controller) {
              provider.setMapController(controller);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                provider.initIndividualMarkers(
                  widget.clusterList,
                  widget.boundary,
                );
              });
            },
            onCameraMove: provider.onCameraMove,
            onCameraIdle: provider.onCameraIdle,
            onTap: (LatLng position) {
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
                onDisable: () {
                  provider.onDisableProperty();
                },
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
  }
}

LatLng _getInitialPosition(List<ClusterModel> clusters) {
  if (clusters.isNotEmpty) return clusters.first.location;
  return PrefUtils().getLocationPerson()?.description != ""
      ? LatLng(
    PrefUtils().getLocationPerson()?.lat ?? 0.0,
    PrefUtils().getLocationPerson()?.lng ?? 0.0,
  )
      : LatLng(51.04, -114.07); // Default Calgary
}
