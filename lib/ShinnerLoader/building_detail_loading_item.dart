import '../../ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class BuildingDetailLoadingItem extends StatelessWidget {
  const BuildingDetailLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Container(
        //   decoration: BoxDecoration(
        //     color: Theme.of(context).scaffoldBackgroundColor,
        //     boxShadow: [
        //       BoxShadow(
        //         color: AppColors.charcoalGrayColor.withAlpha(50),
        //         blurRadius: 5.0,
        //
        //         offset: Offset(5, 5),
        //       ),
        //     ],
        //   ),
        //
        //   child: Column(
        //     children: [
        //       commonVerticalSpace(0.04),
        //
        //       SizedBox(
        //         width: 450,
        //         child: SvgPicture.asset(AssetsImage.buildingLoading,
        //           width: 450,
        //         ),
        //       ),
        //       // Image.asset(AssetsImage.imageIcon),
        //
        //       Padding(
        //         padding: EdgeInsets.only(left: 12, right: 12),
        //         child: Column(
        //           crossAxisAlignment: CrossAxisAlignment.start,
        //           children: [
        //             Row(
        //               crossAxisAlignment: CrossAxisAlignment.start,
        //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //               children: [
        //                 SizedBox(
        //                   width: 230,
        //                   child: ShimmerWidget.rectangular(height: 20),
        //                 ),
        //
        //                 Row(
        //                   children: [
        //                     SvgPicture.asset(
        //                       AssetsImage.likedSvgIcon,
        //                       height: 20.0,
        //                       width: 20.0,
        //                       allowDrawingOutsideViewBox: true,
        //                       color:
        //                       Theme.of(
        //                         navigatorGlobalKey.currentState!.context,
        //                       ).iconTheme.color,
        //                     ),
        //                     commonHorizontalSpace(0.05),
        //                     SvgPicture.asset(
        //                       AssetsImage.shareSvgIcon,
        //                       height: 20.0,
        //                       width: 20.0,
        //                       color:
        //                       Theme.of(
        //                         navigatorGlobalKey.currentState!.context,
        //                       ).iconTheme.color,
        //                       allowDrawingOutsideViewBox: true,
        //                     ),
        //                   ],
        //                 ),
        //               ],
        //             ),
        //
        //             commonVerticalSpace(0.01),
        //             ShimmerWidget.rectangular(height: 20),
        //             commonVerticalSpace(0.01),
        //             ShimmerWidget.rectangular(height: 20),
        //             commonVerticalSpace(0.015),
        //             Row(
        //               crossAxisAlignment: CrossAxisAlignment.start,
        //
        //               children: [
        //                 ShimmerWidget.rectangular(height: 30,width: 110,),
        //
        //                 commonHorizontalSpace(0.04),
        //                 ShimmerWidget.rectangular(height: 30,width: 110,),
        //                 commonHorizontalSpace(0.04),
        //                 ShimmerWidget.rectangular(height: 30,width: 110,),
        //               ],
        //             ),
        //             commonVerticalSpace(0.035),
        //           ],
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        // commonVerticalSpace(0.02),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            commonVerticalSpace(0.01),
            SizedBox(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                      width: 100,
                      child: ShimmerWidget.rectangular(height: 25)),
                  SizedBox(
                      width: 100,
                      child: ShimmerWidget.rectangular(height: 25)),
                ],
              ),
            ),
            commonVerticalSpace(0.01),
            ShimmerWidget.rectangular(height: 30),
            commonVerticalSpace(0.01),
            ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: 4,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (BuildContext context, int index) {
                return  Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: ShimmerWidget.rectangular(height: 30),
                );
              },
            ),
            commonVerticalSpace(0.01),
            ShimmerWidget.rectangular(height: 50),
            commonVerticalSpace(0.01),
            ShimmerWidget.rectangular(height: 50),
            commonVerticalSpace(0.01),
            ShimmerWidget.rectangular(height: 50),

          ],
        )
      ],
    );
  }
}
