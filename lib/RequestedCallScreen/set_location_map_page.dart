import '../AppUtils/app_export_file.dart';

import '../CommonWidget/common_typeAhead_field_widget.dart';
import '../Model/location_model_response.dart';

class SetLocationMapPage extends StatefulWidget {
  String address ;
  LatLng location;

  SetLocationMapPage({
    required this.address,
    required this.location,
    super.key,
  });

  @override
  State<SetLocationMapPage> createState() => _SetLocationMapPageState();
}

class _SetLocationMapPageState extends State<SetLocationMapPage> {
  @override
  void initState() {
    super.initState();

    // Set initial value, e.g., previous search or location
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.address != "") {
        Provider.of<SetLocationPageController>(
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
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, [
          widget.address.isEmpty ||
              Provider.of<SetLocationPageController>(context, listen: false)
                  .searchTextController.text.isEmpty
              ? {"CurrentLocation": "", "address": ""}
              : {
            "CurrentLocation": Provider.of<SetLocationPageController>(context, listen: false).currentPosition,
            "address": Provider.of<SetLocationPageController>(context, listen: false).address,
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
              padding: EdgeInsets.only(left: 12, right: 12,bottom: 15),
              child: Consumer<SetLocationPageController>(
                builder: (context, controller, child) {
                  return CommonTypeAheadField<LocationModelResponseDatum>(
                    onChanged: (value) {
                      controller.notifyListeners();
                    },
                    hintText: 'Search location',
                    color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).appBarTheme.backgroundColor,
                    externalController: controller.searchTextController,
                    suggestionsController: controller.suggestionsController,
                    suggestionsCallback: (pattern) async {
                      if (pattern.isEmpty) {
                        return [];
                      } else {
                        controller.notifyListeners();
                        // Call your API using pattern as query and return the list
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
                            onTap:
                                () => {
                                  controller.setSelectedPlace(
                                    description: location.name ?? '',
                                    placeId: location.placeId ?? "25",
                                    lng: location.lng ?? 0.0,
                                    lat: location.lat ?? 0.0,

                                  ),

                                  // Provider.of<SetLocationPageController>(
                                  //   context,
                                  //   listen: false,
                                  // ).setSelectedPlace(
                                  //   description: location.name ?? '',
                                  //   placeId: location.name ?? '',
                                  //   lat: location.lat,
                                  //   lng: location.lng,
                                  // ),
                                  //
                                  // controller.searchTextController.text =
                                  //     location.name ?? '',
                                  // controller.suggestionsController.close(),
                                },
                            // Handled by onItemSelected below
                            title: AppText(
                              text: location.name,
                              textSize: 13.0,
                              lineHeight: 1.4,
                            ),
                            trailing: AppText(
                              text:
                                  suggestion.type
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
                    onItemSelected: (LocationModelResponseDatum value) {},
                  );

                  // return TypeAheadField<LocationModelResponseDatum>(
                  //   debounceDuration: Duration(milliseconds: 400),
                  //   builder: (context, controllers, focusNode) {
                  //     controller.searchTextController =
                  //         controllers; // Store controller reference
                  //     return TextField(
                  //       controller: controllers,
                  //       focusNode: focusNode,
                  //       decoration: InputDecoration(
                  //         hintText: 'Search location',
                  //         prefixIcon: Image.asset(
                  //           AssetsImage.searchIcon,
                  //           color: Theme.of(context).iconTheme.color,
                  //         ),
                  //         suffixIconColor: Theme.of(context).iconTheme.color,
                  //         hintStyle: TextStyle(
                  //           color: AppColors.outLineGrayColor400,
                  //           fontFamily: fontfamily,
                  //           fontSize: 14.0,
                  //         ),
                  //         contentPadding: EdgeInsets.only(top: 10),
                  //         enabledBorder: InputBorder.none,
                  //         focusedBorder: InputBorder.none,
                  //         fillColor:   Theme.of(
                  //           navigatorGlobalKey.currentState!.context,
                  //         ).appBarTheme.backgroundColor,
                  //         filled: true,
                  //         border: OutlineInputBorder(),
                  //         suffixIcon:
                  //             controllers.text.isEmpty
                  //                 ? SizedBox()
                  //                 : IconButton(
                  //                   onPressed: () {
                  //                     controller.setClearSearch();
                  //                     controllers.text = "";
                  //                   },
                  //                   icon: Icon(Icons.close),
                  //                 ),
                  //       ),
                  //       onChanged: (value) {
                  //         controller.notifyListeners();
                  //       },
                  //     );
                  //   },
                  //   suggestionsController: controller.suggestionsController,
                  //
                  //   itemBuilder: (
                  //     context,
                  //     LocationModelResponseDatum suggestion,
                  //   ) {
                  //     return ListView.separated(
                  //       padding: EdgeInsets.zero,
                  //       // ✅ Remove padding
                  //       shrinkWrap: true,
                  //       physics: NeverScrollableScrollPhysics(),
                  //       itemCount: suggestion.data.length,
                  //       itemBuilder: (context, index) {
                  //         final location = suggestion.data[index];
                  //         return ListTile(
                  //           dense: true,
                  //           // ✅ Compact ListTile
                  //           contentPadding: EdgeInsets.symmetric(
                  //             horizontal: 16,
                  //             vertical: 4,
                  //           ),
                  //           // ✅ Tight padding
                  //           onTap: () {
                  //             Provider.of<PlaceProvider>(
                  //               context,
                  //               listen: false,
                  //             ).setSelectedPlace(
                  //               description: location.name ?? '',
                  //               placeId: location.placeId ?? "25",
                  //               lng: location.lng ?? 0.0,
                  //               lat: location.lat ?? 0.0,
                  //               context: context,
                  //             );
                  //             controller.searchTextController?.text =
                  //                 location.name ?? '';
                  //             controller.suggestionsController.close();
                  //           },
                  //           title: AppText(
                  //             text: location.name,
                  //             textSize: 13.0,
                  //             lineHeight: 1.4, // ✅ Tighter line height
                  //           ),
                  //           trailing: AppText(
                  //             text:
                  //                 suggestion.type
                  //                     .replaceAll("_", " ")
                  //                     .replaceAll(RegExp(r'\s+'), ' ')
                  //                     .trim(),
                  //             textSize: 11.0,
                  //             lineHeight: 1.2, // ✅ Tighter line height
                  //           ),
                  //         );
                  //       },
                  //       separatorBuilder:
                  //           (context, index) =>
                  //               Divider(height: 0.5), // ✅ Minimal divider
                  //     );
                  //   },
                  //
                  //   onSelected: (LocationModelResponseDatum value) {},
                  //   // Handled in ListTile onTap
                  //   suggestionsCallback: (pattern) async {
                  //     if (pattern.isEmpty) {
                  //       return [];
                  //     }
                  //     // Call your API using pattern as query and return the list
                  //     return controller.getLocationSuggestions(pattern);
                  //   },
                  // );
                },
              ),
            ),


            Consumer<SetLocationPageController>(
              builder: (context, mapProvider, child) {
                return Expanded(
                  child: Stack(
                    children: [
                      AppleMap(
                        onMapCreated: mapProvider.setMapController,
                        initialCameraPosition: CameraPosition(
                          target: mapProvider.currentPosition,
                          zoom: 14.0,
                        ),
                        annotations: mapProvider.markers,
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
                                  mapProvider.searchTextController.text==""?
                                  {
                                    "CurrentLocation":"",
                                    "address": "",
                                  }:
                                  {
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
