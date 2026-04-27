import 'package:cached_network_image/cached_network_image.dart';

import '../AppUtils/app_export_file.dart';
import '../CommonWidget/common_svg_picture_widget.dart';
import '../Model/ChatModel/message_response_model.dart';

class PropertyDetailComponent extends StatelessWidget {
  final String bed, bath, squareFootageMin, price, address;
  bool like;
  final List<MediaProperty> propertyMedia;

  PropertyDetailComponent({
    super.key,
    required this.bed,
    required this.bath,
    required this.squareFootageMin,
    required this.price,
    required this.address,
    required this.like,
    required this.propertyMedia,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(5),
      padding: EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onPrimaryContainer,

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
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: CachedNetworkImage(
              // fadeInDuration: Duration(milliseconds:300),
              // fadeOutDuration: Duration(milliseconds: 100),
              memCacheWidth: 300,
              // Decode image at 300px width for efficiency
              memCacheHeight: 100,
              // Decode image at 200px height for efficiency
              imageUrl:
                  propertyMedia.isEmpty
                      ? ""
                      : propertyMedia[0].file.fileUrl ?? "",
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
                          propertyMedia.isEmpty
                              ? ""
                              : propertyMedia[0].file.fileUrl ?? "",
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                  ),

              progressIndicatorBuilder:
                  (context, url, downloadProgress) =>
                      Center(child: CircularProgressIndicator()),
              // key: ValueKey(imageUrl),
              errorWidget: (context, url, error) {
                // Custom error handling logic
                return Image.asset(AssetsImage.noImageFount, fit: BoxFit.cover);
              },
              fit: BoxFit.contain,
              alignment: Alignment.center,
            ),
          ),
          commonHorizontalSpace(0.03),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                commonVerticalSpace(0.01),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      text: price == "0" ? "N/A" : "\$$price",
                      style: AppTextStyle.title,
                      textSize: 14.0,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: SizedBox(
                        height: 15.0,
                        width: 15.0,
                        child: SvgPicture.asset(
                          like == true
                              ? AssetsImage.likedSvgIcon
                              : AssetsImage.likedOutlinedSvgIcon,
                          height: 15.0,
                          width: 15.0,
                          allowDrawingOutsideViewBox: true,
                          alignment: Alignment.center,
                          color:
                              like == true
                                  ? AppColors.redColor
                                  : Theme.of(context).iconTheme.color,
                        ),
                      ),
                    ),
                  ],
                ),
                commonVerticalSpace(0.01),
                AppText(
                  text: "$address",
                  style: AppTextStyle.regular,
                  textSize: 11.0,
                  maxlines: 2,
                  lineHeight: 1.5,

                  overflow: TextOverflow.fade,
                ),
                bed == "null" && bed == "null"
                    ? SizedBox()
                    : commonVerticalSpace(0.003),
                Row(
                  children: [
                    bed == "null"
                        ? SizedBox()
                        : Row(
                          children: [
                            CommonSvgPictureWidget(
                              image: AssetsImage.bedSvgIcon,
                              color: Theme.of(context).iconTheme.color!,
                              height: 15,
                              width: 15,
                            ),

                            commonHorizontalSpace(0.01),
                            AppText(
                              text: "$bed Beds",
                              style: AppTextStyle.regular,
                              textSize: 11.0,
                              maxlines: 1,

                              overflow: TextOverflow.fade,
                            ),
                          ],
                        ),
                    commonHorizontalSpace(0.02),
                    bath == "null"
                        ? SizedBox()
                        : Row(
                          children: [
                            SvgPicture.asset(
                              AssetsImage.bathSvgIcon,
                              width: 15,
                              height: 15,
                              color: Theme.of(context).iconTheme.color,
                            ),

                            commonHorizontalSpace(0.02),
                            AppText(
                              text: "$bath Bath",
                              style: AppTextStyle.regular,
                              textSize: 11.0,
                              maxlines: 1,

                              overflow: TextOverflow.fade,
                            ),
                          ],
                        ),
                  ],
                ),
                commonVerticalSpace(0.007),
                squareFootageMin == "null"
                    ? SizedBox()
                    : Row(
                      children: [
                        CommonSvgPictureWidget(
                          image: AssetsImage.areaSvgIcon,
                          color: Theme.of(context).iconTheme.color!,
                          height: 15,
                          width: 15,
                        ),

                        commonHorizontalSpace(0.02),
                        AppText(
                          text: "$squareFootageMin sqft",
                          style: AppTextStyle.regular,
                          textSize: 11.0,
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
    );
  }
}
