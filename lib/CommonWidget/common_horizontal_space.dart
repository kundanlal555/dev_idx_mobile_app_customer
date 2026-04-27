import 'package:flutter/material.dart';
import '../AppUtils/app_constant.dart';

Widget commonHorizontalSpace(double horizontalSpace) {
  return SizedBox(
    width: MediaQuery.of(navigatorGlobalKey.currentState!.context).size.width *
        horizontalSpace,
  );
}