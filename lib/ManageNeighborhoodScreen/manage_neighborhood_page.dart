import '../../AppUtils/app_style.dart';

import '../../AppUtils/app_export_file.dart';

import '../CommonWidget/common_form_dropDown.dart';
import '../CommonWidget/common_typeAhead_field_widget.dart';
import '../Model/location_model_response.dart';

class ManageNeighborhoodPage extends StatelessWidget {
  const ManageNeighborhoodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      appBar: customAppBarBoxDecoration(
        appBarChild: AppBar(
          leadingWidth: 0.0,
          titleSpacing: 0.0,
          automaticallyImplyLeading: false,
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              commonHorizontalSpace(0.02),

              // Left button
              iconArrowButton(context, () => Navigator.pop(context)),

              // Equal spacing on both sides for centering
              Spacer(),

              // Title - now truly centered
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
          //   Padding(
          //     padding: const EdgeInsets.only(top: 5),
          //     child: SizedBox(
          //       height: 35,
          //
          //       child: Consumer<NeighborhoodProvider>(
          //         builder:
          //             (context, controller, child) => GestureDetector(
          //               onTap: () {
          //                 controller.address == ""
          //                     ? PrefUtils().saveSelectedPlace(
          //                       SelectedPlace(
          //                         description: "",
          //                         placeId:
          //                             controller.sliderValue.toInt().toString(),
          //                         lng: 0.0,
          //                         lat: 0.0,
          //                         propertyType: controller.propertyType,
          //                       ),
          //                     )
          //                     : PrefUtils().saveSelectedPlace(
          //                       SelectedPlace(
          //                         description: controller.address,
          //                         placeId:
          //                             controller.sliderValue.toInt().toString(),
          //                         lng:
          //                             controller.currentPosition?.longitude ??
          //                             0.0,
          //                         lat:
          //                             controller.currentPosition!.latitude ??
          //                             0.0,
          //                         propertyType: controller.propertyType,
          //                       ),
          //                     );
          //                 Navigator.pop(context, "ok");
          //               },
          //               child: AppText(
          //                 text: "Done",
          //                 textSize: 16.0,
          //                 lineHeight: 1.5,
          //                 style: AppTextStyle.medium,
          //               ),
          //             ),
          //       ),
          //     ),
          //   ),
          //
          //   SizedBox(width: 20),
          // ],
        ),
      ),

      // customAppBarCallBack(title: "Manage Neighborhood"),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 12, right: 12, top: 8),
            child: Consumer<NeighborhoodProvider>(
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
              },
            ),
          ),
          commonVerticalSpace(0.01),
          Expanded(
            child: Consumer<NeighborhoodProvider>(
              builder:
                  (context, controller, child) => Stack(
                    children: [
                      controller.isLoading
                          ? SizedBox()
                          : SizedBox(
                            height: MediaQuery.of(context).size.height / 2,
                            child: AppleMap(
                              onMapCreated: controller.setMapController,
                              initialCameraPosition: CameraPosition(
                                target: controller.currentPosition!,
                              ),
                              annotations: controller.markers,
                              circles: Set<Circle>.of(
                                controller.circles.values,
                              ),

                              onTap: (LatLng latLng) {
                                // controller.updatePosition(latLng);
                                //   _currentPosition = latLng;
                                //   _updateMarkerAndCircle(latLng);
                                // });
                                // mapController.moveCamera(CameraUpdate.newLatLng(latLng));
                              },
                            ),
                          ),

                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height / 3.2,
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
                              top: 5,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                commonVerticalSpace(0.004),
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
                                  onclick: ()
                                  {
                                    controller.setValuePropertyType("");
                                  },
                                  iconData: controller.propertyType == ""||controller.propertyType == "null"?null: Icons.close,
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

                                commonVerticalSpace(0.02),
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
                                            context
                                                .read<NeighborhoodProvider>()
                                                .setSliderValue(value);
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
                                       controller. searchTextController.text ==""?
                                        PrefUtils().saveSelectedPlace(
                                          SelectedPlace(
                                            description:

                                                "",
                                            placeId:
                                            controller.sliderValue.toInt()
                                                .toString() ??
                                                "",
                                            lng:

                                                0.0,
                                            lat:

                                                0.0,
                                            propertyType:
                                            controller.propertyType ??
                                                "",
                                          ),
                                        ):
                                        PrefUtils().saveSelectedPlace(
                                          SelectedPlace(
                                            description:
                                                controller
                                                    .selectedPlace
                                                    ?.description ??
                                                "",
                                            placeId:
                                                controller.sliderValue.toInt()
                                                    .toString() ??
                                                "",
                                            lng:
                                                controller.selectedPlace?.lng ??
                                                0.0,
                                            lat:
                                                controller.selectedPlace?.lat ??
                                                0.0,
                                            propertyType:
                                                controller.propertyType ??
                                                "",
                                          ),
                                        );
                                        Navigator.pop(context, "ok");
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
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

Container displayAddress(BuildContext context, NeighborhoodProvider controller) {
  return Container(
    height: AppStyle.heightButton,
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
