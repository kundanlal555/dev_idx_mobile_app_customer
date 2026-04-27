import 'package:idx_client_app/AppUtils/app_style.dart';

import '../AppUtils/app_export_file.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerWidget extends StatelessWidget {
  final double width, height;
  final ShapeBorder shapeBorder;

   ShimmerWidget.rectangular(
      {super.key, required this.height, this.width = double.infinity})
      : shapeBorder =  RoundedRectangleBorder(
    borderRadius: BorderRadiusGeometry.circular(AppStyle.borderRadiusButton)
  );

  const ShimmerWidget.circular(
      {super.key, required this.height, this.width = double.infinity})
      : shapeBorder = const CircleBorder();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor:Theme.of(context).scaffoldBackgroundColor!=AppColors.blackColor?
      
      AppColors.gray600Color.withOpacity(0.2): AppColors.gray600Color,
      highlightColor: Color(0xffE0e0E0),
      child: Container(
          width: width,
          height: height,
          decoration:
          ShapeDecoration(shape: shapeBorder, color: Color(0xffE0e0E0),)),
    );
  }
}
