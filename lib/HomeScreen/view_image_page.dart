import 'package:cached_network_image/cached_network_image.dart';

import '../AppUtils/app_export_file.dart';

class ViewImagePage<T> extends StatefulWidget {
  final List<T> imageUrl;
  final bool isDashBoard;
  final String name;
  final String type;
  final String status;
  final String Function(T) getImageUrl; // function to extract mediaUrl from T

  const ViewImagePage({
    required this.imageUrl,
    required this.isDashBoard,
    required this.name,
    required this.getImageUrl,
    required this.status,
    required this.type,
    super.key,
  });

  @override
  State<ViewImagePage<T>> createState() => _ViewImagePageState<T>();
}
// class _ViewImagePageState<T> extends State<ViewImagePage<T>> {
//   int selectPage = 0;
//   final PageController _pageController = PageController(
//     initialPage: 0,
//     keepPage: true,
//     viewportFraction: 1.0,
//   );
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final maxHeight = constraints.maxHeight; // Gets parent 400px
//         final maxWidth = constraints.maxWidth;
//
//         return SizedBox(
//           height: maxHeight, // ✅ Forces full height
//           width: maxWidth,
//           child: InteractiveViewer(
//             clipBehavior: Clip.none,
//             panEnabled: false,
//             maxScale: 4.0,
//             minScale: 1.0,
//             child: Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 // ✅ PageView - Full screen coverage
//                 _buildPageView(maxHeight),
//
//                 // Page indicator dots
//                 Positioned(
//                   bottom: 25,
//                   left: 0,
//                   right: 0,
//                   child: widget.imageUrl.isEmpty
//                       ? SizedBox.shrink()
//                       : CustomThreeDotPage(
//                     pageController: _pageController,
//                     height: 10,
//                     itemLength: widget.imageUrl.length,
//                     selectColor: Color(0xFFE9E9E9),
//                     selectPage: selectPage,
//                     unselectColor: Color(0xFFE9E9E9),
//                   ),
//                 ),
//
//                 // Page counter
//                 Positioned(
//                   right: widget.isDashBoard ? 10 : 30,
//                   bottom: 20,
//                   child: Container(
//                     width: 60,
//                     height: 30,
//                     alignment: Alignment.center,
//                     decoration: BoxDecoration(
//                       color: AppColors.whiteColor.withOpacity(0.9),
//                       borderRadius: BorderRadius.circular(11),
//                     ),
//                     child: AppText(
//                       text: "${selectPage + 1}/${widget.imageUrl.length}",
//                       textSize: 14.0,
//                       color: AppColors.blackColor,
//                       style: AppTextStyle.medium,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   /// ✅ Builds PageView with proper tap handling
//   Widget _buildPageView(double maxHeight) {
//     Widget pageView = PageView.builder(
//       itemCount: widget.imageUrl.length,
//       onPageChanged: (value) {
//         selectPage = value;
//         setState(() {});
//       },
//       controller: _pageController,
//       itemBuilder: (context, itemIndex) => _buildDashboardImage(itemIndex, maxHeight),
//     );
//
//     // Add GestureDetector based on type
//     if (widget.type == "homeDetail") {
//       pageView = GestureDetector(
//         onTap: () => _navigateToFullMedia(fullMediaDashboardRoute),
//         child: pageView,
//       );
//     }
//     else if (widget.type != "dashboard") {
//       pageView = GestureDetector(
//         onTap: () => _navigateToFullMedia(fullMediaRoute),
//         child: pageView,
//       );
//     }
//     else {
//       // Dashboard type - add "Active" badge
//       pageView = PageView.builder(
//         itemCount: widget.imageUrl.length,
//         onPageChanged: (value) {
//           selectPage = value;
//           setState(() {});
//         },
//         controller: _pageController,
//         itemBuilder: (context, itemIndex) => _buildDashboardImage(itemIndex, maxHeight),
//       );
//     }
//
//     return pageView;
//   }
//
//   /// ✅ Single image builder - FULL HEIGHT
//   Widget _buildImageItem(int itemIndex, double maxHeight) {
//     return SizedBox(
//       height: maxHeight, // ✅ Full parent height
//       width: double.infinity,
//       child: CachedNetworkImage(
//         memCacheWidth: 400,
//         memCacheHeight: maxHeight.toInt(), // ✅ Full height cache
//         imageUrl: widget.getImageUrl(widget.imageUrl[itemIndex]),
//         imageBuilder: (context, imageProvider) => Container(
//           height: maxHeight,
//           width: double.infinity,
//           decoration: BoxDecoration(
//             image: DecorationImage(
//               image: imageProvider,
//               fit: BoxFit.cover, // ✅ Covers entire area
//               alignment: Alignment.center,
//             ),
//           ),
//         ),
//         progressIndicatorBuilder: (context, url, downloadProgress) =>
//             Center(child: CircularProgressIndicator()),
//         errorWidget: (context, url, error) => SizedBox(
//           height: maxHeight,
//           width: double.infinity,
//           child: Image.asset(
//             AssetsImage.noImageFount,
//             fit: BoxFit.cover,
//             width: double.infinity,
//             height: maxHeight,
//           ),
//         ),
//         fit: BoxFit.cover,
//         alignment: Alignment.center,
//       ),
//     );
//   }
//
//   /// ✅ Dashboard image with "Active" badge
//   Widget _buildDashboardImage(int itemIndex, double maxHeight) {
//     return SizedBox(
//       height: maxHeight,
//       width: double.infinity,
//       child: Stack(
//         children: [
//           _buildImageItem(itemIndex, maxHeight), // Same image logic
//
//           // // Active badge
//           // Positioned(
//           //   right: 5,
//           //   top:
//           // 10,
//           //   child: Container(
//           //     padding: EdgeInsets.all(8),
//           //     decoration: BoxDecoration(
//           //       color: AppColors.redColor,
//           //       borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
//           //     ),
//           //     child: AppText(
//           //       text: widget.status,
//           //       style: AppTextStyle.medium,
//           //       textSize: 14.0,
//           //       color: AppColors.whiteColor,
//           //     ),
//           //   ),
//           // ),
//         ],
//       ),
//     );
//   }
//
//   /// Navigate to full media
//   void _navigateToFullMedia(String routeName) {
//     Navigator.pushNamed(
//       context,
//       routeName,
//       arguments: {
//         "media": widget.imageUrl,
//         "index": selectPage,
//         "name": widget.name,
//       },
//     );
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }
// }

class _ViewImagePageState<T> extends State<ViewImagePage<T>> {
  int selectPage = 0;
  final PageController _pageController = PageController(
    initialPage: 0,
    keepPage: true,
    viewportFraction: 1,
  );

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      clipBehavior: Clip.none,
      panEnabled: false,
      // enable panning to allow zoom + drag interaction
      maxScale: 4,
      minScale: 1,

      child: Stack(
        children: [
          widget.type == "homeDetail"
              ? GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    fullMediaDashboardRoute,
                    arguments: {
                      "media": widget.imageUrl,
                      "index": selectPage,
                      "name": widget.name,
                    },
                  );
                },
                child: PageView.builder(
                  itemCount: widget.imageUrl.length,
                  onPageChanged: (value) {
                    selectPage = value;
                    setState(() {});
                  },
                  controller: _pageController,
                  itemBuilder: (BuildContext context, int itemIndex) {
                    // return Image.network( widget.getImageUrl(widget.imageUrl[itemIndex],
                    //
                    //
                    // )
                    // ,
                    //   fit:  BoxFit.cover,
                    //
                    //       errorBuilder: (context, url, error) {
                    //         // Custom error handling logic
                    //         return Center(
                    //           child: AppText(
                    //             text: "Property Unavailable",
                    //             style: AppTextStyle.medium,
                    //             textSize: 14.0,
                    //           ),
                    //         );
                    //       },
                    //
                    // );
                    return CachedNetworkImage(
                      // fadeInDuration: Duration(milliseconds:300),
                      // fadeOutDuration: Duration(milliseconds: 100),
                      memCacheWidth: 300,
                      // Decode image at 300px width for efficiency
                      memCacheHeight: 100,
                      // Decode image at 200px height for efficiency
                      imageUrl: widget.getImageUrl(widget.imageUrl[itemIndex]),
                      imageBuilder:
                          (context, imageProvider) => Container(
                            height: 300,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image:
                                    imageProvider, // provides the loaded image
                                fit: BoxFit.cover,
                                alignment: Alignment.center,
                              ), // customize how image fits inside container
                              // You can also add colorFilter or other DecorationImage properties here
                            ),
                            child: AnimatedSwitcher(
                              duration: Duration(milliseconds: 500),
                              child: Container(
                                key: ValueKey<String>(
                                  widget.getImageUrl(
                                    widget.imageUrl[itemIndex],
                                  ),
                                ),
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
                  },
                ),
              )
              : widget.type != "dashboard"
              ? GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    fullMediaRoute,
                    arguments: {
                      "media": widget.imageUrl,
                      "index": selectPage,
                      "name": widget.name,
                    },
                  );

                  // Navigator.pushNamed(
                  //       context,
                  //       fullMediaDashboardRoute,
                  //       arguments: {
                  //         "media": widget.imageUrl,
                  //         "index": selectPage,
                  //         "name": widget.name,
                  //       },
                  //     );
                },
                child: PageView.builder(
                  itemCount: widget.imageUrl.length,
                  onPageChanged: (value) {
                    selectPage = value;
                    setState(() {});
                  },
                  controller: _pageController,
                  itemBuilder: (BuildContext context, int itemIndex) {
                    // return Image.network( widget.getImageUrl(widget.imageUrl[itemIndex],
                    //
                    //
                    // )
                    // ,
                    //   fit:  BoxFit.cover,
                    //
                    //       errorBuilder: (context, url, error) {
                    //         // Custom error handling logic
                    //         return Center(
                    //           child: AppText(
                    //             text: "Property Unavailable",
                    //             style: AppTextStyle.medium,
                    //             textSize: 14.0,
                    //           ),
                    //         );
                    //       },
                    //
                    // );

                    return CachedNetworkImage(
                      // fadeInDuration: Duration(milliseconds:300),
                      // fadeOutDuration: Duration(milliseconds: 100),
                      memCacheWidth: 300,
                      // Decode image at 300px width for efficiency
                      memCacheHeight: 100,
                      // Decode image at 200px height for efficiency
                      imageUrl: widget.getImageUrl(widget.imageUrl[itemIndex]),
                      imageBuilder:
                          (context, imageProvider) => Container(
                            height: 300,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image:
                                    imageProvider, // provides the loaded image
                                fit: BoxFit.cover,
                                alignment: Alignment.center,
                              ), // customize how image fits inside container
                              // You can also add colorFilter or other DecorationImage properties here
                            ),
                            child: AnimatedSwitcher(
                              duration: Duration(milliseconds: 500),
                              child: Container(
                                key: ValueKey<String>(
                                  widget.getImageUrl(
                                    widget.imageUrl[itemIndex],
                                  ),
                                ),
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
                        return Image.asset(
                          AssetsImage.noImageFount,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 300,
                        );
                      },
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                    );
                  },
                ),
              )
              : PageView.builder(
                itemCount: widget.imageUrl.length,
                onPageChanged: (value) {
                  selectPage = value;
                  setState(() {});
                },
                controller: _pageController,
                itemBuilder: (BuildContext context, int itemIndex) {
                  return Stack(
                    children: [
                      CachedNetworkImage(
                        // fadeInDuration: Duration(milliseconds:300),
                        // fadeOutDuration: Duration(milliseconds: 100),
                        memCacheWidth: 300,
                        // Decode image at 300px width for efficiency
                        memCacheHeight: 100,
                        // Decode image at 200px height for efficiency
                        imageUrl: widget.getImageUrl(
                          widget.imageUrl[itemIndex],
                        ),
                        imageBuilder:
                            (context, imageProvider) => Container(
                              height: 300,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image:
                                      imageProvider, // provides the loaded image
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                ), // customize how image fits inside container
                                // You can also add colorFilter or other DecorationImage properties here
                              ),
                              child: AnimatedSwitcher(
                                duration: Duration(milliseconds: 500),
                                child: Container(
                                  key: ValueKey<String>(
                                    widget.getImageUrl(
                                      widget.imageUrl[itemIndex],
                                    ),
                                  ),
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
                            child: Image.asset(
                              AssetsImage.noImageFount,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 300,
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
                      ),
                    ],
                  );
                },
              ),

          Positioned(
            bottom: 25,
            left: 0,
            right: 0,
            child:
                widget.imageUrl.isEmpty
                    ? SizedBox()
                    : CustomThreeDotPage(
                      pageController: _pageController,
                      height: 10,
                      itemLength: widget.imageUrl.length,
                      selectColor: Color(0xFFE9E9E9),
                      selectPage: selectPage,
                      unselectColor: Color(0xffE9E9E9),
                    ),
          ),
          Positioned(
            right: widget.isDashBoard == false ? 30 : 10,
            bottom: 20,
            child: Container(
              width: 60,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.rectangle,
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(11),
              ),
              child: AppText(
                text: "${selectPage + 1}/${widget.imageUrl.length}",
                textSize: 14.0,
                style: AppTextStyle.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
