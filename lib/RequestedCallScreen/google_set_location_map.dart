

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../CommonWidget/common_typeAhead_field_widget.dart';
import '../CommonWidget/common_vertical_spacer.dart';


import '../AppUtils/app_constant.dart';

import '../CommonWidget/custom_text_page.dart';

import '../Model/location_model_response.dart';
import 'Controller/google_set_location_controller.dart';

class GoogleSetLocationMapPage extends StatefulWidget {
  String address = "";
  LatLng location;

  GoogleSetLocationMapPage({
    required this.address,
    required this.location,
    super.key,
  });

  @override
  State<GoogleSetLocationMapPage> createState() =>
      _GoogleSetLocationMapPageState();
}

class _GoogleSetLocationMapPageState extends State<GoogleSetLocationMapPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.address != "") {

        Provider.of<GoogleSetLocationController>(
          context,
          listen: false,
        ).setAddress(
          description: widget.address,
          placeId: widget.address,
          lat: widget.location.latitude ?? 0.0,
          lng: widget.location.longitude ?? 0.0,
        );
      }
    });
    // Set initial value, e.g., previous search or location

  }

  @override
  Widget build(BuildContext context) {
        return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, [
          widget.address.isEmpty ||
              Provider.of<GoogleSetLocationController>(context, listen: false)
                  .searchTextController.text.isEmpty
              ? {"CurrentLocation": "", "address": ""}
              : {
            "CurrentLocation": Provider.of<GoogleSetLocationController>(context, listen: false).currentPosition,
            "address": Provider.of<GoogleSetLocationController>(context, listen: false).address,
          }
        ]);
        return false;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        appBar: customAppBar(title: "Select Location"),
        body: Column(
          children: [
            commonVerticalSpace(0.02),
            Padding(
              padding: EdgeInsets.only(left: 12, right: 12, bottom: 15),
              child: Consumer<GoogleSetLocationController>(
                builder: (context, controller, child) {
                  return CommonTypeAheadField<LocationModelResponseDatum>(  // ✅ Changed generic type
                    onChanged: (value) {
                      controller.notifyListeners();
                    },
                    hintText: 'Search location',
                    color: Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).appBarTheme.backgroundColor,
                    externalController: controller.searchTextController,
                    // ✅ Fixed: Use controller.suggestionsController with correct type
                    suggestionsController: controller.suggestionsController,
                    suggestionsCallback: (pattern) async {
                      if (pattern.isEmpty) {
                        return [];
                      } else {
                        controller.notifyListeners();
                        return controller.getLocationSuggestions(pattern);
                      }
                    },
                    itemBuilder: (context, suggestion) {
                      return ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: suggestion.data.length,
                        itemBuilder: (context, index) {
                          final location = suggestion.data[index];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            onTap: () {
                              controller.setSelectedPlace(
                                description: location.name ?? '',
                                placeId: location.placeId ?? "25",
                                lng: location.lng ?? 0.0,
                                lat: location.lat ?? 0.0,
                              );

                              // ✅ Auto-handled by setSelectedPlace method
                              controller.suggestionsController.close();
                            },
                            title: AppText(
                              text: location.name,
                              textSize: 13.0,
                              lineHeight: 1.4,
                            ),
                            trailing: AppText(
                              text: suggestion.type
                                  .replaceAll("_", " ")
                                  .replaceAll(RegExp(r'\s+'), ' ')
                                  .trim(),
                              textSize: 11.0,
                              lineHeight: 1.2,
                            ),
                          );
                        },
                        separatorBuilder: (context, index) => const Divider(),
                      );
                    },
                    onItemSelected: (LocationModelResponseDatum value) {

                    },
                  );
                },
              ),
            ),


            Consumer<GoogleSetLocationController>(
              builder: (context, mapProvider, child) {
                return Expanded(
                  child: Stack(
                    children: [
                      GoogleMap(
                        onMapCreated: mapProvider.setMapController,
                        initialCameraPosition: CameraPosition(
                          target: mapProvider.currentPosition,
                          zoom: 14.0,
                        ),
                        markers: mapProvider.markers,
                        circles: mapProvider.circles,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        onTap: mapProvider.onMapTap,
                      ),
                      Positioned(
                        bottom: 30,
                        left: 80,
                        right: 80,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.5,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context, [
                              mapProvider.searchTextController.text.isEmpty?{
                                "CurrentLocation": "",
                                "address": "",
                              }:  {
                                  "CurrentLocation": mapProvider.currentPosition,
                                  "address": mapProvider.address,
                                },
                              ]);
                            },
                            child: Text(
                              "Done",
                              style: Theme.of(
                                context,
                              ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
