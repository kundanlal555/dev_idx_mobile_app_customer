import 'package:cached_network_image/cached_network_image.dart';

import 'AppUtils/app_export_file.dart';
import 'ChatScreen/MessageCompoment/photo_text_message.dart';

class FullMediaPage<T> extends StatefulWidget {
  final List<T> imageUrl;
  int selectIndex;
  final String name;
  final String Function(T) getImageUrl;

  FullMediaPage({
    required this.imageUrl,
    required this.selectIndex,
    required this.name,
    required this.getImageUrl,
    super.key,
  });

  @override
  State<FullMediaPage<T>> createState() => _FullMediaPageState<T>();
}

class _FullMediaPageState<T> extends State<FullMediaPage<T>> {
  //   ScrollController scrollController = ScrollController();
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return Scaffold(
  //       appBar: customAppBar(title: widget.name),
  //       bottomNavigationBar: SizedBox(
  //         width: double.maxFinite,
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Container(
  //               width: double.infinity,
  //               height: 100,
  //               decoration: BoxDecoration(color: AppColors.whiteTaberColor),
  //               child: ListView.builder(
  //                 controller: scrollController,
  //                 scrollDirection: Axis.horizontal,
  //                 itemCount: widget.imageUrl.length,
  //                 itemBuilder:
  //                     (context, i) => Stack(
  //                       children: [
  //                         Container(
  //                           margin: EdgeInsets.all(10),
  //                           clipBehavior: Clip.antiAlias,
  //                           decoration: BoxDecoration(
  //                             borderRadius: BorderRadius.circular(12),
  //                           ),
  //                           child: NetworkImageWidget(
  //                             fit: BoxFit.contain,
  //                             imageUrl: widget.getImageUrl(widget.imageUrl[i]),
  //                             firstName: "Property Unavailable",
  //                             errorWidget: Center(
  //                               child: AppText(
  //                                 text: "Property Unavailable",
  //                                 style: AppTextStyle.medium,
  //                                 textSize: 14.0,
  //                               ),
  //                             ),
  //                             loadingWidget: SvgPicture.asset(
  //                               AssetsImage.buildingLoading,
  //                               width: 100,
  //                               height: 100,
  //                             ),
  //                           ),
  //                         ),
  //                         widget.selectIndex == i
  //                             ? SizedBox()
  //                             : Positioned(
  //                               width: 130,
  //                               height: 100,
  //                               child: Container(
  //                                 margin: EdgeInsets.all(10),
  //                                 clipBehavior: Clip.antiAlias,
  //                                 decoration: BoxDecoration(
  //                                   borderRadius: BorderRadius.circular(12),
  //                                   color: AppColors.blackColor.withAlpha(180),
  //                                 ),
  //                               ),
  //                             ),
  //                       ],
  //                     ),
  //               ),
  //             ),
  //             commonVerticalSpace(0.03),
  //           ],
  //         ),
  //       ),
  //       body: Column(
  //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //         children: [
  //           commonVerticalSpace(0.01),
  //           SizedBox(
  //             width: double.infinity,
  //             height: 400,
  //             child: PageView.builder(
  //               itemCount: widget.imageUrl.length,
  //               onPageChanged: (value) {
  //                 setState(() {
  //                   widget.selectIndex = value;
  //                   final double offset = 100.0 * value;
  //                   scrollController.animateTo(
  //                     offset,
  //                     duration: Duration(milliseconds: 100),
  //                     curve: Curves.easeOut,
  //                   );
  //                 });
  //
  //
  //               },
  //               controller: PageController(
  //                 initialPage: widget.selectIndex,
  //                 keepPage: true,
  //                 viewportFraction: 1,
  //               ),
  //               itemBuilder: (BuildContext context, int itemIndex) {
  //                 return NetworkImageWidget(
  //                   fit: BoxFit.cover,
  //                   imageUrl: widget.getImageUrl(widget.imageUrl[itemIndex]),
  //                   firstName: "Property Unavailable",
  //                   errorWidget: Center(
  //                     child: AppText(
  //                       text: "Property Unavailable",
  //                       style: AppTextStyle.medium,
  //                       textSize: 14.0,
  //                     ),
  //                   ),
  //                   loadingWidget: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.center,
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       SvgPicture.asset(AssetsImage.buildingLoading, width: 300),
  //                       commonVerticalSpace(0.02),
  //                       CircularProgressIndicator(color: AppColors.gray20Color),
  //                     ],
  //                   ),
  //                 );
  //               },
  //             ),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }
  late final ScrollController scrollController;
  late final PageController pageController;

  final double thumbnailWidth = 100.0;
  final double thumbnailMargin = 20.0; // 10 left + 10 right margin

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController();
    pageController = PageController(
      initialPage: widget.selectIndex,
      keepPage: true,
      viewportFraction: 1,
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    pageController.dispose();
    super.dispose();
  }

  void scrollToThumbnail(int index) {

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final double offset = (thumbnailWidth + thumbnailMargin) * index;
      scrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(title: widget.name),
      bottomNavigationBar: SizedBox(
        width: double.maxFinite,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 15, bottom: 20),
              child: AppText(
                text: "${widget.selectIndex + 1} of ${widget.imageUrl.length}",
              ),
            ),
            //           SizedBox(
            //             height: 90,
            //             child: ListView.builder(
            //               controller: scrollController,
            //               scrollDirection: Axis.horizontal,
            //               itemCount: widget.imageUrl.length,
            //               itemBuilder: (context, i) => Stack(
            //
            //                 children: [
            //                   Container(
            // height: 90,
            //                     width: thumbnailWidth,
            //                     margin: const EdgeInsets.all(10),
            //                     clipBehavior: Clip.antiAlias,
            //                     decoration: BoxDecoration(
            //                       borderRadius: BorderRadius.circular(12),
            //                     ),
            //                     child: Image.network(
            //                       widget.getImageUrl(widget.imageUrl[i]),
            //                       fit: BoxFit.cover,
            //                       errorBuilder: (context, error, stackTrace) => Center(child: Text("Property Unavailable")),
            //                       loadingBuilder: (context, child, loadingProgress) {
            //                         if (loadingProgress == null) return child;
            //                         return Center(child: CircularProgressIndicator());
            //                       },
            //                     ),
            //                   ),
            //                   if (widget.selectIndex != i)
            //                     Positioned(
            //                       width: thumbnailWidth+20,
            //                       height: 90,
            //                       child: Container(
            //                         margin: const EdgeInsets.all(10),
            //                         decoration: BoxDecoration(
            //                           borderRadius: BorderRadius.circular(12),
            //                           color: Colors.black.withAlpha(180),
            //                         ),
            //                       ),
            //                     ),
            //                 ],
            //               ),
            //             ),
            //           ),
            commonVerticalSpace(0.01),
          ],
        ),
      ),
      body: InteractiveViewer(
        maxScale: 4,
        minScale: 1,
        clipBehavior: Clip.none,
        panEnabled: true,
        child:    PageView.builder(
          controller: pageController,
          itemCount: widget.imageUrl.length,
          onPageChanged: (value) {
            setState(() {
              widget.selectIndex = value;
              pageController.jumpToPage(value);
              scrollToThumbnail(value);
            });
          },
          itemBuilder: (context, index) {

            return   widget.getImageUrl(widget.imageUrl[index]).contains("mp4") ||
                widget.getImageUrl(widget.imageUrl[index]).contains("mp3")?FullVideoPlayer( widget.getImageUrl(widget.imageUrl[index])):

              CachedNetworkImage(
              fadeInDuration: Duration(milliseconds:300),
              fadeOutDuration: Duration(milliseconds: 100),
              memCacheWidth: 300,
              // Decode image at 300px width for efficiency
              memCacheHeight: 100,
              // Decode image at 200px height for efficiency
              imageUrl:widget.getImageUrl(widget.imageUrl[index]),
              imageBuilder:
                  (context, imageProvider) => Container(
                height: 300,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: imageProvider, // provides the loaded image
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                  ), // customize how image fits inside container
                  // You can also add colorFilter or other DecorationImage properties here
                ),
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 500),
                  child: Container(
                    key: ValueKey<String>(widget.getImageUrl(widget.imageUrl[index])),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.transparent
                            ]
                        )
                    ),
                  ),
                ),
              ),

              progressIndicatorBuilder: (context, url, downloadProgress) => Center(
                child: CircularProgressIndicator(

                ),
              ),
              // key: ValueKey(imageUrl),
              errorWidget: (context, url, error) {
                // Custom error handling logic
                return Center(
                  child: AppText(
                    text: "Property Unavailable",
                    style: AppTextStyle.medium,
                    textSize: 14.0,
                  ),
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
            );


            //   NetworkImageWidget(
            //   fit: BoxFit.contain,
            //   imageUrl:  widget.getImageUrl(widget.imageUrl[index]),
            //   firstName: "Property Unavailable",
            //   errorWidget: Center(
            //     child: AppText(
            //       text: "Property Unavailable",
            //       style: AppTextStyle.medium,
            //       textSize: 14.0,
            //     ),
            //   ),
            //   loadingWidget: Column(
            //     crossAxisAlignment: CrossAxisAlignment.center,
            //     mainAxisAlignment: MainAxisAlignment.center,
            //     children: [
            //       SvgPicture.asset(AssetsImage.buildingLoading, width: 300),
            //       commonVerticalSpace(0.02),
            //       CircularProgressIndicator(color: AppColors.gray20Color),
            //     ],
            //   ),
            // );


          },
        ),
      ),
    );
  }
}
