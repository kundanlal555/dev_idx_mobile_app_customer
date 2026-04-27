import '../AppUtils/app_export_file.dart';

class LineDivider extends StatelessWidget {
  String title;

  LineDivider({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 5),
      child: Row(
        children: [
          Expanded(
            child: Container(
              margin: EdgeInsets.only(right: 10),
              height: 1,
              color:
                  Theme.of(
                            navigatorGlobalKey.currentState!.context,
                          ).brightness ==
                          Brightness.dark
                      ?      Colors.black12
                      : Color(0xffEEEEEE)

            ),
          ),

          AppText(
            text: title,
            style: AppTextStyle.title,
            textSize: 15.0,
            color: Color(0xff757575),
          ),

          Expanded(
            child: Container(
              margin: EdgeInsets.only(left: 10),
              height: 1,
                color:
                Theme.of(
                  navigatorGlobalKey.currentState!.context,
                ).brightness ==
                    Brightness.dark
                    ?      Colors.black12
                    : Color(0xffEEEEEE)
            ),
          ),
        ],
      ),
    );
  }
}
