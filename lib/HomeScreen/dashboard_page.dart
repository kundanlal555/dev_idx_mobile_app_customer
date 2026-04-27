import 'package:bottom_sheet/bottom_sheet.dart';
import '../../AppUtils/app_style.dart';

import '../AppUtils/app_export_file.dart';
import '../ItemScreen/building_item.dart';
import '../ItemScreen/share_member_bottom_sheet.dart';
import '../ShinnerLoader/building_loading_item.dart';
import '../property_tour_web_view.dart';
import '../notification_helper.dart';
import 'Controller/share_member_controller.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashBoardController? _dboardController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _dboardController = context.read<DashBoardController>();
    _dboardController!.setScrollListener();
    // appLinks.uriLinkStream.listen((uri) {
    //   'Received URI: $uri');
    //   if (uri != null) {
    //     // Handle the incoming URI
    //     'Received URI: $uri');
    //     // Example: parse parameters and navigate accordingly
    //     final queryParams = uri.queryParameters;
    //     final type = queryParams['type'];
    //     final token = queryParams["token"];
    //
    //     final propertyId = queryParams['propertyId'];
    //     if (type == 'share_property' && propertyId != null) {
    //       // Navigate or update UI with propertyId
    //     } else {
    //       https://idx.asteron.tech/invite?type=invite_user&companyId=1
    //       Navigator.pushNamed(
    //         context,
    //         signupRoute,
    //         arguments: {
    //           "token":token
    //         },
    //       );
    //
    //
    //     }
    //   }
    // });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Display dialog after UI has rerendered
      _dboardController!.initCall();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Call your refresh method here, for example:
            await context.read<DashBoardController>().propertyDetail(true);
          },
          child: Consumer<DashBoardController>(
            builder:
                (context, dashBoardController, child) => CustomScrollView(
                  controller: _dboardController!.scrollController,
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 50.0,
                      floating: true,
                      backgroundColor:
                          Theme.of(context).scaffoldBackgroundColor,
                      titleSpacing: 10.0,

                      automaticallyImplyLeading: true,
                      actionsPadding: EdgeInsets.only(left: 10, right: 10),
                      title: Consumer<DashBoardController>(
                        builder:
                            (context, dashBoardController, child) => InkWell(
                              onTap:
                                  () => Navigator.pushNamed(
                                    context,
                                    manageNeighborhoodRoute,
                                  ).then((value) {
                                    if (value != null) {

                                      dashBoardController
                                          .initializeLocationAndProperty();
                                    }
                                  }),
                              child: Row(
                                children: [
                                  Flexible(
                                    // ✅ Takes available space
                                    child: Text(
                                      dashBoardController.address,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: fontfamily,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    // ✅ Fixed size for pill
                                    child: Container(
                                      padding: const EdgeInsets.only(
                                        left: 10,
                                        right: 5,
                                        top: 6,
                                        bottom: 6,
                                      ),
                                      // const EdgeInsets.symmetric(
                                      //   horizontal: 12,
                                      //   vertical: 6,
                                      //
                                      // ),
                                      decoration: BoxDecoration(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.onTertiaryContainer,
                                        borderRadius: BorderRadius.circular(
                                          AppStyle.borderRadiusButton,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "${dashBoardController.radius == "" ? 0 : dashBoardController.radius} km",
                                            style: TextStyle(
                                              fontSize: 13.0,
                                              fontFamily: fontfamily,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .secondaryContainer,
                                            ),
                                          ),

                                          Icon(
                                            Icons.keyboard_arrow_down_outlined,
                                            size: 18,
                                            color:
                                                Theme.of(context)
                                                    .colorScheme
                                                    .secondaryContainer,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ),
                      actions: [
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                favouriteItemRoute,
                              ).then((value) {
                                _dboardController!.setRefreshFavourite();
                              });
                            },
                            child: SvgPicture.asset(
                              AssetsImage.likedOutlinedSvgIcon,
                              height: 20.0,
                              width: 20.0,
                              allowDrawingOutsideViewBox: true,
                              color: Theme.of(context).iconTheme.color,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return Consumer<DashBoardController>(
                            builder: (context, controller, child) {
                              // Fixed: Always check state FIRST, before index logic
                              if (controller.loading) {
                                return BuildingLoadingItem(); // All 20 items show loader
                              }
                              if (controller.propertyList.isEmpty) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    commonVerticalSpace(0.4),
                                    Center(
                                      child: const AppText(
                                        // Use const for perf
                                        text: "No Record Found",
                                        style: AppTextStyle.medium,
                                        textSize: 20.0,
                                      ),
                                    ),
                                  ],
                                );
                              }

                              // Pagination loader
                              final totalCount =
                                  controller.propertyList.length +
                                  (controller.pagination ? 1 : 0);
                              if (index >= totalCount) {
                                return const SizedBox.shrink();
                              }

                              if (index == controller.propertyList.length &&
                                  controller.pagination) {
                                return BuildingLoadingItem();
                              }

                              final property = controller.propertyList[index];
                              return Column(
                                children: [


                                  controller
                                      .propertyList[index].address=="No Address"?SizedBox():  BuildingItem(
                                    onCLickShare: () {
                                      _showBottomSheet(
                                        context,
                                        controller
                                            .propertyList[index]
                                            .mlmNumber,
                                        controller.propertyList[index].id,
                                      );
                                    },
                                    status:
                                        controller
                                            .propertyList[index]
                                            .standardStatus ??
                                        "",
                                    propertyType: property.propertyType ?? "",
                                    buildingPrice: "\$${property.price ?? ""}",
                                    numberOfBathRoom: property.baths ?? 0,
                                    numberOfBedRoom: property.beds ?? 0,
                                    numberOfArea:
                                        // "${property.sqft ?? ""} "
                                        property.squareFootageMin == null
                                            ? "sqft"
                                            : "${property.squareFootageMin} sqft",
                                    index: index,
                                    address1: "${property.address} ",
                                    address2: "",
                                    postTime:
                                        calculateDaysBetween(
                                          property.listedDate ?? DateTime.now(),
                                        ).toString(),
                                    buildingMedia: property.imageMedia ?? [],
                                    onCLick: () {
                                      Navigator.pushNamed(
                                        context,
                                        dashboardItemDetailRoute,
                                        arguments: {
                                          "propertyType": property.propertyType,
                                          "buildingPrice": property.price,
                                          "numberOfBathRoom": property.baths,
                                          "numberOfBedRoom": property.beds,
                                          "numberOfArea":
                                              property.squareFootageMin == null
                                                  ? "sqft"
                                                  : "${property.squareFootageMin}"
                                                      " sqft",
                                          "index": index,
                                          "address": property.address,
                                          "postTime":
                                              calculateDaysBetween(
                                                property.listedDate ??
                                                    DateTime.now(),
                                              ).toString(),
                                          "threeViewMedia":
                                          property.threeViewMedia??[],
                                          "videoMedia":
                                          property.videoMedia??[],
                                          "buildingMedia":
                                           property.imageMedia,
                                          "isLike": property.like,
                                          "propertyId": property.id.toString(),
                                          "description": property.description,
                                          "propertyList": property,
                                          "mls": property.mlmNumber,
                                          "status":
                                              controller
                                                  .propertyList[index]
                                                  .standardStatus,
                                        },
                                      ).then((result) {
                                        _dboardController!
                                            .setRefreshFavourite();
                                      });
                                    },
                                    isLike: property.like ?? false,
                                    onCLickLike: () {
                                      dashBoardController.setLikeAPI(
                                        property.id.toString() ?? "",
                                        index,
                                      );
                                    },
                                  ),
                                  if (index < totalCount - 1)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Divider(height: 0.2),
                                    ),
                                ],
                              );
                            },
                          );
                        },
                        childCount:
                            dashBoardController.loading
                                ? 20
                                : (dashBoardController.propertyList.isEmpty
                                    ? 1 // CRITICAL: Show 1 item for empty state
                                    : dashBoardController.propertyList.length +
                                        (dashBoardController.pagination
                                            ? 1
                                            : 0)),
                      ),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context, String? mlmNumber, int? id) {
    showFlexibleBottomSheet(
      minHeight: 0,
      initHeight: 0.7,
      maxHeight: 0.9,
      context: context,
      anchors: [0, 0.7, 0.9],
      isSafeArea: true,
      builder: (context, scrollController, bottomSheetOffset) {
        return ChangeNotifierProvider(
          create: (_) => ShareMemberController(mlmNumber ?? "", id ?? 0),
          child: ShareMemberBottomSheet(
            scrollController: scrollController,
            bottomSheetOffset: bottomSheetOffset,
          ),
        );
      },
    );
  }
}
