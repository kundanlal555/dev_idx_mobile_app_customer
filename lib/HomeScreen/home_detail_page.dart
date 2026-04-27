import '../AppUtils/app_export_file.dart';
import '../ShinnerLoader/building_detail_loading_item.dart';
import '../ShinnerLoader/shimmer_widget.dart';

class HomeDetailPage extends StatelessWidget {
  const HomeDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: SingleChildScrollView(
          child: Consumer<HomeDetailProvider>(
            builder: (context, homeProvider, child) {
              if (homeProvider.loading) {
                return BuildingDetailLoadingItem();
              } else {
                return homeProvider.propertyModel == null
                    ? SizedBox()
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.charcoalGrayColor.withAlpha(
                                  50,
                                ),
                                blurRadius: 5.0,

                                offset: Offset(5, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Hero(
                                tag: homeProvider.heroTag,
                                child: SizedBox(
                                  height: 300,
                                  child: ViewImagePage<Media>(
                                    status:
                                        homeProvider
                                            .propertyModel!
                                            .standardStatus ??
                                        "",
                                    type: "homeDetail",
                                    name:
                                        homeProvider
                                            .propertyModel!
                                            .propertyType ??
                                        "",
                                    isDashBoard: false,
                                    imageUrl:
                                        homeProvider.propertyModel?.media ?? [],
                                    getImageUrl: (item) => item.mediaUrl ?? "",
                                  ),

                                  // NetworkImageWidget(
                                  //   fit: BoxFit.cover,
                                  //   imageUrl:
                                  //   homeProvider.propertyModel.media![0].mediaUrl,
                                  //   firstName: "N",
                                  // ),
                                ),
                              ),
                              // Image.asset(AssetsImage.imageIcon),
                              commonVerticalSpace(0.01),
                              Padding(
                                padding: EdgeInsets.only(left: 15, right: 15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: AppText(
                                            text:
                                                "${homeProvider.propertyModel?.address}  ${homeProvider.propertyModel?.postalCode}",
                                            style: AppTextStyle.regular,
                                            overflow: TextOverflow.ellipsis,
                                            maxlines: 2,
                                            textSize: 12.0,
                                            lineHeight: 1.5,
                                          ),
                                        ),
                                        commonHorizontalSpace(0.05),
                                        Row(
                                          children: [
                                            SvgPicture.asset(
                                              AssetsImage.likedSvgIcon,
                                              height: 20.0,
                                              width: 20.0,
                                              // color:
                                              //     Theme.of(context).iconTheme.color,
                                              allowDrawingOutsideViewBox: true,
                                            ),
                                            commonHorizontalSpace(0.05),
                                            SvgPicture.asset(
                                              AssetsImage.shareSvgIcon,
                                              height: 20.0,
                                              width: 20.0,
                                              color:
                                                  Theme.of(
                                                    context,
                                                  ).iconTheme.color,
                                              allowDrawingOutsideViewBox: true,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    commonVerticalSpace(0.01),
                                    AppText(
                                      text:
                                          "${calculateDaysBetween(homeProvider.propertyModel?.listedDate ?? DateTime.now()).toString()} Days ago",
                                      style: AppTextStyle.regular,
                                      textSize: 12.0,
                                      lineHeight: 1.5,
                                    ),
                                    commonVerticalSpace(0.02),
                                    AppText(
                                      text:
                                          "\$${homeProvider.propertyModel?.price}",
                                      style: AppTextStyle.medium,
                                      textSize: 24.0,
                                    ),

                                    commonVerticalSpace(0.025),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        displayTextRow(
                                          AssetsImage.bedSvgIcon,
                                          "${homeProvider.propertyModel?.beds ?? 0} Bed",
                                        ),
                                        commonHorizontalSpace(0.025),
                                        displayTextRow(
                                          AssetsImage.bathSvgIcon,
                                          "${homeProvider.propertyModel?.baths ?? 0} Bath",
                                        ),

                                        commonHorizontalSpace(0.025),
                                        // displayTextRow(
                                        //   AssetsImage.areaSvgIcon,
                                        //   "${homeProvider.propertyModel?. ?? "_"} ${homeProvider.propertyModel?.livingAreaUnits ?? ""}",
                                        // ),
                                      ],
                                    ),
                                    commonVerticalSpace(0.025),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        ///Detail
                        HomeItemDescriptionPage(detailProvider: homeProvider),

                        commonVerticalSpace(0.02),
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: 380,

                          child:
                              homeProvider.loading
                                  ? ListView.builder(
                                    itemCount: 10,
                                    padding: EdgeInsets.zero,
                                    scrollDirection: Axis.horizontal,
                                    shrinkWrap: true,
                                    itemBuilder: (context, i) {
                                      return Padding(
                                        padding: EdgeInsets.only(
                                          left: 5,
                                          right: 5,
                                          top: 5,
                                          bottom: 5,
                                        ),
                                        child: Stack(
                                          children: [
                                            Container(
                                              width: 320,
                                              decoration: BoxDecoration(
                                                color:
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .primaryContainer,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: AppColors
                                                        .charcoalGrayColor
                                                        .withAlpha(50),
                                                    blurRadius: 5.0,

                                                    offset: Offset(5, 5),
                                                  ),
                                                ],
                                              ),

                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  SvgPicture.asset(
                                                    AssetsImage.buildingLoading,
                                                    width: 300,
                                                  ),

                                                  commonVerticalSpace(0.02),
                                                  CircularProgressIndicator(
                                                    color:
                                                        AppColors.gray20Color,
                                                  ),
                                                  commonVerticalSpace(0.01),
                                                  ShimmerWidget.rectangular(
                                                    height: 20,
                                                  ),
                                                  commonVerticalSpace(0.01),
                                                  ShimmerWidget.rectangular(
                                                    height: 20,
                                                  ),
                                                  commonVerticalSpace(0.01),
                                                  ShimmerWidget.rectangular(
                                                    height: 20,
                                                  ),

                                                  commonVerticalSpace(0.025),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  )
                                  : ListView.builder(
                                    itemCount:
                                        homeProvider.propertyNearList.length,
                                    padding: EdgeInsets.zero,
                                    scrollDirection: Axis.horizontal,
                                    shrinkWrap: true,
                                    itemBuilder: (context, i) {
                                      return GestureDetector(
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            dashboardItemDetailRoute,
                                            arguments: {
                                              "propertyType":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .propertyType,
                                              "buildingPrice":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .price,
                                              "numberOfBathRoom":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .baths,
                                              "numberOfBedRoom":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .beds,
                                              "numberOfArea":
                                                  homeProvider
                                                              .propertyNearList[i]
                                                              .squareFootageMin ==
                                                          null
                                                      ? "sqft"
                                                      : "${homeProvider.propertyNearList[i].squareFootageMin}"
                                                          " sqft",
                                              "index": i,
                                              "address":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .address,
                                              "postTime":
                                                  calculateDaysBetween(
                                                    homeProvider
                                                            .propertyNearList[i]
                                                            .listedDate ??
                                                        DateTime.now(),
                                                  ).toString(),

                                              "isLike":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .like,
                                              "propertyId":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .id
                                                      .toString(),
                                              "description":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .description,
                                              "propertyList":
                                                  homeProvider
                                                      .propertyNearList[i],
                                              "mls":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .mlmNumber,
                                              "status":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .standardStatus,
                                              "threeViewMedia":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .threeViewMedia,
                                              "videoMedia":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .videoMedia,
                                              "buildingMedia":
                                                  homeProvider
                                                      .propertyNearList[i]
                                                      .imageMedia,
                                            },
                                          );
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            left: 5,
                                            right: 5,
                                            top: 5,
                                            bottom: 5,
                                          ),
                                          child: Stack(
                                            children: [
                                              Container(
                                                width: 320,
                                                decoration: BoxDecoration(
                                                  color:
                                                      Theme.of(context)
                                                          .colorScheme
                                                          .primaryContainer,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: AppColors
                                                          .charcoalGrayColor
                                                          .withAlpha(50),
                                                      blurRadius: 5.0,

                                                      offset: Offset(5, 5),
                                                    ),
                                                  ],
                                                ),

                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SizedBox(
                                                      height: 250,
                                                      width:
                                                          MediaQuery.of(
                                                            context,
                                                          ).size.width,

                                                      child: NetworkImageWidget(
                                                        lastName: "",
                                                        fit: BoxFit.cover,
                                                        imageUrl:
                                                            homeProvider
                                                                .propertyNearList[i]
                                                                .media?[0]
                                                                .mediaUrl ??
                                                            "",
                                                        firstName:
                                                            "Property Unavailable",
                                                        errorWidget: Center(
                                                          child: AppText(
                                                            text:
                                                                "Property Unavailable",
                                                            style:
                                                                AppTextStyle
                                                                    .medium,
                                                            textSize: 14.0,
                                                          ),
                                                        ),
                                                        loadingWidget: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            SvgPicture.asset(
                                                              AssetsImage
                                                                  .buildingLoading,
                                                              width: 300,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    commonVerticalSpace(0.01),

                                                    Container(
                                                      padding: EdgeInsets.only(
                                                        left: 10,
                                                        right: 20,
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              AppText(
                                                                text:
                                                                    "\$${homeProvider.propertyNearList[i].price ?? ""}",
                                                                style:
                                                                    AppTextStyle
                                                                        .medium,
                                                                textSize: 24.0,
                                                              ),
                                                              SvgPicture.asset(
                                                                AssetsImage
                                                                    .likedSvgIcon,
                                                                height: 20.0,
                                                                width: 20.0,
                                                                allowDrawingOutsideViewBox:
                                                                    true,
                                                                color:
                                                                    Theme.of(
                                                                          context,
                                                                        )
                                                                        .iconTheme
                                                                        .color,
                                                              ),
                                                            ],
                                                          ),
                                                          commonVerticalSpace(
                                                            0.01,
                                                          ),
                                                          Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,

                                                            children: [
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceEvenly,
                                                                children: [
                                                                  SvgPicture.asset(
                                                                    AssetsImage
                                                                        .bedSvgIcon,
                                                                    height:
                                                                        15.0,
                                                                    width: 15.0,
                                                                    color:
                                                                        Theme.of(
                                                                          context,
                                                                        ).iconTheme.color,
                                                                  ),
                                                                  commonHorizontalSpace(
                                                                    0.02,
                                                                  ),
                                                                  AppText(
                                                                    text:
                                                                        "${homeProvider.propertyNearList[i].beds ?? 0} Beds",
                                                                    style:
                                                                        AppTextStyle
                                                                            .medium,
                                                                    textSize:
                                                                        12.0,
                                                                  ),
                                                                ],
                                                              ),
                                                              commonHorizontalSpace(
                                                                0.05,
                                                              ),
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceEvenly,
                                                                children: [
                                                                  SvgPicture.asset(
                                                                    AssetsImage
                                                                        .bathSvgIcon,
                                                                    height:
                                                                        15.0,

                                                                    width: 15.0,
                                                                    color:
                                                                        Theme.of(
                                                                          context,
                                                                        ).iconTheme.color,
                                                                  ),
                                                                  commonHorizontalSpace(
                                                                    0.02,
                                                                  ),
                                                                  AppText(
                                                                    text:
                                                                        "${homeProvider.propertyNearList[i].baths ?? 0}  Baths",
                                                                    style:
                                                                        AppTextStyle
                                                                            .medium,
                                                                    textSize:
                                                                        12.0,
                                                                  ),
                                                                ],
                                                              ),
                                                              commonHorizontalSpace(
                                                                0.05,
                                                              ),
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceEvenly,
                                                                children: [
                                                                  SvgPicture.asset(
                                                                    AssetsImage
                                                                        .areaSvgIcon,
                                                                    height:
                                                                        15.0,
                                                                    width: 15.0,
                                                                    color:
                                                                        Theme.of(
                                                                          context,
                                                                        ).iconTheme.color,
                                                                  ),

                                                                  commonHorizontalSpace(
                                                                    0.02,
                                                                  ),
                                                                  commonHorizontalSpace(
                                                                    0.01,
                                                                  ),
                                                                  AppText(
                                                                    text:
                                                                        "${homeProvider.propertyNearList[i].squareFootageMin ?? "_"} ${"Sqft"}",
                                                                    style:
                                                                        AppTextStyle
                                                                            .medium,
                                                                    textSize:
                                                                        12.0,
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                          commonVerticalSpace(
                                                            0.01,
                                                          ),
                                                          Row(
                                                            children: [
                                                              SvgPicture.asset(
                                                                AssetsImage
                                                                    .locationSvgIcon,
                                                                height: 15.0,
                                                                width: 15.0,
                                                                color:
                                                                    Theme.of(
                                                                          context,
                                                                        )
                                                                        .iconTheme
                                                                        .color,
                                                              ),
                                                              commonHorizontalSpace(
                                                                0.02,
                                                              ),

                                                              SizedBox(
                                                                width: 260,

                                                                child: AppText(
                                                                  text:
                                                                      "${homeProvider.propertyNearList[i].address}",
                                                                  style:
                                                                      AppTextStyle
                                                                          .regular,
                                                                  textSize:
                                                                      12.0,
                                                                  maxlines: 1,
                                                                  lineHeight:
                                                                      1.5,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          commonVerticalSpace(
                                                            0.01,
                                                          ),

                                                          Row(
                                                            children: [
                                                              AppText(
                                                                text:
                                                                    "Learn More",
                                                                style:
                                                                    AppTextStyle
                                                                        .medium,
                                                                textSize: 14.0,
                                                              ),
                                                              commonHorizontalSpace(
                                                                0.02,
                                                              ),
                                                              SvgPicture.asset(
                                                                AssetsImage
                                                                    .arrowSvgIcon,
                                                                height: 15.0,
                                                                width: 15.0,
                                                                color:
                                                                    Theme.of(
                                                                          context,
                                                                        )
                                                                        .iconTheme
                                                                        .color,
                                                              ),
                                                            ],
                                                          ),
                                                          commonVerticalSpace(
                                                            0.01,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              Positioned(
                                                child: Container(
                                                  padding: EdgeInsets.all(10),
                                                  decoration: BoxDecoration(
                                                    color: Color(0xffCBA950),
                                                    borderRadius:
                                                        BorderRadius.only(
                                                          bottomRight:
                                                              Radius.circular(
                                                                15,
                                                              ),
                                                        ),
                                                  ),
                                                  child: AppText(
                                                    text:
                                                        "${calculateDaysBetween(homeProvider.propertyNearList[i].listedDate ?? DateTime.now())} Day Ago",
                                                    style: AppTextStyle.medium,
                                                    textSize: 14.0,
                                                    color: AppColors.whiteColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                        ),
                        commonVerticalSpace(0.04),
                      ],
                    );
              }
            },
          ),
        ),
      ),
    );
  }
}

Container displayTextRow(String ImageIcon, String value) {
  return Container(
    padding: EdgeInsets.only(bottom: 8, top: 8, left: 2, right: 10),

    decoration: BoxDecoration(
      color: AppColors.charcoalGrayColor.withAlpha(18),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        SvgPicture.asset(
          ImageIcon,
          height: 15.0,
          width: 15.0,
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).iconTheme.color,
        ),
        commonHorizontalSpace(0.015),
        AppText(text: value, style: AppTextStyle.medium, textSize: 12.0),
      ],
    ),
  );
}
