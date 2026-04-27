import '../AppUtils/app_export_file.dart';
import '../AppUtils/app_style.dart';

void showLoadingDialog() {
  showDialog(
    context: navigatorGlobalKey.currentState!.context,
    barrierDismissible: false, // Prevent closing on tap outside
    barrierColor: Theme.of(
      navigatorGlobalKey.currentState!.context,
    ).scaffoldBackgroundColor.withAlpha(230), // Semi-transparen
    builder: (BuildContext context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      );
    },
  );
}

void showValidationDialog(String message, {VoidCallback? onClick}) {
  final context = navigatorGlobalKey.currentState!.context;
  FocusScope.of(context).unfocus();

  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Theme.of(context).scaffoldBackgroundColor.withAlpha(250),
    builder:
        (_) => Scaffold(

          appBar: PreferredSize(
            preferredSize: Size.fromHeight(kToolbarHeight),
            child: Container(
              margin: EdgeInsets.only(left: 20),
              child: AppBar(
                backgroundColor: AppColors.transparentColor,
                centerTitle: true,
                leadingWidth: 35,
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context, false),
                  child: CircleAvatar(
                    minRadius: 35,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    child: Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Icon(Icons.arrow_back_ios, size: 15,color: Theme.of(context).iconTheme.color,),
                    ),
                  ),
                ),
              ),
            ),
          ),
          backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
          bottomNavigationBar: _buildActionButtons(context, onClick),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  commonVerticalSpace(0.02),
                  Center(
                    child: SvgPicture.asset(
                      AssetsImage.robotErrorPage,
                      width: 150,
                      height: 200,
                      color: Theme.of(context).iconTheme.color
                    ),
                  ),
                  commonVerticalSpace(0.07),
                  Center(
                    child: AppText(
                      text: message,
                      textSize: 21.0,
                      lineHeight: 1.4,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.title,
                    ),
                  ),
                  commonVerticalSpace(0.015),
                  Center(
                    child: AppText(
                      text:
                          "The Page you are looking for couldn't be loaded.Please check you internet connection or try again later",
                      // Use dynamic message
                      lineHeight: 1.5,
                      textSize: 16.0,
                      style: AppTextStyle.regular,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
  );
}

Widget _buildActionButtons(BuildContext context, VoidCallback? onClick) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final iconColor = isDark ? AppColors.blackColor : AppColors.whiteColor;

  return SizedBox(
    width: double.maxFinite,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          height: AppStyle.heightButton,
          child: ElevatedButton(
            onPressed: ()
            {
              Navigator.pop(context);
              onClick?.call();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.refresh, size: 20, color: iconColor),
                commonHorizontalSpace(0.03),
                Text(
                  "Try Again",
                  style: Theme.of(
                    context,
                  ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                ),
              ],
            ),
          ),
        ),
        commonVerticalSpace(0.01),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          height: AppStyle.heightButton,
          child: ElevatedButton(
            onPressed:
                () => Navigator.pushNamedAndRemoveUntil(
                  navigatorGlobalKey.currentState!.context,
                  arguments: {"selectTable": "Home"},
                  HomeRoute,
                  (Route<dynamic> route) => false,
                ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.home, size: 20, color: iconColor),
                commonHorizontalSpace(0.03),
                Text(
                  "Go Back Home",
                  style: Theme.of(
                    context,
                  ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                ),
              ],
            ),
          ),
        ),
        commonVerticalSpace(0.08),
      ],
    ),
  );
}

// void showValidationDialog(String message) {
//   FocusScope.of(navigatorGlobalKey.currentState!.context).unfocus();
//   showDialog(
//     context: navigatorGlobalKey.currentState!.context,
//     barrierDismissible: false, // Prevent closing on tap outside
//     barrierColor: Theme.of(
//       navigatorGlobalKey.currentState!.context,
//     ).scaffoldBackgroundColor.withAlpha(250), // Semi-transparent background
//     builder: (BuildContext context) {
//       return Scaffold(
//         appBar: PreferredSize(
//           preferredSize: Size.fromHeight(kToolbarHeight),
//           child: Container(
//             margin: EdgeInsets.only(left: 20),
//             child: AppBar(
//               backgroundColor: AppColors.transparentColor,
//               centerTitle: true,
//               leadingWidth: 35,
//
//               leading: GestureDetector(
//                 onTap: () {
//                   Navigator.pop(navigatorGlobalKey.currentState!.context, false);
//                 },
//                 child: CircleAvatar(
//                   minRadius: 35,
//
//                   backgroundColor:
//                   Theme
//                       .of(
//                     navigatorGlobalKey.currentState!.context,
//                   )
//                       .scaffoldBackgroundColor,
//                   child: Padding(
//                     padding: EdgeInsets.only(left: 5),
//                     child: Icon(
//                       Icons.arrow_back_ios,
//                       color:
//                       Theme
//                           .of(
//                         navigatorGlobalKey.currentState!.context,
//                       )
//                           .iconTheme
//                           .color,
//                       size: 15,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         backgroundColor: Colors.grey[100],
//         bottomNavigationBar: _buildActionButtons(context),
//         body: SafeArea(
//
//           child: Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 commonVerticalSpace(0.02),
//                 Center(
//                   child: SvgPicture.asset(
//                     AssetsImage.robotErrorPage,
//                     width: 150,
//                     height: 200,
//                   ),
//                 ),
//                 commonVerticalSpace(0.07),
//                 AppText(
//                   text: errorTitle,
//                   textSize: 21.0,
//                   style: AppTextStyle.title,
//                 ),
//                 commonVerticalSpace(0.012),
//                 Center(
//                   child: AppText(
//                     text: "The Page you are looking for couldn't be loaded.Please check you internet connection or try again later",
//                     lineHeight: 1.5,
//                     textSize: 16.0,
//                     style: AppTextStyle.regular,
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//       // return Column(
//       //   crossAxisAlignment: CrossAxisAlignment.center,
//       //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       //   children: [
//       //     commonVerticalSpace(0.01),
//       //     Column(
//       //       children: [
//       //         commonVerticalSpace(0.02),
//       //         Center(
//       //           child: SvgPicture.asset(
//       //             AssetsImage.errorIconSvg,
//       //             width: 75,
//       //             height: 75,
//       //           ),
//       //         ),
//       //
//       //         commonVerticalSpace(0.02),
//       //         Material(
//       //           child: AppText(
//       //             text: "Error",
//       //             textSize: 20.0,
//       //             style: AppTextStyle.extraBold,
//       //           ),
//       //         ),
//       //         commonVerticalSpace(0.02),
//       //         Padding(
//       //           padding: const EdgeInsets.only(left: 40, right: 40),
//       //           child: Material(
//       //             child: AppText(
//       //               text: message,
//       //               textSize: 18.0,
//       //               style: AppTextStyle.regular,
//       //               lineHeight: 1.5,
//       //               textAlign: TextAlign.center,
//       //             ),
//       //           ),
//       //         ),
//       //         commonVerticalSpace(0.1),
//       //       ],
//       //     ),
//       //     Material(
//       //       child: SizedBox(
//       //         width: MediaQuery.of(context).size.width * 0.5,
//       //         height: 54,
//       //         child: ElevatedButton(
//       //           onPressed: () {
//       //             Navigator.pop(context);
//       //           },
//       //           child: Text(
//       //             "Retry",
//       //             style: Theme.of(
//       //               context,
//       //             ).elevatedButtonTheme.style?.textStyle?.resolve({}),
//       //           ),
//       //         ),
//       //       ),
//       //     ),
//       //   ],
//       // );
//     },
//   );
//   Widget _buildActionButtons(BuildContext context) {
//     return SizedBox(
//       width: double.maxFinite,
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           SizedBox(
//             width: MediaQuery
//                 .of(context)
//                 .size
//                 .width * 0.9,
//             height: AppStyle.heightButton,
//             child: ElevatedButton(
//               onPressed: onClick,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.refresh,
//                     size: 20,
//                     color:
//                     AppColors.whiteColor == Theme
//                         .of(context)
//                         .brightness
//                         ? AppColors.blackColor
//                         : AppColors.whiteColor,
//                   ),
//                   commonHorizontalSpace(0.03),
//                   Text(
//                     "Try Again",
//                     style: Theme
//                         .of(
//                       context,
//                     )
//                         .elevatedButtonTheme
//                         .style
//                         ?.textStyle
//                         ?.resolve({}),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           commonVerticalSpace(0.01),
//           SizedBox(
//             width: MediaQuery
//                 .of(context)
//                 .size
//                 .width * 0.9,
//             height: AppStyle.heightButton,
//             child: ElevatedButton(
//               onPressed: () {
//                 Navigator.pushNamedAndRemoveUntil(
//                   navigatorGlobalKey.currentState!.context,
//                   HomeRoute,
//                       (route) => false,
//                 );
//               },
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.home,
//                     size: 20,
//                     color:
//                     AppColors.whiteColor == Theme
//                         .of(context)
//                         .brightness
//                         ? AppColors.blackColor
//                         : AppColors.whiteColor,
//                   ),
//                   commonHorizontalSpace(0.03),
//                   Text(
//                     "Go Back Home",
//                     style: Theme
//                         .of(
//                       context,
//                     )
//                         .elevatedButtonTheme
//                         .style
//                         ?.textStyle
//                         ?.resolve({}),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           commonVerticalSpace(0.08),
//         ],
//       ),
//     );
//   }
// }

void showLoadingClose() {
  Navigator.pop(navigatorGlobalKey.currentState!.context);
}
