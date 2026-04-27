import 'package:bottom_sheet/bottom_sheet.dart';

import '../AppUtils/app_export_file.dart';
import '../ItemScreen/share_member_bottom_sheet.dart';
import 'Controller/share_member_controller.dart';

class DashboardDetailItemPage extends StatelessWidget {
  final String propertyType;
  final String buildingPrice;
  final int numberOfBathRoom;
  final int numberOfBedRoom;
  final String numberOfArea;
  final int index;
  final String address;
  final String postTime;
  final List<Media> buildingMedia;
  final List<Media> videoMedia;
  final List<Media> threeViewMedia;
  final VoidCallback onCLick;
  final VoidCallback onCLickLike;
  final bool isLike;
  final String description;
  final String mlmNumber;
  final String status;

  const DashboardDetailItemPage({
    super.key,
    required this.buildingMedia,
    required this.propertyType,
    required this.buildingPrice,
    required this.isLike,
    required this.numberOfBathRoom,
    required this.numberOfBedRoom,
    required this.numberOfArea,
    required this.index,
    required this.address,
    required this.postTime,
    required this.onCLick,
    required this.onCLickLike,
    required this.description,
    required this.mlmNumber,
    required this.status, required this.videoMedia, required this.threeViewMedia,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        // ✅ Make ASYNC
        if (didPop) return;
        await context.read<HomeDetailProvider>().exitPage(
          index: index,
          like: context
              .read<HomeDetailProvider>()
              .isLike,
        );
        final provider = context.read<HomeDetailProvider>();
        // ✅ Await API call

        Navigator.pop(context, {"index": index, "isLike": provider.isLike});
      },
      child: Scaffold(
        appBar: customAppBarCallBack(
          title: propertyType,
          click: () {
            context.read<HomeDetailProvider>().exitPage(
              index: index,
              like: context
                  .read<HomeDetailProvider>()
                  .isLike,
            );
            Navigator.pop(context, {
              "index": index,
              "isLike":
              context
                  .read<HomeDetailProvider>()
                  .isLike, // ✅ Use read() instead of watch()
            });
          },
          postTime: postTime,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Theme
                      .of(context)
                      .scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.charcoalGrayColor.withAlpha(50),
                      blurRadius: 5.0,

                      offset: Offset(5, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Hero(
                      tag: index,
                      child: SizedBox(
                        height: 400, // ✅ Now perfectly filled!
                        width: double.infinity,
                        child:
                        buildingMedia.isEmpty
                            ? Center(
                          child: Image.asset(AssetsImage.noImageFount),
                        )
                            : ViewImagePage<Media>(
                          status: status,
                          type: "homeDetail",

                          name: propertyType,
                          isDashBoard: true,
                          imageUrl: buildingMedia,
                          getImageUrl:
                              (Media media) => media.mediaUrl ?? "",
                        ),
                      ),
                    ),


                    commonVerticalSpace(0.01),
                    Padding(
                      padding: EdgeInsets.only(left: 15, right: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      context
                                          .read<HomeDetailProvider>()
                                          .setLikeAPI(index);
                                    },

                                    child: Selector<HomeDetailProvider, bool>(
                                      selector: (_, counter) => counter.isLike,
                                      builder:
                                          (_, isLike, __) =>
                                          SizedBox(
                                            height: 24.0,
                                            width: 24.0,
                                            child: SvgPicture.asset(
                                              isLike
                                                  ? AssetsImage.likedSvgIcon
                                                  : AssetsImage
                                                  .likedOutlinedSvgIcon,

                                              height: 20.0,
                                              width: 20.0,
                                              color:
                                              isLike
                                                  ? AppColors.redColor
                                                  : Theme
                                                  .of(
                                                context,
                                              )
                                                  .iconTheme
                                                  .color,
                                              // color:
                                              //     Theme.of(context).iconTheme.color,
                                              allowDrawingOutsideViewBox: true,
                                            ),
                                          ),
                                    ),
                                  ),
                                  commonHorizontalSpace(0.05),
                                  Consumer<HomeDetailProvider>(
                                    builder:
                                        (context, homeProvider, child) =>
                                        GestureDetector(
                                          onTap: () {
                                            _showBottomSheet(
                                              context,
                                              mlmNumber,
                                              int.parse(
                                                homeProvider.propertyId,
                                              ),
                                            );
                                          },
                                          child: SvgPicture.asset(
                                            AssetsImage.shareSvgIcon,
                                            height: 20.0,
                                            width: 20.0,
                                            color:
                                            Theme
                                                .of(
                                              context,
                                            )
                                                .iconTheme
                                                .color,
                                            allowDrawingOutsideViewBox:
                                            true,
                                          ),
                                        ),
                                  ),
                                ],
                              ),
                              AppText(
                                text:
                                buildingPrice == "0"
                                    ? ""
                                    : "\$${buildingPrice ?? ""}",
                                style: AppTextStyle.medium,
                                textSize: 18.0,
                              ),
                            ],
                          ),

                          commonVerticalSpace(0.01),
                          GestureDetector(
                            onLongPress: () {
                              address.contains("No Address")
                                  ? SizedBox()
                                  : copyToClipboard(
                                context: context,
                                text: address,
                                message: 'Address copied!',
                              );
                            },
                            child: AppText(
                              text: address,
                              style: AppTextStyle.regular,
                              overflow: TextOverflow.ellipsis,
                              maxlines: 2,
                              textSize: 12.0,
                              lineHeight: 1.5,
                            ),
                          ),
                          mlmNumber == ""
                              ? SizedBox()
                              : commonVerticalSpace(0.006),
                          PrefUtils()
                              .getUserModel()
                              ?.mlsIds
                              ?.contains(1) !=
                              true
                              ? SizedBox()
                              : GestureDetector(
                            onLongPress: () {
                              copyToClipboard(
                                context: context,
                                text: mlmNumber,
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
                                      color:
                                      Theme
                                          .of(
                                        context,
                                      )
                                          .textTheme
                                          .titleLarge!
                                          .color,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '$mlmNumber ',
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      color:
                                      Theme
                                          .of(
                                        context,
                                      )
                                          .textTheme
                                          .titleLarge!
                                          .color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          commonVerticalSpace(0.006),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  numberOfBedRoom == 0
                                      ? SizedBox()
                                      : displayTextRow(
                                    AssetsImage.bedSvgIcon,
                                    "$numberOfBedRoom Beds",
                                  ),
                                  numberOfBedRoom == 0
                                      ? SizedBox()
                                      : commonHorizontalSpace(0.02),
                                  numberOfBathRoom == 0
                                      ? SizedBox()
                                      : displayTextRow(
                                    AssetsImage.bathSvgIcon,
                                    "${numberOfBathRoom ?? 0} Baths",
                                  ),

                                  numberOfBedRoom == 0 || numberOfBedRoom == 0
                                      ? SizedBox()
                                      : commonHorizontalSpace(0.025),
                                  numberOfArea == "sqft" || numberOfArea == ""
                                      ? SizedBox()
                                      : displayTextRow(
                                    AssetsImage.areaSvgIcon,
                                    numberOfArea ?? "_",
                                  ),

                                  commonHorizontalSpace(0.022),
                                ],
                              ),
                            ],
                          ),
                          commonVerticalSpace(0.01),
                        ],
                      ),
                    ),

                    // detailProvider.propertyModel?.directions==null?SizedBox():   AppText(
                    //   text: "${detailProvider.propertyModel?.directions}",
                    //   lineHeight: 1.4,
                    //   textSize: 12.0,
                    //   style: AppTextStyle.medium,
                    //   color: AppColors.charcoalGrayColor,
                    // ),
                    // detailProvider.propertyModel?.directions==null?SizedBox():    commonVerticalSpace(0.02),
                    //
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.only(left: 15, right: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildingMedia.isEmpty
                        ? SizedBox.shrink()
                        : commonVerticalSpace(0.02),
                    buildingMedia.isEmpty
                        ? SizedBox.shrink()
                        : PhotoViewComponent(
                      threeViewUrl: threeViewMedia,
                      videoUrl: videoMedia,


                      name: propertyType ?? "",
                      imageUrl: buildingMedia,
                      getImageUrl: (Media media) => media.mediaUrl ?? "",
                    ),
                    buildingMedia.isEmpty
                        ? SizedBox.shrink()
                        : commonVerticalSpace(0.01),
                    AppText(
                      text: "Listing Description",
                      lineHeight: 1.8,
                      textSize: 17.0,
                      style: AppTextStyle.medium,
                    ),
                    GestureDetector(
                      onLongPress: () {
                        copyToClipboard(
                          context: context,
                          text: description,
                          message: 'Listing Description',
                        );
                      },
                      child: AppText(
                        text: description,
                        lineHeight: 1.4,
                        textSize: 12.0,
                        style: AppTextStyle.medium,
                        color: Theme
                            .of(context)
                            .textTheme
                            .labelLarge!
                            .color,
                      ),
                    ),
                    Consumer<HomeDetailProvider>(
                      builder: (context, homeProvider, child) {
                        // if (homeProvider.loading) {
                        //   return BuildingDetailLoadingItem();
                        // } else {
                        return homeProvider.propertyModel == null
                            ? SizedBox()
                            : HomeItemDescriptionPage(
                          detailProvider: homeProvider,
                        );
                        // }
                      },
                    ),
                  ],
                ),
              ),
            ],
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
