import 'package:flutter_slidable/flutter_slidable.dart';

import '../AppUtils/app_export_file.dart';

class CommonSlidableWidget extends StatelessWidget {
  final String name;
  final VoidCallback? voidCallback;
  final IconData icon;
  final Color? color;
  final Color? iconColor;
  const CommonSlidableWidget({
    super.key,
    required this.name,
    this.voidCallback,
    required this.icon,
    this.iconColor,
    this.color
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        child: Container(

          decoration: BoxDecoration(
            color: color??       Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).appBarTheme.backgroundColor,
            borderRadius: BorderRadius.circular(0),
          ),
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor??Theme.of(context).textTheme.titleMedium!.color)
            ],
          ),
        ),
        onTap: () {
          Slidable.of(context)!.close();
          voidCallback?.call();
        },
      ),
    );
  }
}
