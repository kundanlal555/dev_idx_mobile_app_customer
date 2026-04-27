import 'dart:io';


import '../AppUtils/app_export_file.dart';
import '../AppUtils/debouncer.dart';
import '../CommonWidget/common_typeAhead_field_widget.dart';
import '../Model/location_model_response.dart';
import 'component/apple_map_component.dart';
import 'component/google_map_component.dart';

class SetNeighborhoodPage extends StatefulWidget {
  const SetNeighborhoodPage({super.key});

  @override
  State<SetNeighborhoodPage> createState() => _SetNeighborhoodPageState();
}

class _SetNeighborhoodPageState extends State<SetNeighborhoodPage> {
  final Debouncer _debouncer = Debouncer();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      appBar: customAppBarBoxDecoration(
        appBarChild: AppBar(
          elevation: 0,
          leadingWidth: 0.0,
          titleSpacing: 0.0,
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              commonHorizontalSpace(0.02),

              // Left button
              iconArrowButton(context, () => Navigator.pop(context)),

              // Equal spacing on both sides for centering
              Spacer(),

              AppText(
                text: "Set Your Neighborhood",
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
          //     padding: EdgeInsets.only(left: 8, right: 8, bottom: 10),
          //     child: TextButton(
          //       onPressed: () {},
          //       child: AppText(
          //         text: "Done",
          //
          //         style: AppTextStyle.regular,
          //         textSize: 16.0,
          //       ),
          //     ),
          //   ),
          // ],
        ),
      ),

      body: Column(
        children: [
          commonVerticalSpace(0.02),
          Padding(
            padding: EdgeInsets.only(left: 20, right: 20),
            child: AppText(
              text:
                  "Your location is used to find nearby listings.It is not shown to others.",
              lineHeight: 1.6,
              color:
                  Theme.of(context).scaffoldBackgroundColor ==
                          AppColors.whiteColor
                      ? AppColors.charcoalGrayColor
                      : Color(0xff909090),
              textSize: 12.0,
              style: AppTextStyle.regular,
            ),
          ),
          commonVerticalSpace(0.02),

          Padding(
       padding:      EdgeInsets.only(left: 12, right: 12),
            child: Consumer<PlaceProvider>(
              builder: (context, controller, child) {
                return CommonTypeAheadField<LocationModelResponseDatum>(
                  onChanged: (value)
                  {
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
                    }
                    else
                      {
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
                                Provider.of<PlaceProvider>(
                                  context,
                                  listen: false,
                                ).setSelectedPlace(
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

          commonVerticalSpace(0.02),
          Expanded(
            child: Stack(
              children: [
                Platform.isIOS ? AppleMapComponent() : GoogleMapComponent(),

                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildActionButtons(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.55,
            height: 54,
            child: Consumer<PlaceProvider>(
              builder:
                  (context, controller, child) => ElevatedButton(
                    onPressed: () {

                      controller.selectedPlace!.description == ""
                          ? PrefUtils().saveSelectedPlace(
                            SelectedPlace(
                              description: "",
                              placeId:
                                  controller.sliderValue.toInt().toString(),
                              lng: 0.0,
                              lat: 0.0,
                              propertyType: controller.propertyType,
                            ),
                          )
                          : PrefUtils().saveSelectedPlace(
                            SelectedPlace(
                              description:
                                  controller.selectedPlace!.description,
                              placeId:
                                  controller.sliderValue.toInt().toString(),
                              lng: controller.selectedPlace!.lng ?? 0.0,
                              lat: controller.selectedPlace!.lat ?? 0.0,
                              propertyType: controller.propertyType,
                            ),
                          );

                      Navigator.pushNamedAndRemoveUntil(
                        navigatorGlobalKey.currentState!.context,
                        HomeRoute,
                        arguments: {"selectTable": "Home"},
                        (Route<dynamic> route) => false,
                      );

                      // printLog("key", "______________________");
                      // controller.selectedPlace!.description);
                      // Navigator.pop(context, [
                      //   controller.selectedPlace!.lat,
                      //   controller.selectedPlace!.lng,
                      //   controller.selectedPlace!.description,
                      // ]);
                    },
                    child: Text(
                      "Use this location",
                      style: Theme.of(
                        context,
                      ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                    ),
                  ),
            ),
          ),
          commonVerticalSpace(0.03),
        ],
      ),
    );
  }
}
