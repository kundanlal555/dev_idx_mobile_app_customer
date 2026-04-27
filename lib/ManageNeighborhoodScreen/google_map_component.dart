import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../AppUtils/app_constant.dart';
import '../AppUtils/app_data_item.dart';
import '../AppUtils/shared_preferences.dart';
import '../CommonWidget/common_dailog_page_widget.dart';
import '../CommonWidget/common_form_dropDown.dart';
import '../CommonWidget/common_horizontal_space.dart';
import '../CommonWidget/common_typeAhead_field_widget.dart';
import '../CommonWidget/common_vertical_spacer.dart';
import '../CommonWidget/custom_text_page.dart';
import '../Model/location_model_response.dart';
import 'Controller/google_map_controller.dart';
import 'Controller/select_place_controller.dart';

class GoogleMapComponent extends StatelessWidget {
  const GoogleMapComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      appBar: customAppBarBoxDecoration(
        appBarChild: AppBar(
          titleSpacing: 0.0,
          leadingWidth: 0.0,

          title: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              commonHorizontalSpace(0.02),

              // Left button
              iconArrowButton(context, () => Navigator.pop(context)),

              // Equal spacing on both sides for centering
              Spacer(),

              AppText(
                text: "Manage Neighborhood",
                style: AppTextStyle.medium,
                textSize: 18.0,
                color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).appBarTheme.titleTextStyle!.color,
              ),

              Spacer(), // Mirrors left spacer
            ],
          ),

          // actions: [
          //   SizedBox(
          //     height: 35,
          //
          //     child: Consumer<GoogleMapComponentController>(
          //       builder:
          //           (context, controller, child) => GestureDetector(
          //             onTap: () {
          //               PrefUtils().saveSelectedPlace(
          //                 SelectedPlace(
          //                   description: controller.address,
          //                   placeId: controller.sliderValue.toInt().toString(),
          //                   lng: controller.currentPosition.longitude,
          //                   lat: controller.currentPosition.latitude,
          //                   propertyType: controller.propertyType,
          //                 ),
          //               );
          //
          //             },
          //             child: Padding(
          //               padding: const EdgeInsets.only(top: 4),
          //               child: AppText(
          //                 text: "Done",
          //                 textSize: 16.0,
          //                 lineHeight: 1.5,
          //                 style: AppTextStyle.medium,
          //               ),
          //             ),
          //           ),
          //     ),
          //   ),
          //
          //   SizedBox(width: 20),
          // ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 12, right: 12, top: 8),
            child: Consumer<GoogleMapComponentController>(
              builder: (context, controller, child) {
                return CommonTypeAheadField<LocationModelResponseDatum>(
                  onChanged: (value) {
                    controller.setClearSearch(value);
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

                                  context: context,
                                ),

                                controller.searchTextController.text =
                                    location.name ?? '',
                                controller.suggestionsController.close(),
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
          commonVerticalSpace(0.01),
          Expanded(
            child: Consumer<GoogleMapComponentController>(
              builder:
                  (context, controller, child) => Stack(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height / 1.8,
                        child: GoogleMap(
                          onMapCreated: controller.setMapController,
                          initialCameraPosition: CameraPosition(
                            target: controller.currentPosition,
                          ),
                          markers: Set<Marker>.of(controller.markers),
                          circles: Set<Circle>.of(controller.circles),
                          onTap: (LatLng latLng) {
                            // controller.updatePosition(latLng);
                          },
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height / 3.3,
                          decoration: BoxDecoration(
                            color:
                                Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer,
                          ),

                          child: Padding(
                            padding: EdgeInsets.only(
                              left: 20,
                              right: 20,
                              top: 10,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  text:
                                      "Showing listings within ${controller.sliderValue.toInt()}km of",
                                  textSize: 18.0,
                                  lineHeight: 1.6,
                                  maxlines: 3,
                                  textAlign: TextAlign.left,
                                  style: AppTextStyle.medium,
                                ),
                                AppText(
                                  text: controller.searchTextController.text,
                                  textSize: 18.0,
                                  lineHeight: 1.6,
                                  maxlines: 3,
                                  textAlign: TextAlign.left,
                                  style: AppTextStyle.medium,
                                ),
                                commonVerticalSpace(0.01),

                                FormDropDown(
                                  onclick: () {
                                    controller.setValuePropertyType("");
                                  },
                                  iconData:
                                      controller.propertyType == "" ||
                                              controller.propertyType == "null"
                                          ? null
                                          : Icons.close,
                                  selectedItem: (val) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                          controller.setValuePropertyType(val);
                                        });
                                  },
                                  multiOption:
                                      propertyType.map((data) {
                                        return DropdownMenuItem<String>(
                                          value: data,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 10,
                                            ),
                                            child: AppText(
                                              text: data,
                                              overflow: TextOverflow.ellipsis,

                                              style: AppTextStyle.medium,
                                              textSize: 15.0,
                                              maxlines: 1,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                  selectValue:
                                      controller.propertyType == "null"
                                          ? ""
                                          : controller.propertyType,

                                  decorationBox: BoxDecoration(
                                    color:
                                        Theme.of(
                                          context,
                                        ).colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(5),
                                  ),

                                  title: 'Property Type',
                                ),
                                commonVerticalSpace(0.01),
                                // controller.address == ""
                                //     ? SizedBox()
                                //     : displayAddress(context, controller),
                                //
                                // commonVerticalSpace(0.03),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 10,
                                    right: 5,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width /
                                            1.45,
                                        child: Slider(
                                          padding: EdgeInsets.zero,
                                          value:
                                              controller.sliderValue == 0
                                                  ? 2
                                                  : controller.sliderValue,
                                          min: 2,
                                          max: 50,
                                          onChanged: (double value) {
                                            controller.setSliderValue(value);
                                          },
                                          inactiveColor: Color(0xffDBDBDB),
                                          activeColor: Color(0xffE50914),
                                          thumbColor: Color(0xffE50914),
                                          label:
                                              "${controller.sliderValue.toInt()} Km",
                                        ),
                                      ),
                                      AppText(
                                        text:
                                            "${controller.sliderValue.toInt()} Km",
                                        textSize: 14.0,
                                      ),
                                    ],
                                  ),
                                ),
                                commonVerticalSpace(0.02),
                                Center(
                                  child: SizedBox(
                                    height: 45,

                                    width:
                                        MediaQuery.of(context).size.width / 1.8,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        print(controller.searchTextController.text .isEmpty);
                                        print(       controller
                                            .selectedPlace
                                            ?.description ??
                                            "",);
                                        controller.searchTextController.text .isEmpty
                                            ? PrefUtils().saveSelectedPlace(
                                              SelectedPlace(
                                                description: "",
                                                placeId:
                                                    controller.sliderValue
                                                        .toInt()
                                                        .toString() ??
                                                    "",
                                                lng: 0.0,
                                                lat: 0.0,
                                                propertyType:
                                                    controller.propertyType ??
                                                    "",
                                              ),
                                            )
                                            : PrefUtils().saveSelectedPlace(
                                              SelectedPlace(
                                                description:
                                                    controller
                                                        .selectedPlace
                                                        ?.description ??
                                                    "",
                                                placeId:
                                                    controller.sliderValue
                                                        .toInt()
                                                        .toString() ??
                                                    "",
                                                lng:
                                                    controller
                                                        .selectedPlace
                                                        ?.lng ??
                                                    0.0,
                                                lat:
                                                    controller
                                                        .selectedPlace
                                                        ?.lat ??
                                                    0.0,
                                                propertyType:
                                                    controller.propertyType ??
                                                    "",
                                              ),
                                            );
                                        Navigator.pop(context, "ok");
                                        // Navigator.pushNamed(
                                        //   context,
                                        //   setNeighborHoodRoute,
                                        // ).then((value) {
                                        //   if (value != null && value is List) {
                                        //     printLog(
                                        //       "Googledjdsajasdjkhhj",
                                        //       value.toString(),
                                        //     );
                                        //     List data = value as List;
                                        //     controller.setAddressofLocation(
                                        //       data[0],
                                        //       data[1],
                                        //       data[2],
                                        //     );
                                        //   }
                                        // });
                                      },
                                      child: Text(
                                        "Done",
                                        style: Theme.of(context)
                                            .elevatedButtonTheme
                                            .style
                                            ?.textStyle
                                            ?.resolve({}),
                                      ),
                                    ),
                                  ),
                                ),
                                //
                                // Row(
                                //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                //   children: [
                                //     SizedBox(
                                //       height: 45,
                                //
                                //       width:
                                //           MediaQuery.of(context).size.width * 0.55,
                                //       child: ElevatedButton(
                                //         onPressed: () {
                                //           Navigator.pushNamed(
                                //             context,
                                //             setNeighborHoodRoute,
                                //           ).then((value) {
                                //             if (value != null && value is List) {
                                //               List data = value as List;
                                //               controller.setAddressofLocation(
                                //                 data[0],
                                //                 data[1],
                                //                 data[2],
                                //               );
                                //             }
                                //           });
                                //
                                //           // );
                                //           // //
                                //           //
                                //           //
                                //           // showDialog(
                                //           //   context:
                                //           //       navigatorGlobalKey.currentState!.context,
                                //           //   builder:
                                //           //       (_) => Dialog(
                                //           //
                                //           //         backgroundColor: Colors.transparent,
                                //           //         child: StatefulBuilder(
                                //           //           builder: (context, setState) {
                                //           //             return Container(
                                //           //               width: 200,
                                //           //               padding: const EdgeInsets.all(10),
                                //           //
                                //           //               decoration: BoxDecoration(
                                //           //                 color: AppColors.whiteColor,
                                //           //                 borderRadius:
                                //           //                     const BorderRadius.all(
                                //           //                       Radius.circular(16),
                                //           //                     ),
                                //           //               ),
                                //           //               child: Column(
                                //           //                 mainAxisSize: MainAxisSize.min,
                                //           //                 // mainAxisAlignment: MainAxisAlignment.spaceAround,
                                //           //                 crossAxisAlignment:
                                //           //                     CrossAxisAlignment.center,
                                //           //                 children: [
                                //           //                   commonVerticalSpace(0.01),
                                //           //                   AppText(
                                //           //                     text:
                                //           //                         'Remove “Amber Trails?"',
                                //           //                     textSize: 20.0,
                                //           //                     style: AppTextStyle.medium,
                                //           //                     lineHeight: 1.5,
                                //           //                   ),
                                //           //
                                //           //                   Divider(
                                //           //                     color: Color(0xffD4D4D4),
                                //           //                   ),
                                //           //                   IntrinsicHeight(
                                //           //                     child: Row(
                                //           //                       crossAxisAlignment:
                                //           //                           CrossAxisAlignment
                                //           //                               .start,
                                //           //                       mainAxisAlignment:
                                //           //                           MainAxisAlignment
                                //           //                               .spaceEvenly,
                                //           //                       children: [
                                //           //                         AppText(
                                //           //                           text: "Cancel",
                                //           //                           textSize: 14.0,
                                //           //                           color: Color(
                                //           //                             0xff555555,
                                //           //                           ),
                                //           //                           lineHeight: 1.5,
                                //           //                           fontWeight:
                                //           //                               FontWeight.w400,
                                //           //                         ),
                                //           //
                                //           //                        SizedBox(
                                //           //                          height: 30,
                                //           //                          child:  VerticalDivider(
                                //           //                              endIndent: 2.0,
                                //           //                              indent: 0.2,
                                //           //                              color: Color(
                                //           //                                0xffD4D4D4,
                                //           //                              ),
                                //           //                           thickness: 2,
                                //           //                          )
                                //           //                         ),
                                //           //                         AppText(
                                //           //                           text: "Remove",
                                //           //                           textSize: 14.0,
                                //           //                           lineHeight: 1.5,
                                //           //                           fontWeight:
                                //           //                               FontWeight.w500,
                                //           //                         ),
                                //           //                       ],
                                //           //                     ),
                                //           //                   ),
                                //           //
                                //           //                 ],
                                //           //               ),
                                //           //             );
                                //           //           },
                                //           //         ),
                                //           //       ),
                                //           // );
                                //         },
                                //         child: Text(
                                //           "Add Neighborhood",
                                //           style: Theme.of(context)
                                //               .elevatedButtonTheme
                                //               .style
                                //               ?.textStyle
                                //               ?.resolve({}),
                                //         ),
                                //       ),
                                //     ),
                                //     // GestureDetector(
                                //     //   onTap: () {
                                //     //     Navigator.pushNamed(
                                //     //       context,
                                //     //       setNeighborHoodRoute,
                                //     //     ).then((value) {
                                //     //       if (value != null && value is List) {
                                //     //         List data = value as List;
                                //     //         controller.setAddressofLocation(
                                //     //           data[0],
                                //     //           data[1],
                                //     //           data[2],
                                //     //         );
                                //     //       }
                                //     //     });
                                //     //   },
                                //     //   child: Container(
                                //     //     height: 50,
                                //     //
                                //     //       width: MediaQuery.of(context).size.width * 0.4,
                                //     //     padding: EdgeInsets.all(12),
                                //     //     decoration: BoxDecoration(
                                //     //       borderRadius: BorderRadius.circular(6),
                                //     //       color:
                                //     //       Theme.of(
                                //     //         context,
                                //     //       ).elevatedButtonTheme.c,
                                //     //     ),
                                //     //     child: Center(
                                //     //       child: AppText(
                                //     //         text: "Add Neighborhood",
                                //     //         textSize: 14.0,
                                //     //       ),
                                //     //     ),
                                //     //   ),
                                //     // ),
                                //     SizedBox(
                                //       height: 45,
                                //
                                //       width:
                                //           MediaQuery.of(context).size.width * 0.3,
                                //       child: ElevatedButton(
                                //         onPressed: () {
                                //           PrefUtils().saveSelectedPlace(
                                //             SelectedPlace(
                                //               description: controller.address,
                                //               placeId:
                                //                   controller.sliderValue
                                //                       .toInt()
                                //                       .toString(),
                                //               lng:
                                //                   controller
                                //                       .currentPosition
                                //                       .longitude,
                                //               lat:
                                //                   controller
                                //                       .currentPosition
                                //                       .latitude,
                                //               propertyType: controller.propertyType,
                                //             ),
                                //           );
                                //           Navigator.pop(context);
                                //
                                //           // );
                                //           // //
                                //           //
                                //           //
                                //           // showDialog(
                                //           //   context:
                                //           //       navigatorGlobalKey.currentState!.context,
                                //           //   builder:
                                //           //       (_) => Dialog(
                                //           //
                                //           //         backgroundColor: Colors.transparent,
                                //           //         child: StatefulBuilder(
                                //           //           builder: (context, setState) {
                                //           //             return Container(
                                //           //               width: 200,
                                //           //               padding: const EdgeInsets.all(10),
                                //           //
                                //           //               decoration: BoxDecoration(
                                //           //                 color: AppColors.whiteColor,
                                //           //                 borderRadius:
                                //           //                     const BorderRadius.all(
                                //           //                       Radius.circular(16),
                                //           //                     ),
                                //           //               ),
                                //           //               child: Column(
                                //           //                 mainAxisSize: MainAxisSize.min,
                                //           //                 // mainAxisAlignment: MainAxisAlignment.spaceAround,
                                //           //                 crossAxisAlignment:
                                //           //                     CrossAxisAlignment.center,
                                //           //                 children: [
                                //           //                   commonVerticalSpace(0.01),
                                //           //                   AppText(
                                //           //                     text:
                                //           //                         'Remove “Amber Trails?"',
                                //           //                     textSize: 20.0,
                                //           //                     style: AppTextStyle.medium,
                                //           //                     lineHeight: 1.5,
                                //           //                   ),
                                //           //
                                //           //                   Divider(
                                //           //                     color: Color(0xffD4D4D4),
                                //           //                   ),
                                //           //                   IntrinsicHeight(
                                //           //                     child: Row(
                                //           //                       crossAxisAlignment:
                                //           //                           CrossAxisAlignment
                                //           //                               .start,
                                //           //                       mainAxisAlignment:
                                //           //                           MainAxisAlignment
                                //           //                               .spaceEvenly,
                                //           //                       children: [
                                //           //                         AppText(
                                //           //                           text: "Cancel",
                                //           //                           textSize: 14.0,
                                //           //                           color: Color(
                                //           //                             0xff555555,
                                //           //                           ),
                                //           //                           lineHeight: 1.5,
                                //           //                           fontWeight:
                                //           //                               FontWeight.w400,
                                //           //                         ),
                                //           //
                                //           //                        SizedBox(
                                //           //                          height: 30,
                                //           //                          child:  VerticalDivider(
                                //           //                              endIndent: 2.0,
                                //           //                              indent: 0.2,
                                //           //                              color: Color(
                                //           //                                0xffD4D4D4,
                                //           //                              ),
                                //           //                           thickness: 2,
                                //           //                          )
                                //           //                         ),
                                //           //                         AppText(
                                //           //                           text: "Remove",
                                //           //                           textSize: 14.0,
                                //           //                           lineHeight: 1.5,
                                //           //                           fontWeight:
                                //           //                               FontWeight.w500,
                                //           //                         ),
                                //           //                       ],
                                //           //                     ),
                                //           //                   ),
                                //           //
                                //           //                 ],
                                //           //               ),
                                //           //             );
                                //           //           },
                                //           //         ),
                                //           //       ),
                                //           // );
                                //         },
                                //         child: Text(
                                //           "Done",
                                //           style: Theme.of(context)
                                //               .elevatedButtonTheme
                                //               .style
                                //               ?.textStyle
                                //               ?.resolve({}),
                                //         ),
                                //       ),
                                //     ),
                                //   ],
                                // ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Positioned(
                      //   bottom: 0,
                      //   left: 0,
                      //   right: 0,
                      //   child: Container(
                      //     width: double.infinity,
                      //     height: MediaQuery.of(context).size.height / 2.2,
                      //     decoration: BoxDecoration(
                      //       color: Theme.of(context).colorScheme.secondaryContainer,
                      //     ),
                      //
                      //     child: Padding(
                      //       padding: EdgeInsets.only(left: 20, right: 20),
                      //       child: Column(
                      //         mainAxisSize: MainAxisSize.min,
                      //         crossAxisAlignment: CrossAxisAlignment.start,
                      //         children: [
                      //           commonVerticalSpace(0.02),
                      //           AppText(
                      //             text:
                      //             "Showing listings within ${controller.sliderValue.toInt()}km of",
                      //             textSize: 18.0,
                      //             lineHeight: 1.6,
                      //             maxlines: 3,
                      //             textAlign: TextAlign.left,
                      //             style: AppTextStyle.medium,
                      //           ),
                      //           AppText(
                      //             text: controller.address,
                      //             textSize: 18.0,
                      //             lineHeight: 1.6,
                      //             maxlines: 3,
                      //             textAlign: TextAlign.left,
                      //             style: AppTextStyle.medium,
                      //           ),
                      //           commonVerticalSpace(0.01),
                      //
                      //           FormDropDown(
                      //             selectedItem: (val) {
                      //               WidgetsBinding.instance.addPostFrameCallback((
                      //                   _,
                      //                   ) {
                      //                 controller.setValuePropertyType(val);
                      //               });
                      //             },
                      //             multiOption:
                      //             propertyType.map((data) {
                      //               return DropdownMenuItem<String>(
                      //                 value: data,
                      //                 child: Padding(
                      //                   padding: const EdgeInsets.only(
                      //                     left: 10,
                      //                   ),
                      //                   child: AppText(
                      //                     text: data,
                      //                     overflow: TextOverflow.ellipsis,
                      //
                      //                     style: AppTextStyle.medium,
                      //                     textSize: 15.0,
                      //                     maxlines: 1,
                      //                   ),
                      //                 ),
                      //               );
                      //             }).toList(),
                      //             selectValue:
                      //             controller.propertyType == "null"
                      //                 ? ""
                      //                 : controller.propertyType,
                      //
                      //             decorationBox: BoxDecoration(
                      //               color:
                      //               Theme.of(
                      //                 context,
                      //               ).colorScheme.primaryContainer,
                      //               borderRadius: BorderRadius.circular(5),
                      //             ),
                      //
                      //             title: 'Property Type',
                      //           ),
                      //           commonVerticalSpace(0.01),
                      //           controller.address == ""
                      //               ? SizedBox()
                      //               : displayAddress(context, controller),
                      //
                      //           commonVerticalSpace(0.03),
                      //           Padding(
                      //             padding: const EdgeInsets.only(
                      //               left: 10,
                      //               right: 5,
                      //             ),
                      //             child: Row(
                      //               crossAxisAlignment: CrossAxisAlignment.center,
                      //               mainAxisAlignment:
                      //               MainAxisAlignment.spaceBetween,
                      //               children: [
                      //                 SizedBox(
                      //                   width:
                      //                   MediaQuery.of(context).size.width / 1.45,
                      //                   child: Slider(
                      //                     padding: EdgeInsets.zero,
                      //                     value:
                      //                     controller.sliderValue == 0
                      //                         ? 2
                      //                         : controller.sliderValue,
                      //                     min: 2,
                      //                     max: 100,
                      //                     onChanged: (double value) {
                      //                       context
                      //                           .read<GoogleMapComponentController>()
                      //                           .setSliderValue(value);
                      //                     },
                      //                     inactiveColor: Color(0xffDBDBDB),
                      //                     activeColor: Color(0xffE50914),
                      //                     thumbColor: Color(0xffE50914),
                      //                     label:
                      //                     "${controller.sliderValue.toInt()} Km",
                      //                   ),
                      //                 ),
                      //                 AppText(
                      //                   text:
                      //                   "${controller.sliderValue.toInt()} Km",
                      //                   textSize: 14.0,
                      //                 ),
                      //               ],
                      //             ),
                      //           ),
                      //           commonVerticalSpace(0.02),
                      //           SizedBox(
                      //             height: 45,
                      //
                      //             width: MediaQuery.of(context).size.width,
                      //             child: ElevatedButton(
                      //               onPressed: () {
                      //                 Navigator.pushNamed(
                      //                   context,
                      //                   setNeighborHoodRoute,
                      //                 ).then((value) {
                      //                   if (value != null && value is List) {
                      //                     List data = value as List;
                      //                     controller.setAddressofLocation(
                      //                       data[0],
                      //                       data[1],
                      //                       data[2],
                      //                     );
                      //                   }
                      //                 });
                      //
                      //                 // );
                      //                 // //
                      //                 //
                      //                 //
                      //                 // showDialog(
                      //                 //   context:
                      //                 //       navigatorGlobalKey.currentState!.context,
                      //                 //   builder:
                      //                 //       (_) => Dialog(
                      //                 //
                      //                 //         backgroundColor: Colors.transparent,
                      //                 //         child: StatefulBuilder(
                      //                 //           builder: (context, setState) {
                      //                 //             return Container(
                      //                 //               width: 200,
                      //                 //               padding: const EdgeInsets.all(10),
                      //                 //
                      //                 //               decoration: BoxDecoration(
                      //                 //                 color: AppColors.whiteColor,
                      //                 //                 borderRadius:
                      //                 //                     const BorderRadius.all(
                      //                 //                       Radius.circular(16),
                      //                 //                     ),
                      //                 //               ),
                      //                 //               child: Column(
                      //                 //                 mainAxisSize: MainAxisSize.min,
                      //                 //                 // mainAxisAlignment: MainAxisAlignment.spaceAround,
                      //                 //                 crossAxisAlignment:
                      //                 //                     CrossAxisAlignment.center,
                      //                 //                 children: [
                      //                 //                   commonVerticalSpace(0.01),
                      //                 //                   AppText(
                      //                 //                     text:
                      //                 //                         'Remove “Amber Trails?"',
                      //                 //                     textSize: 20.0,
                      //                 //                     style: AppTextStyle.medium,
                      //                 //                     lineHeight: 1.5,
                      //                 //                   ),
                      //                 //
                      //                 //                   Divider(
                      //                 //                     color: Color(0xffD4D4D4),
                      //                 //                   ),
                      //                 //                   IntrinsicHeight(
                      //                 //                     child: Row(
                      //                 //                       crossAxisAlignment:
                      //                 //                           CrossAxisAlignment
                      //                 //                               .start,
                      //                 //                       mainAxisAlignment:
                      //                 //                           MainAxisAlignment
                      //                 //                               .spaceEvenly,
                      //                 //                       children: [
                      //                 //                         AppText(
                      //                 //                           text: "Cancel",
                      //                 //                           textSize: 14.0,
                      //                 //                           color: Color(
                      //                 //                             0xff555555,
                      //                 //                           ),
                      //                 //                           lineHeight: 1.5,
                      //                 //                           fontWeight:
                      //                 //                               FontWeight.w400,
                      //                 //                         ),
                      //                 //
                      //                 //                        SizedBox(
                      //                 //                          height: 30,
                      //                 //                          child:  VerticalDivider(
                      //                 //                              endIndent: 2.0,
                      //                 //                              indent: 0.2,
                      //                 //                              color: Color(
                      //                 //                                0xffD4D4D4,
                      //                 //                              ),
                      //                 //                           thickness: 2,
                      //                 //                          )
                      //                 //                         ),
                      //                 //                         AppText(
                      //                 //                           text: "Remove",
                      //                 //                           textSize: 14.0,
                      //                 //                           lineHeight: 1.5,
                      //                 //                           fontWeight:
                      //                 //                               FontWeight.w500,
                      //                 //                         ),
                      //                 //                       ],
                      //                 //                     ),
                      //                 //                   ),
                      //                 //
                      //                 //                 ],
                      //                 //               ),
                      //                 //             );
                      //                 //           },
                      //                 //         ),
                      //                 //       ),
                      //                 // );
                      //               },
                      //               child: Text(
                      //                 controller.address == ""? "Add Neighborhood":"Change Neighborhood",
                      //                 style: Theme.of(context)
                      //                     .elevatedButtonTheme
                      //                     .style
                      //                     ?.textStyle
                      //                     ?.resolve({}),
                      //               ),
                      //             ),
                      //           ),
                      //           //
                      //           // Row(
                      //           //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      //           //   children: [
                      //           //     SizedBox(
                      //           //       height: 45,
                      //           //
                      //           //       width:
                      //           //           MediaQuery.of(context).size.width * 0.55,
                      //           //       child: ElevatedButton(
                      //           //         onPressed: () {
                      //           //           Navigator.pushNamed(
                      //           //             context,
                      //           //             setNeighborHoodRoute,
                      //           //           ).then((value) {
                      //           //             if (value != null && value is List) {
                      //           //               List data = value as List;
                      //           //               controller.setAddressofLocation(
                      //           //                 data[0],
                      //           //                 data[1],
                      //           //                 data[2],
                      //           //               );
                      //           //             }
                      //           //           });
                      //           //
                      //           //           // );
                      //           //           // //
                      //           //           //
                      //           //           //
                      //           //           // showDialog(
                      //           //           //   context:
                      //           //           //       navigatorGlobalKey.currentState!.context,
                      //           //           //   builder:
                      //           //           //       (_) => Dialog(
                      //           //           //
                      //           //           //         backgroundColor: Colors.transparent,
                      //           //           //         child: StatefulBuilder(
                      //           //           //           builder: (context, setState) {
                      //           //           //             return Container(
                      //           //           //               width: 200,
                      //           //           //               padding: const EdgeInsets.all(10),
                      //           //           //
                      //           //           //               decoration: BoxDecoration(
                      //           //           //                 color: AppColors.whiteColor,
                      //           //           //                 borderRadius:
                      //           //           //                     const BorderRadius.all(
                      //           //           //                       Radius.circular(16),
                      //           //           //                     ),
                      //           //           //               ),
                      //           //           //               child: Column(
                      //           //           //                 mainAxisSize: MainAxisSize.min,
                      //           //           //                 // mainAxisAlignment: MainAxisAlignment.spaceAround,
                      //           //           //                 crossAxisAlignment:
                      //           //           //                     CrossAxisAlignment.center,
                      //           //           //                 children: [
                      //           //           //                   commonVerticalSpace(0.01),
                      //           //           //                   AppText(
                      //           //           //                     text:
                      //           //           //                         'Remove “Amber Trails?"',
                      //           //           //                     textSize: 20.0,
                      //           //           //                     style: AppTextStyle.medium,
                      //           //           //                     lineHeight: 1.5,
                      //           //           //                   ),
                      //           //           //
                      //           //           //                   Divider(
                      //           //           //                     color: Color(0xffD4D4D4),
                      //           //           //                   ),
                      //           //           //                   IntrinsicHeight(
                      //           //           //                     child: Row(
                      //           //           //                       crossAxisAlignment:
                      //           //           //                           CrossAxisAlignment
                      //           //           //                               .start,
                      //           //           //                       mainAxisAlignment:
                      //           //           //                           MainAxisAlignment
                      //           //           //                               .spaceEvenly,
                      //           //           //                       children: [
                      //           //           //                         AppText(
                      //           //           //                           text: "Cancel",
                      //           //           //                           textSize: 14.0,
                      //           //           //                           color: Color(
                      //           //           //                             0xff555555,
                      //           //           //                           ),
                      //           //           //                           lineHeight: 1.5,
                      //           //           //                           fontWeight:
                      //           //           //                               FontWeight.w400,
                      //           //           //                         ),
                      //           //           //
                      //           //           //                        SizedBox(
                      //           //           //                          height: 30,
                      //           //           //                          child:  VerticalDivider(
                      //           //           //                              endIndent: 2.0,
                      //           //           //                              indent: 0.2,
                      //           //           //                              color: Color(
                      //           //           //                                0xffD4D4D4,
                      //           //           //                              ),
                      //           //           //                           thickness: 2,
                      //           //           //                          )
                      //           //           //                         ),
                      //           //           //                         AppText(
                      //           //           //                           text: "Remove",
                      //           //           //                           textSize: 14.0,
                      //           //           //                           lineHeight: 1.5,
                      //           //           //                           fontWeight:
                      //           //           //                               FontWeight.w500,
                      //           //           //                         ),
                      //           //           //                       ],
                      //           //           //                     ),
                      //           //           //                   ),
                      //           //           //
                      //           //           //                 ],
                      //           //           //               ),
                      //           //           //             );
                      //           //           //           },
                      //           //           //         ),
                      //           //           //       ),
                      //           //           // );
                      //           //         },
                      //           //         child: Text(
                      //           //           "Add Neighborhood",
                      //           //           style: Theme.of(context)
                      //           //               .elevatedButtonTheme
                      //           //               .style
                      //           //               ?.textStyle
                      //           //               ?.resolve({}),
                      //           //         ),
                      //           //       ),
                      //           //     ),
                      //           //     // GestureDetector(
                      //           //     //   onTap: () {
                      //           //     //     Navigator.pushNamed(
                      //           //     //       context,
                      //           //     //       setNeighborHoodRoute,
                      //           //     //     ).then((value) {
                      //           //     //       if (value != null && value is List) {
                      //           //     //         List data = value as List;
                      //           //     //         controller.setAddressofLocation(
                      //           //     //           data[0],
                      //           //     //           data[1],
                      //           //     //           data[2],
                      //           //     //         );
                      //           //     //       }
                      //           //     //     });
                      //           //     //   },
                      //           //     //   child: Container(
                      //           //     //     height: 50,
                      //           //     //
                      //           //     //       width: MediaQuery.of(context).size.width * 0.4,
                      //           //     //     padding: EdgeInsets.all(12),
                      //           //     //     decoration: BoxDecoration(
                      //           //     //       borderRadius: BorderRadius.circular(6),
                      //           //     //       color:
                      //           //     //       Theme.of(
                      //           //     //         context,
                      //           //     //       ).elevatedButtonTheme.c,
                      //           //     //     ),
                      //           //     //     child: Center(
                      //           //     //       child: AppText(
                      //           //     //         text: "Add Neighborhood",
                      //           //     //         textSize: 14.0,
                      //           //     //       ),
                      //           //     //     ),
                      //           //     //   ),
                      //           //     // ),
                      //           //     SizedBox(
                      //           //       height: 45,
                      //           //
                      //           //       width:
                      //           //           MediaQuery.of(context).size.width * 0.3,
                      //           //       child: ElevatedButton(
                      //           //         onPressed: () {
                      //           //           PrefUtils().saveSelectedPlace(
                      //           //             SelectedPlace(
                      //           //               description: controller.address,
                      //           //               placeId:
                      //           //                   controller.sliderValue
                      //           //                       .toInt()
                      //           //                       .toString(),
                      //           //               lng:
                      //           //                   controller
                      //           //                       .currentPosition
                      //           //                       .longitude,
                      //           //               lat:
                      //           //                   controller
                      //           //                       .currentPosition
                      //           //                       .latitude,
                      //           //               propertyType: controller.propertyType,
                      //           //             ),
                      //           //           );
                      //           //           Navigator.pop(context);
                      //           //
                      //           //           // );
                      //           //           // //
                      //           //           //
                      //           //           //
                      //           //           // showDialog(
                      //           //           //   context:
                      //           //           //       navigatorGlobalKey.currentState!.context,
                      //           //           //   builder:
                      //           //           //       (_) => Dialog(
                      //           //           //
                      //           //           //         backgroundColor: Colors.transparent,
                      //           //           //         child: StatefulBuilder(
                      //           //           //           builder: (context, setState) {
                      //           //           //             return Container(
                      //           //           //               width: 200,
                      //           //           //               padding: const EdgeInsets.all(10),
                      //           //           //
                      //           //           //               decoration: BoxDecoration(
                      //           //           //                 color: AppColors.whiteColor,
                      //           //           //                 borderRadius:
                      //           //           //                     const BorderRadius.all(
                      //           //           //                       Radius.circular(16),
                      //           //           //                     ),
                      //           //           //               ),
                      //           //           //               child: Column(
                      //           //           //                 mainAxisSize: MainAxisSize.min,
                      //           //           //                 // mainAxisAlignment: MainAxisAlignment.spaceAround,
                      //           //           //                 crossAxisAlignment:
                      //           //           //                     CrossAxisAlignment.center,
                      //           //           //                 children: [
                      //           //           //                   commonVerticalSpace(0.01),
                      //           //           //                   AppText(
                      //           //           //                     text:
                      //           //           //                         'Remove “Amber Trails?"',
                      //           //           //                     textSize: 20.0,
                      //           //           //                     style: AppTextStyle.medium,
                      //           //           //                     lineHeight: 1.5,
                      //           //           //                   ),
                      //           //           //
                      //           //           //                   Divider(
                      //           //           //                     color: Color(0xffD4D4D4),
                      //           //           //                   ),
                      //           //           //                   IntrinsicHeight(
                      //           //           //                     child: Row(
                      //           //           //                       crossAxisAlignment:
                      //           //           //                           CrossAxisAlignment
                      //           //           //                               .start,
                      //           //           //                       mainAxisAlignment:
                      //           //           //                           MainAxisAlignment
                      //           //           //                               .spaceEvenly,
                      //           //           //                       children: [
                      //           //           //                         AppText(
                      //           //           //                           text: "Cancel",
                      //           //           //                           textSize: 14.0,
                      //           //           //                           color: Color(
                      //           //           //                             0xff555555,
                      //           //           //                           ),
                      //           //           //                           lineHeight: 1.5,
                      //           //           //                           fontWeight:
                      //           //           //                               FontWeight.w400,
                      //           //           //                         ),
                      //           //           //
                      //           //           //                        SizedBox(
                      //           //           //                          height: 30,
                      //           //           //                          child:  VerticalDivider(
                      //           //           //                              endIndent: 2.0,
                      //           //           //                              indent: 0.2,
                      //           //           //                              color: Color(
                      //           //           //                                0xffD4D4D4,
                      //           //           //                              ),
                      //           //           //                           thickness: 2,
                      //           //           //                          )
                      //           //           //                         ),
                      //           //           //                         AppText(
                      //           //           //                           text: "Remove",
                      //           //           //                           textSize: 14.0,
                      //           //           //                           lineHeight: 1.5,
                      //           //           //                           fontWeight:
                      //           //           //                               FontWeight.w500,
                      //           //           //                         ),
                      //           //           //                       ],
                      //           //           //                     ),
                      //           //           //                   ),
                      //           //           //
                      //           //           //                 ],
                      //           //           //               ),
                      //           //           //             );
                      //           //           //           },
                      //           //           //         ),
                      //           //           //       ),
                      //           //           // );
                      //           //         },
                      //           //         child: Text(
                      //           //           "Done",
                      //           //           style: Theme.of(context)
                      //           //               .elevatedButtonTheme
                      //           //               .style
                      //           //               ?.textStyle
                      //           //               ?.resolve({}),
                      //           //         ),
                      //           //       ),
                      //           //     ),
                      //           //   ],
                      //           // ),
                      //         ],
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

Container displayAddress(
  BuildContext context,
  GoogleMapComponentController controller,
) {
  return Container(
    height: 45,
    width: MediaQuery.of(context).size.width,
    padding: EdgeInsets.only(left: 10, right: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      color: Theme.of(context).colorScheme.primaryContainer,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).textTheme.titleMedium!.color,
          ),
        ),
        commonHorizontalSpace(0.02),
        Expanded(
          child: AppText(
            text: controller.address,
            style: AppTextStyle.medium,
            textSize: 15.0,
            maxlines: 1,
          ),
        ),
        InkWell(
          onTap: () {
            DialogUtils.showMessageDialog(
              onCancelTap: () {
                Navigator.pop(context);
              },
              onDoneTap: () {
                controller.addressClear();
                Navigator.pop(context);
              },
              title:
                  'Remove “${PrefUtils().getLocationPerson()!.description ?? ""}"',
              cancelButtonName: "Cancel",
              submitButtonName: "Remove",
            );
          },
          child: Icon(Icons.clear, size: 20),
        ),
      ],
    ),
  );
}
