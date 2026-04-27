import 'package:flutter/cupertino.dart';


import '../AppUtils/app_colors.dart';
import 'custom_text_page.dart';

class CommonTaberWidget extends StatelessWidget {
  List<dynamic> headingTitle = [];
  String selectHeading = "";
  final void Function(int index, String tab) onTabTap;

  CommonTaberWidget({
    required this.headingTitle,
    required this.onTabTap,
    required this.selectHeading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
      alignment: Alignment.center,
      margin: const EdgeInsets.symmetric(vertical: 1, horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.03),
        color: AppColors.backgroundColor,
      ),


      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: headingTitle.length,
        padding: EdgeInsets.zero,

        itemBuilder: (BuildContext context, int index) {
          return     GestureDetector(
            onTap: () => onTabTap(index, headingTitle[index]),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(7),
              margin: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.03),
                color: headingTitle[index]==(selectHeading)
                    ? AppColors.redColor
                    : null,
              ),
              child: Center(
                child: AppText(
                  text: headingTitle[index],
                  color: headingTitle[index]==(selectHeading)
                      ? AppColors.backgroundColor
                      : AppColors.blackColor,
                  textSize: 17.0,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
