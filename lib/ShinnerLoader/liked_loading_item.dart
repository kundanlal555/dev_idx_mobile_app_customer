import '../../ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class LikedLoadingItem extends StatelessWidget {
  const LikedLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.zero,

      itemCount: 20,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(4.0),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              borderRadius: BorderRadius.all(Radius.circular(10)),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.2),
                  spreadRadius: 2,
                  blurRadius: 2,
                  offset: Offset(0, 3), // changes position of shadow
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 160,
                  height: 150,
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: SvgPicture.asset(AssetsImage.buildingLoading,
                  fit: BoxFit.contain,),
                ),
                commonHorizontalSpace(0.03),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        commonVerticalSpace(0.01),
                        Align(
                          alignment: Alignment.topRight,
                          child: ShimmerWidget.rectangular(
                            height: 25,
                            width: MediaQuery.of(context).size.width / 7.2,
                          ),
                        ),
                        commonVerticalSpace(0.01),
                        // InkWell(
                        //   onTap: () {
                        //     favouriteController.setLikeAPI(
                        //       favouriteController
                        //           .favouriteList[index]
                        //           .id ??
                        //           "",
                        //       index,
                        //     );
                        //   },
                        //   child: Align(
                        //     alignment: Alignment.topRight,
                        //     child:
                        //     favouriteController
                        //         .favouriteList[index]
                        //         .like ==
                        //         true
                        //         ? SvgPicture.asset(
                        //       AssetsImage
                        //           .likedSvgIcon,
                        //       height: 20.0,
                        //       width: 20.0,
                        //       color:
                        //       favouriteController
                        //           .favouriteList[index]
                        //           .like ==
                        //           true
                        //           ? AppColors
                        //           .redColor
                        //           : null,
                        //       // color:
                        //       //     Theme.of(context).iconTheme.color,
                        //       allowDrawingOutsideViewBox:
                        //       true,
                        //     )
                        //         : SvgPicture.asset(
                        //       AssetsImage
                        //           .likedOutlinedSvgIcon,
                        //       height: 20.0,
                        //       width: 20.0,
                        //       allowDrawingOutsideViewBox:
                        //       true,
                        //       color:
                        //       Theme.of(
                        //         context,
                        //       ).iconTheme.color,
                        //     ),
                        //   ),
                        // ),
                        ShimmerWidget.rectangular(
                          height: 20,
                          width: MediaQuery.of(context).size.width / 2.2,
                        ),
                        commonVerticalSpace(0.01),

                        Row(
                          children: [
                            ShimmerWidget.rectangular(
                              height: 30,
                              width: MediaQuery.of(context).size.width / 7.2,
                            ),
                            commonHorizontalSpace(0.02),
                            ShimmerWidget.rectangular(
                              height: 30,
                              width: MediaQuery.of(context).size.width / 7.2,
                            ),
                            commonHorizontalSpace(0.02),
                            ShimmerWidget.rectangular(
                              height: 30,
                              width: MediaQuery.of(context).size.width / 7.2,
                            ),
                          ],
                        ),
                        commonVerticalSpace(0.01),
                        ShimmerWidget.rectangular(
                          height: 20,
                          width: MediaQuery.of(context).size.width / 2.2,
                        ),
                        commonVerticalSpace(0.02),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );


  }
}
