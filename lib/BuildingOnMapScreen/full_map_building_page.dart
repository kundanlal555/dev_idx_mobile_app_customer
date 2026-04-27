

import 'package:idx_client_app/ShinnerLoader/building_loading_item.dart';

import '../AppUtils/app_export_file.dart';
import '../CommonWidget/common_typeAhead_field_widget.dart';
import '../Model/location_model_response.dart';
import 'Controller/full_map_building_controller.dart';

class FullMapBuildingPage extends StatelessWidget {
  const FullMapBuildingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(100.0),
        child: Consumer<FullMapBuildingController>(
          builder:
              (context, controller, child) => customAppBarBoxDecoration(
                appBarChild: Column(
                  children: [
                    AppBar(
                      title: CommonTypeAheadField<LocationModelResponseDatum>(
                        onChanged: (value)
                        {
                          controller.notifyListeners();
                       controller.setClearSearch(value);
                        },
                        hintText: 'Search location',
                        externalController: controller.searchTextController,
                        suggestionsController: controller.suggestionsController,
                        suggestionsCallback: (pattern) async {
                          if (pattern.isEmpty) {
                            return [];
                          }
                          // Call your API using pattern as query and return the list
                          return controller.getLocationSuggestions(pattern);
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

                                                  controller.callApi(  location.name ?? '', PrefUtils().getLocationPerson()?.placeId??"25",location.lat ?? 0.0, location.lng ?? 0.0,),
                                                  controller.searchTextController.text = location.name ?? '',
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
                        onItemSelected: (LocationModelResponseDatum value) {

                        },
                      ),
                      actions: [
                        controller.filter==null?SizedBox():     Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                filterBuildingRoute,

                                arguments: {
                                  "filter": controller.filter,
                                  "filterValue": controller.userFilter,
                                },
                              ).then((value) {
                                printLog("maxPrice", value.toString());
                                if (value != false) {
                                  final list = value as Map<String, dynamic>;
                                  list["maxPrice"];
                                  controller.setFilterValue(list);
                                }
                              });
                            },
                            child: CircleAvatar(
                              backgroundColor:
                                  Theme.of(context).scaffoldBackgroundColor !=
                                          AppColors.blackColor
                                      ? Theme.of(context).colorScheme.onPrimary
                                      : Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                              child: Image.asset(
                                AssetsImage.filterIcon,
                                color: Theme.of(context).iconTheme.color,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 10),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 20,
                        top: 5,
                        right: 20,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          controller.totalCount == 0
                              ? SizedBox()
                              : AppText(
                                text: "${controller.totalCount} Listing",
                                textSize: 18.0,
                                style: AppTextStyle.medium,
                              ),
                          Row(

                            mainAxisSize: MainAxisSize.min,  // ✅ Compact row
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  controller.setValueTab(1);
                                },
                                child:  Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color:     controller.selectTag == 1
                                        ? Theme.of(
                                      context,
                                    ).colorScheme.onPrimary
                                        :
                                    Theme.of(
                                      context,
                                    ).brightness!=Brightness.dark?

                                    Color(0xffF1F1F1)
                                    :Color(0xff242327),
                                    shape: BoxShape.circle
                                  ),
                                  child: Transform.scale(
                                    scale: 0.4,
                                    child: SvgPicture.asset(
                                      AssetsImage.menuSecondSvg,
                                      height: 14.0,
                                      width: 14.0,

                                      allowDrawingOutsideViewBox: true,
                                      color:
                                      controller.selectTag == 1
                                          ? Theme.of(context).iconTheme.color
                                          : AppColors.grayLightIconColor,
                                    ),
                                  ),
                                )


                              ,
                              ),
                              commonHorizontalSpace(0.01),
                              GestureDetector(
                                onTap: () {
                                  controller.setValueTab(2);
                                },
                                child:  Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                      color:     controller.selectTag == 2
                                          ? Theme.of(
                                        context,
                                      ).colorScheme.onPrimary
                                          :
                                      Theme.of(
                                        context,
                                      ).brightness!=Brightness.dark?

                                      Color(0xffF1F1F1)
                                          :Color(0xff242327),
                                      shape: BoxShape.circle
                                  ),
                                  child: Transform.scale(
                                    scale: 0.5,
                                    child: SvgPicture.asset(
                                      AssetsImage.menuOneSvg,
                                      height: 15.0,
                                      width: 15.0,

                                      allowDrawingOutsideViewBox: true,
                                      color:
                                      controller.selectTag == 2
                                          ? Theme.of(context).iconTheme.color
                                          : AppColors.grayLightIconColor,
                                    ),
                                  ),
                                )


                                ,
                              ),

                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ),
      ),

      body: Consumer<FullMapBuildingController>(
        builder:
            (context, controller, child) =>
                controller.loading
                    && controller.selectTag==1?


                Center(child: CircularProgressIndicator())
                    : Column(
                      children: [
                        controller.OpenPage(),
                      ],
                    ),
      ),

      floatingActionButton: Consumer<FullMapBuildingController>(
        builder:
            (context, controller, child) =>
                controller.selectTag == 1
                    ? SizedBox()
                    : GestureDetector(
                      onTap: () {
                        controller.setValueTab(1);
                      },
                      child: Container(
                        width: 123,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          color: AppColors.blackColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Icon(Icons.map, color: AppColors.whiteColor),
                            AppText(
                              text: "Maps",
                              style: AppTextStyle.medium,
                              textSize: 18.0,
                              color: AppColors.whiteColor,
                            ),
                          ],
                        ),
                      ),
                    ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class Location {
  final LatLng coordinates;
  final String name;

  Location(this.coordinates, this.name);
}
