import '../AppUtils/app_export_file.dart';

class CommonBoxShadowWidget extends StatelessWidget {
  Widget child;
  double? BorderRadiusCircle;
  Color color;
  EdgeInsetsGeometry ?cPadding;
  EdgeInsetsGeometry ?cMargin;

  CommonBoxShadowWidget({
    required this.child,
    required this.color,
     this.BorderRadiusCircle,
     this.cMargin,
     this.cPadding,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(

      padding: cPadding ?? EdgeInsets.all(15),
      margin: cMargin ?? EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(BorderRadiusCircle?? 8),
      ),
      child: child,
    );
  }
}
