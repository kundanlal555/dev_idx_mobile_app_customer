import 'package:cached_network_image/cached_network_image.dart';

import '../AppUtils/app_export_file.dart';

class PhotoViewComponent<T> extends StatelessWidget {
  final List<T> imageUrl;
  final List<T> videoUrl;
  final List<T> threeViewUrl;
  String name;
  final String Function(T) getImageUrl; // function to extract mediaUrl from T

  PhotoViewComponent({
    required this.imageUrl,
    required this.name,
    super.key,
    required this.getImageUrl,
    required this.videoUrl,
    required this.threeViewUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              text: "Gallery",
              style: AppTextStyle.medium,
              textSize: 17.0,
            ),

            Column(
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      galleryViewRoute,

                      arguments: {
                        "imageUrl": imageUrl,
                        "videoUrl": videoUrl,
                        "threeViewUrl": threeViewUrl,
                      },
                    );
                  },
                  child: AppText(
                    text: "See all",
                    underline: true,
                    lineHeight: 1.4,
                    style: AppTextStyle.medium,
                    textSize: 17.0,
                  ),
                ),
              ],
            ),
          ],
        ),
        commonVerticalSpace(0.015),
        SizedBox(
          width: double.infinity,
          height: 90,
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: imageUrl.length,
            scrollDirection: Axis.horizontal,
            itemBuilder: (BuildContext context, int index) {
              return Container(
                width: 80,
                height: 80,

                margin: EdgeInsets.all(5),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    8,
                  ), // Rounded corners with radius 8
                ),
                // padding: EdgeInsets.all(10),
                child: InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      fullMediaDashboardRoute,
                      arguments: {
                        "media": imageUrl,
                        "index": index,
                        "name": name,
                      },
                    );
                  },
                  child: CachedNetworkImage(
                    fadeInDuration: Duration(milliseconds: 300),
                    fadeOutDuration: Duration(milliseconds: 100),

                    // Decode image at 300px width for efficiency
                    memCacheHeight: 80,
                    // Decode image at 200px height for efficiency
                    imageUrl: getImageUrl(imageUrl[index]),
                    imageBuilder:
                        (context, imageProvider) => Container(
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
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
                              key: ValueKey<String>(
                                getImageUrl(imageUrl[index]),
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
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
                      return Image.asset(
                        AssetsImage.noImageFount,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 300,
                      );
                    },
                    fit: BoxFit.cover,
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

                  // CachedNetworkImage(
                  //   imageUrl: getImageUrl(imageUrl[index]),
                  //   key: UniqueKey(),
                  //   imageBuilder:
                  //       (context, imageProvider) =>  Container(
                  //         width: 80,
                  //         height: 90,
                  //         decoration: BoxDecoration(
                  //           image: DecorationImage(
                  //             image: imageProvider, // provides the loaded image
                  //             fit: BoxFit.cover,
                  //             alignment: Alignment.center,
                  //           ), // customize how image fits inside container
                  //           // You can also add colorFilter or other DecorationImage properties here
                  //         ),
                  //       ),
                  //
                  //   cacheManager: ImageCacheHelper.customCacheManger,
                  //   // key: ValueKey(imageUrl),
                  //   errorWidget: (context, url, error) {
                  //     // Custom error handling logic
                  //     return Center(
                  //       child: AppText(
                  //         text: "Property Unavailable",
                  //         style: AppTextStyle.medium,
                  //         textSize: 14.0,
                  //       ),
                  //     );
                  //   },
                  //   fit: BoxFit.contain,
                  //   alignment: Alignment.center,
                  //   progressIndicatorBuilder: (context, url, progress) {
                  //     return  Center(child: CircularProgressIndicator());
                  //   },
                  // ),

                  // NetworkImageWidget(
                  //   key:ValueKey(getImageUrl(imageUrl[index]),) ,
                  //   fit: BoxFit.cover,
                  //   imageUrl: getImageUrl(imageUrl[index]),
                  //   firstName: "firstName",
                  // ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
