import 'package:bottom_sheet/bottom_sheet.dart';

import '../AppUtils/app_export_file.dart';
import '../HomeScreen/Controller/share_member_controller.dart';
import '../ItemScreen/building_item.dart';
import '../ItemScreen/share_member_bottom_sheet.dart';
import '../ShinnerLoader/building_loading_item.dart';
import 'Controller/full_map_building_controller.dart';

class BuildingPage extends StatefulWidget {
  const BuildingPage({super.key});

  @override
  State<BuildingPage> createState() => _BuildingPageState();
}

class _BuildingPageState extends State<BuildingPage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FullMapBuildingController>(
      builder:
          (context, controller, child) =>
              controller.loading
                  ? BuildingLoadingItem()
                  : controller.propertyList.isEmpty
                  ? Center(
                    child: AppText(
                      text: "No Record Found",
                      style: AppTextStyle.medium,
                      textSize: 20.0,
                    ),
                  )
                  : ListView.separated(
                    padding: EdgeInsets.zero,
                    controller: controller.scrollController,
                    itemCount:
                        controller.propertyList.length +
                        (controller.hasMore &&
                                controller.propertyList.isNotEmpty
                            ? 1
                            : 0),

                    itemBuilder: (context, index) {
                      if (index >= controller.propertyList.length)
                        return SizedBox.shrink();

                      return Column(
                        children: [
                          BuildingItem(
                            status:
                                controller.propertyList[index].standardStatus ??
                                "",
                            propertyType:
                                controller.propertyList[index].propertyType ??
                                "",
                            buildingPrice:
                                "\$${controller.propertyList[index].price ?? ""}",
                            numberOfBathRoom:
                                controller.propertyList[index].baths ?? 0,
                            numberOfBedRoom:
                                controller.propertyList[index].beds ?? 0,
                            numberOfArea:
                                // "${property.sqft ?? ""} "
                                controller
                                            .propertyList[index]
                                            .squareFootageMin ==
                                        null
                                    ? "sqft"
                                    : "${controller.propertyList[index].squareFootageMin} sqft",
                            index: index,
                            address1:
                                "${controller.propertyList[index].address} ",
                            address2: "",
                            postTime:
                                calculateDaysBetween(
                                  controller.propertyList[index].listedDate ??
                                      DateTime.now(),
                                ).toString(),
                            buildingMedia:
                                controller.propertyList[index].media ?? [],
                            onCLick: () {
                              Navigator.pushNamed(
                                context,
                                dashboardItemDetailRoute,
                                arguments: {
                                  "propertyType":
                                      controller
                                          .propertyList[index]
                                          .propertyType,
                                  "buildingPrice":
                                      controller.propertyList[index].price,
                                  "numberOfBathRoom":
                                      controller.propertyList[index].baths,
                                  "numberOfBedRoom":
                                      controller.propertyList[index].beds,
                                  "numberOfArea":
                                      controller
                                                  .propertyList[index]
                                                  .squareFootageMin ==
                                              null
                                          ? "sqft"
                                          : "${controller.propertyList[index].squareFootageMin}"
                                              " sqft",
                                  "index": index,
                                  "address":
                                      controller.propertyList[index].address,
                                  "postTime":
                                      calculateDaysBetween(
                                        controller
                                                .propertyList[index]
                                                .listedDate ??
                                            DateTime.now(),
                                      ).toString(),

                                  "isLike": controller.propertyList[index].like,
                                  "propertyId":
                                      controller.propertyList[index].id
                                          .toString(),
                                  "description":
                                      controller
                                          .propertyList[index]
                                          .description,
                                  "propertyList":
                                      controller.propertyList[index],
                                  "mls":
                                      controller.propertyList[index].mlmNumber,

                                  "status":
                                      controller
                                          .propertyList[index]
                                          .standardStatus,
                                  "threeViewMedia":
                                  controller
                                      .propertyList[index].threeViewMedia??[],
                                  "videoMedia":
                                  controller
                                      .propertyList[index].videoMedia??[],
                                  "buildingMedia":
                                  controller
                                      .propertyList[index].imageMedia,
                                },
                              ).then((result) {
                                // controller.setRefreshFavourite();
                              });
                            },
                            isLike:
                                controller.propertyList[index].like ?? false,
                            onCLickLike: () {
                              controller.setLikeAPI(
                                controller.propertyList[index].id.toString() ??
                                    "",
                                index,
                              );
                            },
                            onCLickShare: () {
                              _showBottomSheet(
                                context,
                                controller.propertyList[index].mlmNumber,
                                controller.propertyList[index].id,
                              );
                            },
                          ),
                          if (controller.hasMore &&
                              index == controller.propertyList.length - 1)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Divider(
                                height: 0.2,
                                thickness: 2.0,
                                color: Theme.of(context).dividerTheme.color,
                              ),
                            ),
                        ],
                      );
                    },
                    separatorBuilder:
                        (context, index) => Padding(
                          padding: EdgeInsets.only(right: 10, left: 10),
                          child: Divider(
                            height: 0.2,
                            thickness: 2.0,
                            color: Theme.of(context).dividerTheme.color,
                            //Color(0xffECECEC),
                          ),
                        ),
                  ),
    );
  }

  void _showBottomSheet(
    BuildContext context,
    String? mlmNumber,
    int? propertyId,
  ) {
    showFlexibleBottomSheet(
      minHeight: 0,
      initHeight: 0.7,
      maxHeight: 0.9,
      context: context,
      anchors: [0, 0.7, 0.9],
      isSafeArea: true,
      builder: (context, scrollController, bottomSheetOffset) {
        return ChangeNotifierProvider(
          create:
              (_) => ShareMemberController(mlmNumber ?? "", propertyId ?? 0),
          child: ShareMemberBottomSheet(
            scrollController: scrollController,
            bottomSheetOffset: bottomSheetOffset,
          ),
        );
      },
    );
  }
}
