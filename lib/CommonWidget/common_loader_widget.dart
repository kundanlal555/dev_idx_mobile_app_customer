
// ignore_for_file: must_be_immutable
import 'package:flutter/material.dart';
import '../CommonWidget/custom_text_page.dart';
import '../AppUtils/app_colors.dart';
class LoadingWidget extends StatelessWidget {
  int val;

  LoadingWidget(  this.val, {super.key,});


  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 80,
          width: 80,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            value: val / 100,
            backgroundColor: AppColors.grayTextColor,
          ),
        ),

        AppText(text:'$val %' )

      ],
    );
  }
}