import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../AppUtils/app_style.dart';
import 'package:url_launcher/url_launcher.dart';
import 'AppUtils/app_image.dart';
import 'CommonWidget/common_horizontal_space.dart';
import 'CommonWidget/common_vertical_spacer.dart';
import 'CommonWidget/custom_text_page.dart';
import 'HomeScreen/home_detail_page.dart';

import 'Model/cluster_response_model.dart';

class PropertyDetailMarker extends StatelessWidget {
  final List<Media> imageUrl;
  final String price, mlmNumber, address, numberBed, numberBath, area, status;
  final double lat, long;
  final VoidCallback onclick, onDisable;

  const PropertyDetailMarker({
    super.key,
    required this.imageUrl,
    required this.price,
    required this.mlmNumber,
    required this.address,
    required this.numberBed,
    required this.numberBath,
    required this.area,
    required this.lat,
    required this.long,
    required this.status,
    required this.onclick,
    required this.onDisable,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onclick,
      child: Container(

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
          color: Theme.of(context).colorScheme.primaryContainer,
        ),

        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                 CachedNetworkImage(
                  // fadeInDuration: Duration(milliseconds:300),
                  // fadeOutDuration: Duration(milliseconds: 100),

                  // Decode image at 300px width for efficiency
                  memCacheHeight: 100,
                  // Decode image at 200px height for efficiency
                  imageUrl: imageUrl.isEmpty ? "" : imageUrl[0].file?.fileUrl??"",
                  imageBuilder:
                      (context, imageProvider) => Container(
                    height: 250,

                    clipBehavior: Clip.antiAliasWithSaveLayer,

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(AppStyle.borderRadiusButton),
                        topRight: Radius.circular(AppStyle.borderRadiusButton),
                      ),
                      image: DecorationImage(
                        image: imageProvider, // provides the loaded image
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ), // customize how image fits inside container
                      // You can also add colorFilter or other DecorationImage properties here
                    ),
                    child: AnimatedSwitcher(
                      duration: Duration(milliseconds: 500),
                      child: Container(
                        key: ValueKey<String>(imageUrl[0].file?.fileUrl??""),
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
                      (context, url, downloadProgress) =>
                      Center(child: CircularProgressIndicator()),
                  // key: ValueKey(imageUrl),
                  errorWidget: (context, url, error) {
                    // Custom error handling logic
                return Center(
                      child: Image.asset(AssetsImage.noImageFount),
                    );
                  },
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [


                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(
                            text: "\$${price.toString()}",
                            textSize: 17.0,
                            style: AppTextStyle.title,
                          ),
                          // Container(
                          //   padding: EdgeInsets.only(bottom: 6,top: 6,left:4,right: 4),
                          //   margin: EdgeInsets.only(left: 10),
                          //
                          //   decoration: BoxDecoration(
                          //     color: AppColors.redColor,
                          //     borderRadius: BorderRadius.circular(5),
                          //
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
                      commonVerticalSpace(0.008),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'MLS® ',
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).textTheme.titleLarge!.color,
                              ),
                            ),
                            TextSpan(
                              text: '$mlmNumber ',
                              style: TextStyle(
                                fontSize: 13.0,
                                color: Theme.of(context).textTheme.titleLarge!.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                      commonVerticalSpace(0.006),
                      AppText(
                        text: address,
                        textSize: 15.0,
                        lineHeight: 1.2,
                        style: AppTextStyle.regular,
                      ),

                      commonVerticalSpace(0.005),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          numberBed == "null"
                              ? SizedBox()
                              : displayTextRow(
                                AssetsImage.bedSvgIcon,
                                "$numberBed Beds",
                              ),
                          numberBed == "null"
                              ? SizedBox()
                              : commonHorizontalSpace(0.02),
                          numberBath == "null"
                              ? SizedBox()
                              : displayTextRow(
                                AssetsImage.bathSvgIcon,
                                "${numberBath ?? 0} Baths",
                              ),
                          numberBath == "null" && numberBed == "null"
                              ? SizedBox()
                              : commonHorizontalSpace(0.02),
                          area == ""
                              ? SizedBox()
                              : displayTextRow(
                                AssetsImage.areaSvgIcon,
                                "${area ?? 0} sqft",
                              ),
                        ],
                      ),
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.center,
                      //   crossAxisAlignment: CrossAxisAlignment.start,
                      //   children: [
                      //     SizedBox(
                      //       width: MediaQuery.of(context).size.width * 0.3,
                      //       height: AppStyle.heightButton,
                      //       child: ElevatedButton(
                      //         onPressed: onclick,
                      //
                      //         child: Text(
                      //           "View",
                      //           style: Theme.of(
                      //             context,
                      //           ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                      //         ),
                      //       ),
                      //     ),
                      //
                      //     commonHorizontalSpace(0.025),
                      //     SizedBox(
                      //       width: MediaQuery.of(context).size.width * 0.3,
                      //       height: AppStyle.heightButton,
                      //       child: ElevatedButton(
                      //         onPressed: () {
                      //           Navigator.pop(context);
                      //           openMap(lat, long);
                      //         },
                      //
                      //         child: Text(
                      //           "Map",
                      //           style: Theme.of(
                      //             context,
                      //           ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                ),
              ],
            ),

            Positioned(
              right: 5,
              top: 5,
              child: GestureDetector(
                onTap: onDisable,
                child: CircleAvatar(
                  radius: 15,
                  child: Icon(Icons.close,
                  size: 18,
                  color: Theme.of(context).iconTheme.color,
                  ),
                ),
              )
              //
              // IconButton(
              //   onPressed: onDisable,
              //   icon: ,
              // ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> openMap(double lat, double lng) async {
  final String url;
  if (Platform.isIOS) {
    // Apple Maps: q= shows red pin marker
    url = 'https://maps.apple.com/?q=$lat,$lng';
  } else {
    // Google Maps: q= drops pin marker + centers
    url = 'https://www.google.com/maps/search/?api=1&query=$lat%2C$lng';
  }

  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    // Fallback to basic center if no app
    final fallback =
        Platform.isIOS
            ? 'https://maps.apple.com/?ll=$lat,$lng'
            : 'https://www.google.com/maps/search/?api=1&query=$lat%2C$lng';
    await launchUrl(Uri.parse(fallback));
  }
}
