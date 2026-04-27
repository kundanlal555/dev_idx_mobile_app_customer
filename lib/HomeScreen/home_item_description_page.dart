import '../AppUtils/app_export_file.dart';
import '../ShinnerLoader/shimmer_widget.dart';

class HomeItemDescriptionPage extends StatelessWidget {
  HomeDetailProvider detailProvider;

  HomeItemDescriptionPage({required this.detailProvider, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        commonVerticalSpace(0.02),
        detailProvider.propertyModel?.locationDescription == null
            ? SizedBox()
            : AppText(
              text: "Location Description",
              lineHeight: 1.8,
              textSize: 17.0,

              style: AppTextStyle.medium,
            ),
        detailProvider.propertyModel?.locationDescription == null
            ? SizedBox()
            : AppText(
              text: "${detailProvider.propertyModel?.locationDescription}",
              lineHeight: 1.4,
              textSize: 12.0,
              style: AppTextStyle.medium,
              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).textTheme.headlineMedium!.color,
            ),
        detailProvider.propertyModel?.description == null
            ? SizedBox()
            : commonVerticalSpace(0.02),

        /// Property Page
        SingleFamilyPropertyPage(detailProvider: detailProvider),
        commonVerticalSpace(0.02),

        ListView.builder(
          itemCount: detailProvider.propertyItemElement.length,
          padding: EdgeInsets.zero,
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (context, i) {
            return Container(
              child: Padding(
                padding: EdgeInsets.only(top: 5, bottom: 5),
                child: ExpansionPanelList(
                  elevation: 0,

                  expandIconColor:
                      i == detailProvider.selectValue
                          ? Theme.of(context).expansionTileTheme.textColor
                          : Theme.of(context).expansionTileTheme.textColor,

                  // AppColors.charcoalGrayColor,
                  expandedHeaderPadding: const EdgeInsets.symmetric(
                    vertical: 0,
                  ),
                  expansionCallback: (int index, bool isExpanded) {
                    detailProvider.setSelectValue(i);
                  },
                  children: [
                    ExpansionPanel(
                      canTapOnHeader: true,
                      isExpanded:
                          i == detailProvider.selectValue ? true : false,

                      backgroundColor:
                          Theme.of(context).expansionTileTheme.backgroundColor,
                      //
                      headerBuilder: (BuildContext context, bool isExpanded) {
                        return Padding(
                          padding: EdgeInsets.only(
                            left: 10,
                            right: 10,
                            top: 10,
                            bottom: 10,
                          ),
                          child: AppText(
                            text: detailProvider.propertyItemElement[i],
                            lineHeight: 1.8,
                            textSize: 17.0,
                            color:
                                Theme.of(context).expansionTileTheme.textColor,
                            style: AppTextStyle.medium,
                          ),
                        );
                      },

                      body: detailProvider.openPageListView(
                        detailProvider.propertyItemElement[i],
                        detailProvider,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        PrefUtils().getUserModel()?.mlsIds?.contains(1) == true
            ?        commonVerticalSpace(0.01)
            :  commonVerticalSpace(0.02),
        PrefUtils().getUserModel()?.mlsIds?.contains(1) == true
            ? SizedBox()
            : GestureDetector(
              onLongPress: () {
                copyToClipboard(
                  context: context,
                  text: "${detailProvider.propertyModel?.mlmNumber}",
                  message: 'MLS® Number copied!',
                );
              },
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'MLS® ',
                      style: TextStyle(
                        fontSize: 13.0,
                        color: Theme.of(context).textTheme.titleLarge!.color,
                      ),
                    ),
                    TextSpan(
                      text: '${detailProvider.propertyModel?.mlmNumber} ',
                      style: TextStyle(
                        fontSize: 13.0,
                        color: Theme.of(context).textTheme.titleLarge!.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),

        commonVerticalSpace(0.01),
        detailProvider.propertyNearList.isEmpty
            ? SizedBox()
            : AppText(
              text: "Similar Listings",
              lineHeight: 1.8,
              textSize: 17.0,
              style: AppTextStyle.medium,
            ),
        detailProvider.propertyNearList.isEmpty
            ? SizedBox()
            : commonVerticalSpace(0.01),
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: 380,

          child:
              detailProvider.loading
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
                                    Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.charcoalGrayColor
                                        .withAlpha(50),
                                    blurRadius: 5.0,

                                    offset: Offset(5, 5),
                                  ),
                                ],
                              ),

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    AssetsImage.buildingLoading,
                                    width: 300,
                                  ),

                                  commonVerticalSpace(0.02),
                                  CircularProgressIndicator(
                                    color: AppColors.gray20Color,
                                  ),
                                  commonVerticalSpace(0.01),
                                  ShimmerWidget.rectangular(height: 20),
                                  commonVerticalSpace(0.01),
                                  ShimmerWidget.rectangular(height: 20),
                                  commonVerticalSpace(0.01),
                                  ShimmerWidget.rectangular(height: 20),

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
                    itemCount: detailProvider.propertyNearList.length,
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
                                  detailProvider
                                      .propertyNearList[i]
                                      .propertyType,
                              "buildingPrice":
                                  detailProvider.propertyNearList[i].price,
                              // "${dashBoardController.propertyList[index].leaseAmount} ${dashBoardController.propertyList[index].leasePerUnit}"}",
                              "numberOfBathRoom":
                                  detailProvider.propertyNearList[i].baths,
                              "numberOfBedRoom":
                                  detailProvider.propertyNearList[i].beds,
                              "numberOfArea":
                                  detailProvider
                                              .propertyNearList[i]
                                              .squareFootageMin ==
                                          null
                                      ? ""
                                      : "${detailProvider.propertyNearList[i].squareFootageMin} sqft",
                              "index": i,
                              "address":
                                  detailProvider.propertyNearList[i].address,

                              "postTime":
                                  calculateDaysBetween(
                                    detailProvider
                                            .propertyNearList[i]
                                            .listedDate ??
                                        DateTime.now(),
                                  ).toString(),

                              "isLike": detailProvider.propertyNearList[i].like,

                              "propertyId":
                                  detailProvider.propertyNearList[i].id
                                      .toString(),
                              "description":
                                  detailProvider
                                      .propertyNearList[i]
                                      .description,
                              "propertyList":
                                  detailProvider.propertyNearList[i],
                              "mls":
                                  detailProvider.propertyNearList[i].mlmNumber,
                              "status":
                                  detailProvider
                                      .propertyNearList[i]
                                      .standardStatus,
                              "threeViewMedia":
                              detailProvider
                                  .propertyNearList[i].threeViewMedia??[],
                              "videoMedia":
                              detailProvider
                                  .propertyNearList[i].videoMedia??[],
                              "buildingMedia":
                              detailProvider
                                  .propertyNearList[i].imageMedia,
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
                                      Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.charcoalGrayColor
                                          .withAlpha(50),
                                      blurRadius: 5.0,

                                      offset: Offset(5, 5),
                                    ),
                                  ],
                                ),

                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 250,
                                      width: MediaQuery.of(context).size.width,

                                      child: NetworkImageWidget(
                                        lastName: "",
                                        fit: BoxFit.cover,
                                        imageUrl:
                                            detailProvider
                                                    .propertyNearList[i]
                                                    .media!
                                                    .isNotEmpty
                                                ? detailProvider
                                                    .propertyNearList[i]
                                                    .media![0]
                                                    .mediaUrl
                                                : "",
                                        firstName: "Property Unavailable",
                                        errorWidget: Image.asset(
                                          AssetsImage.noImageFount,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: 300,
                                        ),
                                        loadingWidget: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SvgPicture.asset(
                                              AssetsImage.buildingLoading,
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
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              AppText(
                                                text:
                                                    "\$${detailProvider.propertyNearList[i].price ?? "${detailProvider.propertyNearList[i].price}"}",

                                                style: AppTextStyle.medium,
                                                textSize: 18.0,
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  detailProvider.setSimilarLike(
                                                    i,
                                                  );
                                                },
                                                child: SvgPicture.asset(
                                                  detailProvider
                                                              .propertyNearList[i]
                                                              .like ??
                                                          false
                                                      ? AssetsImage.likedSvgIcon
                                                      : AssetsImage
                                                          .likedOutlinedSvgIcon,
                                                  height: 18.0,
                                                  width: 18.0,
                                                  allowDrawingOutsideViewBox:
                                                      true,
                                                  color:
                                                      detailProvider
                                                                  .propertyNearList[i]
                                                                  .like ??
                                                              false
                                                          ? AppColors.redColor
                                                          : Theme.of(
                                                            context,
                                                          ).iconTheme.color,
                                                ),
                                              ),
                                            ],
                                          ),
                                          commonVerticalSpace(0.01),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,

                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  SvgPicture.asset(
                                                    AssetsImage.bedSvgIcon,
                                                    height: 15.0,
                                                    width: 15.0,
                                                    color:
                                                        Theme.of(
                                                          context,
                                                        ).iconTheme.color,
                                                  ),
                                                  commonHorizontalSpace(0.02),
                                                  AppText(
                                                    text:
                                                        "${detailProvider.propertyNearList[i].beds ?? 0} Beds",
                                                    style: AppTextStyle.medium,
                                                    textSize: 12.0,
                                                  ),
                                                ],
                                              ),
                                              commonHorizontalSpace(0.05),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  SvgPicture.asset(
                                                    AssetsImage.bathSvgIcon,
                                                    height: 15.0,

                                                    width: 15.0,
                                                    color:
                                                        Theme.of(
                                                          context,
                                                        ).iconTheme.color,
                                                  ),
                                                  commonHorizontalSpace(0.02),
                                                  AppText(
                                                    text:
                                                        "${detailProvider.propertyNearList[i].baths ?? 0}  Baths",
                                                    style: AppTextStyle.medium,
                                                    textSize: 12.0,
                                                  ),
                                                ],
                                              ),
                                              commonHorizontalSpace(0.05),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  SvgPicture.asset(
                                                    AssetsImage.areaSvgIcon,
                                                    height: 15.0,
                                                    width: 15.0,
                                                    color:
                                                        Theme.of(
                                                          context,
                                                        ).iconTheme.color,
                                                  ),

                                                  commonHorizontalSpace(0.02),
                                                  commonHorizontalSpace(0.01),
                                                  AppText(
                                                    text:
                                                        "${detailProvider.propertyNearList[i].squareFootageMin ?? ""}${"Sqft"}",
                                                    style: AppTextStyle.medium,
                                                    textSize: 12.0,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          commonVerticalSpace(0.01),
                                          Row(
                                            children: [
                                              SvgPicture.asset(
                                                AssetsImage.locationSvgIcon,
                                                height: 15.0,
                                                width: 15.0,
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).iconTheme.color,
                                              ),
                                              commonHorizontalSpace(0.02),

                                              SizedBox(
                                                width: 260,

                                                child: AppText(
                                                  text:
                                                      "${detailProvider.propertyNearList[i].address}",
                                                  style: AppTextStyle.regular,
                                                  textSize: 12.0,
                                                  maxlines: 1,
                                                  lineHeight: 1.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                          commonVerticalSpace(0.01),

                                          Row(
                                            children: [
                                              AppText(
                                                text: "Learn More",
                                                style: AppTextStyle.medium,
                                                textSize: 14.0,
                                              ),
                                              commonHorizontalSpace(0.02),
                                              SvgPicture.asset(
                                                AssetsImage.arrowSvgIcon,
                                                height: 15.0,
                                                width: 15.0,
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).iconTheme.color,
                                              ),
                                            ],
                                          ),
                                          commonVerticalSpace(0.01),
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
                                    borderRadius: BorderRadius.only(
                                      bottomRight: Radius.circular(15),
                                    ),
                                  ),
                                  child: AppText(
                                    text:
                                        "${calculateDaysBetween(detailProvider.propertyNearList[i].listedDate ?? DateTime.now())} ",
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
}
