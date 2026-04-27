import '../AppUtils/app_export_file.dart';

class CommonPaginationWidget extends StatelessWidget {
  double width, height;

  CommonPaginationWidget({
    required this.height,
    required this.width,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CircularProgressIndicator(),
    );
  }
}
