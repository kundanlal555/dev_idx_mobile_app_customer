import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'AppUtils/app_colors.dart';
import 'AppUtils/app_image.dart';
import 'CommonWidget/custom_text_page.dart';

class GoogleMapMarker extends StatelessWidget {
  final String name;
  const GoogleMapMarker(this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140.0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 140.0,
            height: 40.0,
            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0.0, 8.0, 0.0, 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SvgPicture.asset(
                      AssetsImage.dummyApartmentSvgIcon,
                      height: 25.0,
                      width: 25.0,
                      allowDrawingOutsideViewBox: true,
                      color: AppColors.blackColor,
                    ),
                    AppText(
                      text: "\$$name",
                      textSize: 15.0,
                      style: AppTextStyle.medium,
                      color: AppColors.blackColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

