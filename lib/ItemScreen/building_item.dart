

import '../AppUtils/app_export_file.dart';

///sharing platform
enum Share {
  facebook,
  twitter,
  whatsapp,
  whatsapp_business,
  share_system,
  share_instagram,
  share_telegram,
  share_sms,
  share_mail,
}

class BuildingItem extends StatelessWidget {
  final String propertyType;
  final String buildingPrice;
  final int numberOfBathRoom;
  final int numberOfBedRoom;
  final String numberOfArea;
  final int index;
  final String address1;
  final String address2;
  final String postTime;
  final List<Media> buildingMedia;
  final VoidCallback onCLick;
  final VoidCallback onCLickLike;
  final VoidCallback onCLickShare;
  final bool isLike;
  final String status;

  const BuildingItem({
    super.key,

    required this.propertyType,
    required this.buildingPrice,
    required this.numberOfBathRoom,
    required this.numberOfBedRoom,
    required this.numberOfArea,
    required this.index,
    required this.address1,
    required this.address2,
    required this.postTime,
    required this.buildingMedia,
    required this.onCLick,
    required this.isLike,
    required this.onCLickLike,
    required this.status,
  required   this.onCLickShare
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      // You can adjust or remove to change effect
      highlightColor: Colors.transparent,
      // removes the highlight color on tap
      onTap: onCLick,
      onDoubleTap: onCLickLike,

      //     () {
      //   // Navigator.pushNamed(
      //   //   context,
      //   //   homeDetailRoute,
      //   //   arguments: {
      //   //     "propertyDetail":
      //   //     dashBoardController.propertyList[index],
      //   //     "heroTag": index,
      //   //   },
      //   // );
      // },
      child: Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: Column(
          children: [
            commonVerticalSpace(0.02),
            Padding(
              padding: EdgeInsets.only(left: 10, right: 10, bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        getPropertyTypeIcon(propertyType.toLowerCase()),
                        height: 30.0,
                        width: 30.0,
                        allowDrawingOutsideViewBox: true,
                        color: Theme
                            .of(context)
                            .iconTheme
                            .color,
                      ),
                      commonHorizontalSpace(0.02),
                      SizedBox(
                        width: MediaQuery
                            .of(context)
                            .size
                            .width / 1.7,
                        child: AppText(
                          text: propertyType,
                          style: AppTextStyle.medium,
                          textSize: 16.0,
                          lineHeight: 1.4,
                          maxlines: 1,
                        ),
                      ),
                    ],
                  ),

                  Container(
                    margin: EdgeInsets.only(left: 3),
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color:
                      Theme
                          .of(
                        navigatorGlobalKey.currentState!.context,
                      )
                          .colorScheme
                          .primaryContainer,
                      // color: Color(0xffF7F7F7),
                    ),
                    child: AppText(
                      text: postTime,
                      style: AppTextStyle.regular,
                      textSize: 12.0,
                      lineHeight: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            commonVerticalSpace(0.002),
            Hero(
              tag: index,
              child: SizedBox(
                height: 300, // ✅ Now perfectly filled!
                width: double.infinity,
                child:
                buildingMedia.isEmpty?

                Center(
                  child: Image.asset(AssetsImage.noImageFount,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 300,
                  ),
                ):



                ViewImagePage<Media>(
                  status: status,
                  type: "dashboard",
                  name: propertyType,
                  isDashBoard: true,
                  imageUrl: buildingMedia,
                  getImageUrl: (Media media) => media.mediaUrl ?? "",
                ),
              ),
            ),
            // Hero(
            //   tag: index,
            //   child: SizedBox(
            //     width: double.infinity,
            //     height: 300,
            //     child: ViewImagePage(
            //       type: "dashboard",
            //       name: propertyType,
            //       isDashBoard: true,
            //       imageUrl: buildingMedia,
            //       getImageUrl: (Media media) => media.mediaUrl ?? "",
            //     ),
            //   ),
            // ),

            // Image.asset(AssetsImage.imageIcon),
            Padding(
              padding: EdgeInsets.only(left: 12, right: 12, top: 12),
              child: InkWell(
                splashColor: Colors.transparent,
                // You can adjust or remove to change effect
                highlightColor: Colors.transparent,
                // removes the highlight color on tap
                onTap: onCLick,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              splashColor: Colors.transparent,
                              // You can adjust or remove to change effect
                              highlightColor: Colors.transparent,
                              // removes the highlight color on tap
                              onTap: onCLickLike,

                              child: SizedBox(
                                height: 24.0,
                                width: 24.0,
                                child: SvgPicture.asset(
                                  isLike
                                      ? AssetsImage.likedSvgIcon
                                      : AssetsImage.likedOutlinedSvgIcon,
                                  height: 20.0,
                                  width: 20.0,
                                  allowDrawingOutsideViewBox: true,
                                  alignment: Alignment.center,
                                  color:
                                  isLike
                                      ? AppColors.redColor
                                      : Theme
                                      .of(context)
                                      .iconTheme
                                      .color,
                                ),
                              ),
                            ),
                            commonHorizontalSpace(0.05),
                            InkWell(
                              splashColor: Colors.transparent,
                              // You can adjust or remove to change effect
                              highlightColor: Colors.transparent,
                              // removes the highlight color on tap
                              onTap:onCLickShare,
                              child: SvgPicture.asset(
                                AssetsImage.shareSvgIcon,
                                height: 24.0,
                                width: 24.0,
                                color:
                                Theme
                                    .of(
                                  navigatorGlobalKey.currentState!.context,
                                )
                                    .iconTheme
                                    .color,
                                allowDrawingOutsideViewBox: true,
                              ),
                            ),
                          ],
                        ),
                        AppText(
                          text: buildingPrice == "\$0" ? "" : buildingPrice,
                          style: AppTextStyle.medium,
                          textSize: 18.0,
                          maxlines: 1,
                        ),
                      ],
                    ),

                    commonVerticalSpace(0.008),
                    AppText(
                      text: address1,
                      style: AppTextStyle.medium,
                      overflow: TextOverflow.ellipsis,
                      maxlines: 2,
                      textSize: 12.0,
                      lineHeight: 1.5,
                    ),
                    commonVerticalSpace(0.009),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        numberOfBedRoom == 0
                            ? SizedBox()
                            : displayTextRow(
                          AssetsImage.bedSvgIcon,
                          "$numberOfBedRoom Bed",
                        ),

                        numberOfBedRoom == 0
                            ? SizedBox()
                            : commonHorizontalSpace(0.02),
                        numberOfBathRoom == 0
                            ? SizedBox()
                            : displayTextRow(
                          AssetsImage.bathSvgIcon,
                          "$numberOfBathRoom Bath",
                        ),
                        numberOfBedRoom == 0 || numberOfBedRoom == 0
                            ? SizedBox()
                            : commonHorizontalSpace(0.02),
                        numberOfArea == "sqft"
                            ? SizedBox()
                            : displayTextRow(
                          AssetsImage.areaSvgIcon,
                          numberOfArea,
                        ),

                        // Container(
                        //   padding: EdgeInsets.only(
                        //     bottom: 8,
                        //     top: 8,
                        //     left: 4,
                        //     right: 4,
                        //   ),
                        //   margin: EdgeInsets.only(left: 10),
                        //
                        //   decoration: BoxDecoration(
                        //     color: AppColors.redColor,
                        //     borderRadius: BorderRadius.circular(5),
                        //   ),
                        //   child: AppText(
                        //     text: status,
                        //     style: AppTextStyle.medium,
                        //     textSize: 14.0,
                        //     color: AppColors.whiteColor,
                        //   ),
                        // ),
                      ],
                    ),
                    commonVerticalSpace(0.01),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



}
