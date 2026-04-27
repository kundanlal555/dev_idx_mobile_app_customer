import '../AppUtils/app_export_file.dart';

class CommonHeadingText extends StatelessWidget {
  final String name;
  final EdgeInsetsGeometry? padding;
   const CommonHeadingText({required this.name, this.padding,super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding?? EdgeInsets.only( bottom: 10,top: 18),
      child: AppText(text: name,
        textSize: 16.0,
        style: AppTextStyle.medium,


      ),
    );
  }
}
