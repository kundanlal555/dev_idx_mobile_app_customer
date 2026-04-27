import '../AppUtils/app_export_file.dart';
import 'shimmer_widget.dart';

class BuildingLoadingItem extends StatelessWidget {
  const BuildingLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        commonVerticalSpace(0.02),
        Padding(
          padding: EdgeInsets.only(left: 15, right: 15, bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  ShimmerWidget.rectangular(height: 25,width: 60,),
                  commonHorizontalSpace(0.025),
                  ShimmerWidget.rectangular(height: 25,width: 120,),
                ],
              ),
              ShimmerWidget.rectangular(height: 25,width: 80,),
            ],
          ),
        ),
        commonVerticalSpace(0.002),
        SizedBox(
          width: double.infinity,
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(AssetsImage.buildingLoading,
              width: 300,
              ),
              commonVerticalSpace(0.02),
              CircularProgressIndicator(color: AppColors.gray20Color),
            ],
          ),
        ),
        // Image.asset(AssetsImage.imageIcon),
        commonVerticalSpace(0.01),
        Padding(
          padding: EdgeInsets.only(left: 12, right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [


                  Row(
                    children: [
                      SvgPicture.asset(
                        AssetsImage.likedOutlinedSvgIcon,
                        height: 20.0,
                        width: 20.0,
                        allowDrawingOutsideViewBox: true,
                        color:
                        Theme.of(context).iconTheme.color,
                      ),
                      commonHorizontalSpace(0.05),
                      SvgPicture.asset(
                        AssetsImage.shareSvgIcon,
                        height: 20.0,
                        width: 20.0,
                        color:
                            Theme.of(
                              navigatorGlobalKey.currentState!.context,
                            ).iconTheme.color,
                        allowDrawingOutsideViewBox: true,
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 230,
                    child:   ShimmerWidget.rectangular(height: 20),
                  ),
                ],
              ),

              commonVerticalSpace(0.01),
              ShimmerWidget.rectangular(height: 20),

              commonVerticalSpace(0.01),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  ShimmerWidget.rectangular(height: 30,width: 100,),

                  commonHorizontalSpace(0.04),
                  ShimmerWidget.rectangular(height: 30,width: 100,),
                  commonHorizontalSpace(0.04),
                  ShimmerWidget.rectangular(height: 30,width: 100,),
                ],
              ),
              commonVerticalSpace(0.035),
            ],
          ),
        ),
      ],
    );
  }
}
