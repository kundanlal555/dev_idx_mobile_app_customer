import 'package:cached_network_image/cached_network_image.dart';

import '../AppUtils/app_export_file.dart';

class VideoGalleryComponent extends StatelessWidget {
  GalleryViewController galleryProvider;
  VideoGalleryComponent({required this.galleryProvider,super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        commonVerticalSpace(0.01),
        AppText(
          text: galleryTaber[galleryProvider.galleryTaber],
          style: AppTextStyle.medium,
          textSize: 20.0,
        ),
        galleryProvider
            .galleryImageVideo[galleryProvider
            .galleryTaber]!
            .isEmpty
            ? commonVerticalSpace(0.2)
            : commonVerticalSpace(0.01),
        galleryProvider
            .galleryImageVideo[galleryProvider
            .galleryTaber]!
            .isEmpty
            ? Center(
          child: AppText(
            text:
            "No Record ${galleryTaber[galleryProvider.galleryTaber]}",
            style: AppTextStyle.medium,
            textSize: 20.0,
          ),
        )
            : ListView.builder(
          cacheExtent: 50,
          padding: EdgeInsets.zero,
          itemCount:
          ((galleryProvider
              .galleryImageVideo[galleryProvider
              .galleryTaber]
              ?.length ??
              0) /
              3)
              .ceil(),
          // Every 3 images = 1 pattern
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemBuilder: (BuildContext context, int index) {
            final mediaList =
                galleryProvider
                    .galleryImageVideo[galleryProvider
                    .galleryTaber] ??
                    [];
            final baseIndex = index * 3;

            List<Widget> widgets = [];

            // First: Row of 2 images (if enough)
            if (baseIndex + 1 < mediaList.length) {
              widgets.add(
                displayRowImage(
                  mediaList[baseIndex].mediaUrl ?? "",
                  mediaList[baseIndex + 1].mediaUrl ?? "",
                  mediaList,
                  baseIndex,
                  baseIndex + 1,
                ),
              );
            } else if (baseIndex < mediaList.length) {
              // If only one left
              widgets.add(
                displayFully(
                  mediaList[baseIndex].mediaUrl ?? "",
                  baseIndex,
                  mediaList,
                ),
              );
            }

            // Second: Full-width image (if available)
            if (baseIndex + 2 < mediaList.length) {
              widgets.add(
                displayFully(
                  mediaList[baseIndex + 2].mediaUrl ?? "",
                  baseIndex + 2,
                  mediaList,
                ),
              );
            }

            return Column(children: widgets);
          },
        ),
      ],
    );
  }
  InkWell displayFully(String image, int baseIndex, List<Media> mediaList) {
    return InkWell(
      onTap: () {

        Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          fullMediaDashboardRoute,
          arguments: {"media": mediaList, "index": baseIndex, "name": "Gallery"},
        );
      },
      child: Column(
        children: [
          commonVerticalSpace(0.015),
          Container(
            clipBehavior: Clip.antiAlias,

            height: 300,
            decoration: BoxDecoration(
              color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),

            child: CachedNetworkImage(
              fadeInDuration: Duration(milliseconds: 300),
              fadeOutDuration: Duration(milliseconds: 100),

              // Decode image at 300px width for efficiency
              memCacheHeight: 250,
              // Decode image at 200px height for efficiency
              imageUrl: image,
              imageBuilder:
                  (context, imageProvider) => Container(
                height: 250,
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
                    key: ValueKey<String>(image),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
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
                return Container(
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  width: 175,
                  height: 140,

                  decoration: BoxDecoration(
                    color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.asset(AssetsImage.noImageFount, fit: BoxFit.cover),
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
            // child: CachedNetworkImage(
            //   imageUrl: image,
            //   key: UniqueKey(),
            //   imageBuilder:
            //       (context, imageProvider) => Container(
            //         height: 300,
            //         decoration: BoxDecoration(
            //           color:
            //               Theme.of(
            //                 navigatorGlobalKey.currentState!.context,
            //               ).scaffoldBackgroundColor,
            //           borderRadius: BorderRadius.circular(8),
            //           image: DecorationImage(
            //             image: imageProvider, // provides the loaded image
            //             fit: BoxFit.cover,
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
            //   fit: BoxFit.cover,
            //   alignment: Alignment.center,
            //   progressIndicatorBuilder: (context, url, progress) {
            //     return Center(child: CircularProgressIndicator());
            //   },
            // ),
            // child: NetworkImageWidget(
            //   imageUrl: image,
            //   firstName: "F",
            //
            //   alignment: Alignment.center,
            // ),
          ),

          commonVerticalSpace(0.015),
        ],
      ),
    );
  }

  Row displayRowImage(
      String image,
      String imageSecond,
      List<Media> mediaList,
      int index,
      int indexSecond,
      ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          splashColor: Colors.transparent,
          // You can adjust or remove to change effect
          highlightColor: Colors.transparent,
          onTap: () {
            Navigator.pushNamed(
              navigatorGlobalKey.currentState!.context,
              fullMediaDashboardRoute,
              arguments: {"media": mediaList, "index": index, "name": "Gallery"},
            );
          },
          child: Container(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            width: 175,
            height: 140,
            decoration: BoxDecoration(
              color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).scaffoldBackgroundColor,

              borderRadius: BorderRadius.circular(8),
            ),
            child: CachedNetworkImage(
              fadeInDuration: Duration(milliseconds: 300),
              fadeOutDuration: Duration(milliseconds: 100),

              // Decode image at 300px width for efficiency
              memCacheHeight: 140,
              // Decode image at 200px height for efficiency
              imageUrl: image,
              imageBuilder:
                  (context, imageProvider) => Container(
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: imageProvider, // provides the loaded image
                    fit: BoxFit.cover,
                  ), // customize how image fits inside container
                  // You can also add colorFilter or other DecorationImage properties here
                ),
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 500),
                  child: Container(
                    key: ValueKey<String>(image),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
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
                return Container(
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  width: 175,
                  height: 140,

                  decoration: BoxDecoration(
                    color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.asset(AssetsImage.noImageFount, fit: BoxFit.cover),
                );
              },
              fit: BoxFit.contain,
              alignment: Alignment.center,

            ),

          ),
        ),
        InkWell(
          splashColor: Colors.transparent,
          // You can adjust or remove to change effect
          highlightColor: Colors.transparent,
          onTap: () {
            Navigator.pushNamed(
              navigatorGlobalKey.currentState!.context,
              fullMediaDashboardRoute,
              arguments: {
                "media": mediaList,
                "index": indexSecond,
                "name": "Gallery",
              },
            );
          },
          child: Container(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            width: 175,
            height: 140,

            decoration: BoxDecoration(
              color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: CachedNetworkImage(
              fadeInDuration: Duration(milliseconds: 300),
              fadeOutDuration: Duration(milliseconds: 100),

              // Decode image at 300px width for efficiency
              memCacheHeight: 140,
              // Decode image at 200px height for efficiency
              imageUrl: imageSecond,
              imageBuilder:
                  (context, imageProvider) => Container(
                height: 140,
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
                    key: ValueKey<String>(imageSecond),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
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
                return Container(
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  width: 175,
                  height: 140,

                  decoration: BoxDecoration(
                    color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.asset(AssetsImage.noImageFount, fit: BoxFit.cover),
                );
              },
              fit: BoxFit.contain,
              alignment: Alignment.center,
            ),
          ),
        ),
      ],
    );
  }
}
