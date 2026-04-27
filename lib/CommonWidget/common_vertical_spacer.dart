import 'package:flutter/material.dart';


import '../AppUtils/app_constant.dart';


Widget commonVerticalSpace(double verticalHeight) {
  return SizedBox(
    height:
    MediaQuery.of(navigatorGlobalKey.currentState!.context).size.height *
        verticalHeight,
  );
}