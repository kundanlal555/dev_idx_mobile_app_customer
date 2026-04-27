import '../AppUtils/app_export_file.dart';

class CommonSvgPictureWidget extends StatelessWidget {
  final double width;
  final double height;
  final String image;
  final Color color;

  const CommonSvgPictureWidget({
    super.key,
    required this.width,
    required this.height,
    required this.image,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: SvgPicture.asset(image, color: color,


      ),
    );
  }
}
