import 'package:cached_network_image/cached_network_image.dart';

import '../AppUtils/app_export_file.dart';

class ImageGalleryComponent extends StatelessWidget {
  GalleryViewController galleryProvider;

  ImageGalleryComponent({required this.galleryProvider, super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      cacheExtent: 50,
      padding: EdgeInsets.zero,
      itemCount:
          ((galleryProvider
                          .galleryImageVideo[galleryProvider.galleryTaber]
                          ?.length ??
                      0) /
                  3)
              .ceil(),
      // Every 3 images = 1 pattern
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        final mediaList =
            galleryProvider.galleryImageVideo[galleryProvider.galleryTaber] ??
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
    );
  }

  Widget buildMediaThumbnail(
    String mediaUrl, {
    double width = 175,
    double height = 140,
  }) {
    final media = Media(mediaUrl: mediaUrl, orderIndex: 0);
    final type = media.getMediaType();

    return _buildThumbnailByType(type, mediaUrl, width: width, height: height);
  }

  Widget _buildThumbnailByType(
    MediaOfType type,
    String url, {
    double width = 175,
    double height = 140,
  }) {
    switch (type) {
      case MediaOfType.image:
        return _buildImageThumbnail(url, width, height);

      case MediaOfType.video:
        return _buildVideoThumbnail(url, width, height);

      case MediaOfType.threeDTour:
        return _buildTourThumbnail(url, width, height);
      default:
        return SizedBox.shrink();
    }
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

            child:_buildImageThumbnail(image, 300,250),



      ),
      ]
      )
    );
  }

  Row displayRowImage(
      String image,
      String imageSecond,
      List<Media> mediaList,
      int index,
      int indexSecond,
      ) {
    printLog("mediaList", mediaList[index].mediaType.toString());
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
            child: _buildImageThumbnail(image, 175,140)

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
            child: _buildImageThumbnail(imageSecond, 175,140)
          ),
        ),
      ],
    );
  }
  Widget _buildImageThumbnail(String url, double width, double height) {
    return CachedNetworkImage(
      imageUrl: url,
      memCacheHeight: height.toInt(),
      fadeInDuration: Duration(milliseconds: 300),
      imageBuilder:
          (context, provider) => Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(image: provider, fit: BoxFit.cover),
            ),
          ),
      progressIndicatorBuilder:
          (context, url, progress) =>
              Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget:
          (context, url, error) =>
              _buildUnknownThumbnail(width.toInt(), height.toInt()),
      fit: BoxFit.cover,
    );
  }

  Widget _buildVideoThumbnail(String url, double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          // Video thumbnail (you can generate with video_thumbnail package)
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black26, Colors.black54],
              ),
            ),
          ),
          Center(
            child: Icon(
              Icons.play_circle_outline,
              size: 40,
              color: Colors.white,
            ),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'VIDEO',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTourThumbnail(String url, double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          // 3D Tour placeholder
          Center(child: Icon(Icons.photo, size: 48, color: Colors.grey[400])),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '3D TOUR',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnknownThumbnail(int width, int height) {
    return Container(
      width: width.toDouble(),
      height: height.toDouble(),
      decoration: BoxDecoration(
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Image.asset(AssetsImage.noImageFount, fit: BoxFit.cover),
    );
  }
}
