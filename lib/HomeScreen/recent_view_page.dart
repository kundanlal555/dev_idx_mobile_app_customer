import 'package:cached_network_image/cached_network_image.dart';
import '../../ShinnerLoader/liked_loading_item.dart';

import '../AppUtils/app_export_file.dart';
import '../CommonWidget/common_svg_picture_widget.dart';
import '../ShinnerLoader/building_loading_item.dart';
import '../ShinnerLoader/shimmer_widget.dart';
import 'Controller/recently_controller.dart';

class RecentViewPage extends StatelessWidget {
  const RecentViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
      appBar: customAppBar(title: "Recently"),
      body: Consumer<RecentlyController>(
        builder: (context, controller, child) {
          // Fixed: Always check state FIRST, before index logic
          if (controller.loading) {
            return LikedLoadingItem(); // All 20 items show loader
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
          } else {
            return Padding(
              padding: EdgeInsets.all(8),
              child: ListView.builder(
                controller: controller.scrollController,
                itemCount:  controller.propertyList.length +
                    (controller.hasMore ? 1 : 0),
                itemBuilder: (context, i) {
                  // Load more trigger
                  if (i == controller.propertyList.length) {
                    controller.loadMore();
                    return Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.2),
                              spreadRadius: 2,
                              blurRadius: 2,
                              offset: Offset(0, 3), // changes position of shadow
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 160,
                              height: 150,
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: SvgPicture.asset(AssetsImage.buildingLoading,
                                fit: BoxFit.contain,),
                            ),
                            commonHorizontalSpace(0.03),
                            Expanded(
                              child: Container(
                                margin: EdgeInsets.only(right: 5),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    commonVerticalSpace(0.01),
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: ShimmerWidget.rectangular(
                                        height: 25,
                                        width: MediaQuery.of(context).size.width / 7.2,
                                      ),
                                    ),
                                    commonVerticalSpace(0.01),
                                    // InkWell(
                                    //   onTap: () {
                                    //     favouriteController.setLikeAPI(
                                    //       favouriteController
                                    //           .favouriteList[index]
                                    //           .id ??
                                    //           "",
                                    //       index,
                                    //     );
                                    //   },
                                    //   child: Align(
                                    //     alignment: Alignment.topRight,
                                    //     child:
                                    //     favouriteController
                                    //         .favouriteList[index]
                                    //         .like ==
                                    //         true
                                    //         ? SvgPicture.asset(
                                    //       AssetsImage
                                    //           .likedSvgIcon,
                                    //       height: 20.0,
                                    //       width: 20.0,
                                    //       color:
                                    //       favouriteController
                                    //           .favouriteList[index]
                                    //           .like ==
                                    //           true
                                    //           ? AppColors
                                    //           .redColor
                                    //           : null,
                                    //       // color:
                                    //       //     Theme.of(context).iconTheme.color,
                                    //       allowDrawingOutsideViewBox:
                                    //       true,
                                    //     )
                                    //         : SvgPicture.asset(
                                    //       AssetsImage
                                    //           .likedOutlinedSvgIcon,
                                    //       height: 20.0,
                                    //       width: 20.0,
                                    //       allowDrawingOutsideViewBox:
                                    //       true,
                                    //       color:
                                    //       Theme.of(
                                    //         context,
                                    //       ).iconTheme.color,
                                    //     ),
                                    //   ),
                                    // ),
                                    ShimmerWidget.rectangular(
                                      height: 20,
                                      width: MediaQuery.of(context).size.width / 2.2,
                                    ),
                                    commonVerticalSpace(0.01),

                                    Row(
                                      children: [
                                        ShimmerWidget.rectangular(
                                          height: 30,
                                          width: MediaQuery.of(context).size.width / 7.2,
                                        ),
                                        commonHorizontalSpace(0.02),
                                        ShimmerWidget.rectangular(
                                          height: 30,
                                          width: MediaQuery.of(context).size.width / 7.2,
                                        ),
                                        commonHorizontalSpace(0.02),
                                        ShimmerWidget.rectangular(
                                          height: 30,
                                          width: MediaQuery.of(context).size.width / 7.2,
                                        ),
                                      ],
                                    ),
                                    commonVerticalSpace(0.01),
                                    ShimmerWidget.rectangular(
                                      height: 20,
                                      width: MediaQuery.of(context).size.width / 2.2,
                                    ),
                                    commonVerticalSpace(0.02),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return GestureDetector(
                    onTap:
                        () => {
                          Navigator.pushNamed(
                            context,
                            dashboardItemDetailRoute,
                            arguments: {
                              "propertyType":
                                  controller.propertyList[i].propertyType,
                              "buildingPrice": controller.propertyList[i].price,
                              "numberOfBathRoom":
                                  controller.propertyList[i].baths,
                              "numberOfBedRoom":
                                  controller.propertyList[i].beds,
                              "numberOfArea":
                                  controller.propertyList[i].squareFootageMin ==
                                          null
                                      ? "sqft"
                                      : "${controller.propertyList[i].squareFootageMin}"
                                          " sqft",
                              "index": i,
                              "address": controller.propertyList[i].address,
                              "postTime":
                                  calculateDaysBetween(
                                    controller.propertyList[i].listedDate ??
                                        DateTime.now(),
                                  ).toString(),

                              "isLike": controller.propertyList[i].like,
                              "propertyId":
                                  controller.propertyList[i].id.toString(),
                              "description":
                                  controller.propertyList[i].description,
                              "propertyList": controller.propertyList[i],
                              "mls":
                                   controller.propertyList[i].mlmNumber
                                      ,
                              "status":    controller
                                  .propertyList[i]
                                  .standardStatus,
                              "threeViewMedia":
                              controller.propertyList[i].threeViewMedia??[],
                              "videoMedia":
                              controller.propertyList[i].videoMedia??[],
                              "buildingMedia":
                              controller.propertyList[i].imageMedia,
                            },
                          ).then((value) {
                            if (value != null) {
                              controller.propertyFavourite(refresh: false);
                            }
                          }),
                        },
                    child: Container(
                      margin: EdgeInsets.all(5),
                      padding: EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        boxShadow: [
                          BoxShadow(
                            offset: Offset(0, 4),
                            blurRadius: 4,
                            color: Color(0xff000000).withAlpha(40),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(5),
                      ),

                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,

                        children: [
                          Container(
                            width: 130,
                            height: 110,
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CachedNetworkImage(
                              // fadeInDuration: Duration(milliseconds:300),
                              // fadeOutDuration: Duration(milliseconds: 100),
                              memCacheWidth: 300,
                              // Decode image at 300px width for efficiency
                              memCacheHeight: 100,
                              // Decode image at 200px height for efficiency
                              imageUrl:
                                  controller.propertyList[i].media!.isEmpty
                                      ? ""
                                      : controller
                                              .propertyList[i]
                                              .media?[0]
                                              .mediaUrl ??
                                          "",
                              imageBuilder:
                                  (context, imageProvider) => Container(
                                    height: 300,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                        image: imageProvider,
                                        // provides the loaded image
                                        fit: BoxFit.cover,
                                        alignment: Alignment.center,
                                      ), // customize how image fits inside container
                                      // You can also add colorFilter or other DecorationImage properties here
                                    ),
                                    child: AnimatedSwitcher(
                                      duration: Duration(milliseconds: 500),
                                      child: Container(
                                        key: ValueKey<String>(
                                          controller
                                                  .propertyList[i]
                                                  .media!
                                                  .isEmpty
                                              ? ""
                                              : controller
                                                      .propertyList[i]
                                                      .media?[0]
                                                      .mediaUrl ??
                                                  "",
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                              progressIndicatorBuilder:
                                  (context, url, downloadProgress) => Center(
                                    child: CircularProgressIndicator(),
                                  ),
                              // key: ValueKey(imageUrl),
                              errorWidget: (context, url, error) {
                                // Custom error handling logic
                                return Image.asset(
                                  AssetsImage.noImageFount,
                                  fit: BoxFit.cover,
                                );
                              },
                              fit: BoxFit.contain,
                              alignment: Alignment.center,
                              // progressIndicatorBuilder: (
                              //   context,
                              //   url,
                              //   DownloadProgress progress,
                              // ) {
                              //   return progress == null
                              //       ? const Icon(Icons.error, color: Colors.red)
                              //       : Column(
                              //             crossAxisAlignment: CrossAxisAlignment.center,
                              //             mainAxisAlignment: MainAxisAlignment.center,
                              //             children: [
                              //               SvgPicture.asset(
                              //                 AssetsImage.buildingLoading,
                              //                 width: 300,
                              //               ),
                              //               commonVerticalSpace(0.02),
                              //               CircularProgressIndicator(
                              //                 color: AppColors.gray20Color,
                              //               ),
                              //             ],
                              //           ) ??
                              //           Center(child: CircularProgressIndicator());
                              // },
                            ),
                          ),
                          commonHorizontalSpace(0.03),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                commonVerticalSpace(0.01),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    AppText(
                                      text:
                                          "\$${controller.propertyList[i].price}",
                                      style: AppTextStyle.medium,
                                      textSize: 20.0,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: GestureDetector(
                                        onTap: () {
                                          controller.setLikeAPI(
                                            controller.propertyList[i].id
                                                .toString(),
                                            i,
                                          );
                                        },
                                        child: SizedBox(
                                          height: 20.0,
                                          width: 20.0,
                                          child: SvgPicture.asset(
                                            controller.propertyList[i].like ==
                                                    true
                                                ? AssetsImage.likedSvgIcon
                                                : AssetsImage
                                                    .likedOutlinedSvgIcon,
                                            height: 20.0,
                                            width: 20.0,
                                            allowDrawingOutsideViewBox: true,
                                            alignment: Alignment.center,
                                            color:
                                                controller
                                                            .propertyList[i]
                                                            .like ==
                                                        true
                                                    ? AppColors.redColor
                                                    : Theme.of(
                                                      context,
                                                    ).iconTheme.color,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                commonVerticalSpace(0.01),
                                AppText(
                                  text: "${controller.propertyList[i].address}",
                                  style: AppTextStyle.regular,
                                  textSize: 12.0,
                                  maxlines: 1,

                                  overflow: TextOverflow.fade,
                                ),
                                commonVerticalSpace(0.01),
                                Row(
                                  children: [
                                    Row(
                                      children: [
                                        CommonSvgPictureWidget(
                                          image: AssetsImage.bedSvgIcon,
                                          color:
                                              Theme.of(
                                                context,
                                              ).iconTheme.color!,
                                          height: 20,
                                          width: 20,
                                        ),

                                        commonHorizontalSpace(0.02),
                                        AppText(
                                          text:
                                              "${controller.propertyList[i].beds} Beds",
                                          style: AppTextStyle.regular,
                                          textSize: 12.0,
                                          maxlines: 1,

                                          overflow: TextOverflow.fade,
                                        ),
                                      ],
                                    ),
                                    commonHorizontalSpace(0.04),
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          AssetsImage.bathSvgIcon,
                                          width: 25,
                                          height: 20,
                                          color:
                                              Theme.of(context).iconTheme.color,
                                        ),

                                        commonHorizontalSpace(0.02),
                                        AppText(
                                          text:
                                              "${controller.propertyList[i].baths} Bath",
                                          style: AppTextStyle.regular,
                                          textSize: 12.0,
                                          maxlines: 1,

                                          overflow: TextOverflow.fade,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                commonVerticalSpace(0.01),
                                Row(
                                  children: [
                                    CommonSvgPictureWidget(
                                      image: AssetsImage.areaSvgIcon,
                                      color: Theme.of(context).iconTheme.color!,
                                      height: 20,
                                      width: 20,
                                    ),

                                    commonHorizontalSpace(0.02),
                                    AppText(
                                      text:
                                          "${controller.propertyList[i].squareFootageMin} sqft",
                                      style: AppTextStyle.regular,
                                      textSize: 12.0,
                                      maxlines: 1,

                                      overflow: TextOverflow.fade,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}
