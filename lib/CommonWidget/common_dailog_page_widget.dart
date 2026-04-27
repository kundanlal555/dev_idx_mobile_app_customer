
import '../AppUtils/app_export_file.dart';

class DialogUtils {
  static Future<dynamic> showMyDialog({
    required String title,
    required String subTitle,
    required String submitButtonName,
    required String cancelButtonName,
    required Function onDoneTap,
    required Function onCancelTap,
  }) {
    return showDialog(
      barrierColor: Theme.of(
        navigatorGlobalKey.currentState!.context,
      ).scaffoldBackgroundColor.withOpacity(0.95),
      context: navigatorGlobalKey.currentState!.context,
      builder:
          (_) => Dialog(
            backgroundColor: Colors.transparent,
            child: StatefulBuilder(
              builder: (context, setState) {
                return Container(
                  width: 380,
                  padding: const EdgeInsets.all(15),

                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,

                    borderRadius: const BorderRadius.all(
                      Radius.circular(15.29),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xff000000).withOpacity(0.25),

                        blurRadius: 4,
                        offset: Offset(0, 1), // changes position of shadow
                      ),
                    ],
                  ),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      commonVerticalSpace(0.01),
                      AppText(
                        text: title ?? '',
                        textSize: 20.0,
                        style: AppTextStyle.medium,
                        textAlign: TextAlign.center,
                        lineHeight: 1.5,
                      ),
                      commonVerticalSpace(0.02),
                      AppText(
                        text: subTitle ?? '',
                        textSize: 12.0,
                        style: AppTextStyle.medium,
                        color: const Color(0xff898A8D),
                        textAlign: TextAlign.center,
                        lineHeight: 1.5,
                      ),

                      commonVerticalSpace(0.035),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 45,
                            child: ElevatedButton(
                              style: ButtonStyle(
                                side:
                                    WidgetStateProperty.resolveWith<BorderSide>(
                                      (_) {
                                        return BorderSide.none;
                                      },
                                    ),
                                elevation: MaterialStateProperty.all(0.0),
                                backgroundColor: MaterialStateProperty.all(
                                  const Color(0xffECECEC),
                                ),
                                shape: MaterialStateProperty.all<
                                  RoundedRectangleBorder
                                >(
                                  RoundedRectangleBorder(
                                    // Option 1: Omit side entirely (cleanest, no border)
                                    borderRadius: BorderRadius.circular(40.0),
                                  ),
                                ),
                              ),
                              onPressed: () => onCancelTap(),
                              child: AppText(
                                text: cancelButtonName,
                                textSize: 15.0,
                                color: const Color(0xFF555555),
                                lineHeight: 1.5,
                                style: AppTextStyle.title,
                              ),
                            ),
                          ),

                          SizedBox(
                            width: 140,
                            height: 45,
                            child: ElevatedButton(
                              style: ButtonStyle(
                                elevation: MaterialStateProperty.all<double>(
                                  0.0,
                                ),

                                shape: MaterialStateProperty.all<
                                  RoundedRectangleBorder
                                >(
                                  RoundedRectangleBorder(
                                    side: BorderSide(
                                      color: AppColors.transparentColor,
                                    ),
                                    borderRadius: BorderRadius.circular(40.0),
                                  ),
                                ),
                              ),
                              onPressed: () => onDoneTap(),
                              child: AppText(
                                text: submitButtonName,
                                textSize: 15.0,
                                color:
                                    Theme.of(
                                      context,
                                    ).textTheme.bodyLarge!.color,

                                lineHeight: 1.5,
                                style: AppTextStyle.title,
                              ),
                            ),
                          ),
                        ],
                      ),
                      commonVerticalSpace(0.02),
                    ],
                  ),
                  // child: Stack(
                  //
                  //   children: [
                  //     Column(
                  //       mainAxisSize: MainAxisSize.min,
                  //       // mainAxisAlignment: MainAxisAlignment.spaceAround,
                  //       crossAxisAlignment: CrossAxisAlignment.center,
                  //       children: [
                  //         commonVerticalSpace(0.01),
                  //         AppText(
                  //           text: '${title}',
                  //           textSize: 20.0,
                  //           style: AppTextStyle.medium,
                  //           textAlign: TextAlign.center,
                  //           lineHeight: 1.5,
                  //         ),
                  //         commonVerticalSpace(0.01),
                  //         AppText(
                  //           text: '${subTitle}',
                  //           textSize: 12.0,
                  //           style: AppTextStyle.medium,
                  //           color: Color(0xff898A8D),
                  //           textAlign: TextAlign.center,
                  //           lineHeight: 1.5,
                  //         ),
                  //         commonVerticalSpace(0.01),
                  //         Divider(color: Color(0xffD4D4D4)),
                  //         commonVerticalSpace(0.03),
                  //         // IntrinsicHeight(
                  //         //   child: Row(
                  //         //     crossAxisAlignment: CrossAxisAlignment.center,
                  //         //     mainAxisAlignment: MainAxisAlignment.center,
                  //         //     children: [
                  //         //
                  //         //       InkWell(
                  //         //         onTap: () {
                  //         //           onCancelTap();
                  //         //         },
                  //         //         child: AppText(
                  //         //           text: cancelButtonName,
                  //         //           textSize: 14.0,
                  //         //           color: Color(0xFF555555),
                  //         //           lineHeight: 1.5,
                  //         //           style: AppTextStyle.medium,
                  //         //
                  //         //         ),
                  //         //       ),
                  //         //       commonHorizontalSpace(0.04),
                  //         //       SizedBox(
                  //         //         height: 30,
                  //         //         child: VerticalDivider(
                  //         //           endIndent: 4.0,
                  //         //           indent: 0.2,
                  //         //           color: Color(0xffD4D4D4),
                  //         //           thickness: 2,
                  //         //         ),
                  //         //       ),
                  //         //       commonHorizontalSpace(0.04),
                  //         //       InkWell(
                  //         //         onTap: () {
                  //         //           onDoneTap();
                  //         //         },
                  //         //         child: AppText(
                  //         //           text: submitButtonName,
                  //         //           textSize: 14.0,
                  //         //           lineHeight: 1.5,
                  //         //           fontWeight: FontWeight.w500,
                  //         //         ),
                  //         //       ),
                  //         //       commonHorizontalSpace(0.1),
                  //         //     ],
                  //         //   ),
                  //         // ),
                  //       ],
                  //     ),
                  //     Positioned(
                  //       left: 0,right: 0,
                  //       bottom: -17,
                  //       child: IntrinsicHeight(
                  //         child: Row(
                  //             mainAxisAlignment: MainAxisAlignment.center,
                  //             crossAxisAlignment: CrossAxisAlignment.center,
                  //             children: [
                  //               Column(
                  //                 children: [
                  //                   commonVerticalSpace(0.01),
                  //                   SizedBox(
                  //                     width: 102,
                  //                     height: 36,
                  //                     child: InkWell(
                  //                       onTap: () {
                  //                         onCancelTap();
                  //                       },
                  //                       child: AppText(
                  //                         text: cancelButtonName,
                  //                         textSize: 14.0,
                  //                         color: Color(0xFF555555),
                  //                         lineHeight: 1.5,
                  //                         style: AppTextStyle.medium,
                  //
                  //                       ),
                  //                     ),
                  //                   ),
                  //                 ],
                  //               ),
                  //               SizedBox(
                  //                 height: 50,
                  //                 child: VerticalDivider(
                  //                   endIndent: 4.0,
                  //                   indent: 0.2,
                  //                   color: Color(0xffD4D4D4),
                  //                   thickness: 2,
                  //                 ),
                  //               ),
                  //               Column(
                  //                 children: [
                  //                   commonVerticalSpace(0.01),
                  //                   SizedBox(
                  //                     width: 102,
                  //                     height: 36,
                  //                     child: InkWell(
                  //                       onTap: () {
                  //                         onCancelTap();
                  //                       },
                  //                       child: AppText(
                  //                         text: cancelButtonName,
                  //                         textSize: 14.0,
                  //                         color: Color(0xFF555555),
                  //                         lineHeight: 1.5,
                  //                         style: AppTextStyle.medium,
                  //
                  //                       ),
                  //                     ),
                  //                   ),
                  //                 ],
                  //               ),
                  //             ]),
                  //       ),
                  //     )
                  //   ],
                  // ),
                );
              },
            ),
          ),
    );
  }

  static Future<dynamic> showMessageDialog({
    required String title,
    required String submitButtonName,
    required String cancelButtonName,
    required Function onDoneTap,
    required Function onCancelTap,
  }) {
    return showDialog(
      context: navigatorGlobalKey.currentState!.context,
      builder:
          (_) => Dialog(
            backgroundColor: Colors.transparent,
            child: StatefulBuilder(
              builder: (context, setState) {
                return Container(
                  width: 360,
                  padding: const EdgeInsets.all(15),

                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,

                    borderRadius: const BorderRadius.all(
                      Radius.circular(15.29),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xff000000).withOpacity(0.25),

                        blurRadius: 4,
                        offset: Offset(0, 1), // changes position of shadow
                      ),
                    ],
                  ),

                  // child: Stack(
                  //   children: [
                  //     Column(
                  //       mainAxisSize: MainAxisSize.min,
                  //       crossAxisAlignment: CrossAxisAlignment.center,
                  //       children: [
                  //         commonVerticalSpace(0.01),
                  //         AppText(
                  //           text: title ?? '',
                  //           textSize: 17.0,
                  //           style: AppTextStyle.medium,
                  //           textAlign: TextAlign.center,
                  //           lineHeight: 1.5,
                  //         ),
                  //         commonVerticalSpace(0.01),
                  //         const Divider(color: Color(0xffD4D4D4)),
                  //         commonVerticalSpace(0.03),
                  //         // Increased to make space for buttons outside box
                  //       ],
                  //     ),
                  //
                  //     // Buttons Positioned below
                  //     Positioned(
                  //       left: 0,
                  //       right: 0,
                  //       bottom: -3, // Adjust to match Figma spacing
                  //       child: Row(
                  //         crossAxisAlignment: CrossAxisAlignment.center,
                  //         mainAxisAlignment: MainAxisAlignment.center,
                  //         children: [
                  //           Padding(
                  //             padding: const EdgeInsets.only(
                  //               left: 40,
                  //               right: 0,
                  //             ),
                  //             child: SizedBox(
                  //               width: 100,
                  //               child: InkWell(
                  //                 onTap: () {
                  //                   onCancelTap();
                  //                 },
                  //                 child: AppText(
                  //                   text: cancelButtonName,
                  //                   textSize: 14.0,
                  //                   color: Color(0xFF555555),
                  //                   lineHeight: 1.5,
                  //                   style: AppTextStyle.medium,
                  //                 ),
                  //               ),
                  //             ),
                  //           ),
                  //           const SizedBox(
                  //             height: 36,
                  //             child: VerticalDivider(
                  //               color: Color(0xffD4D4D4),
                  //               thickness: 1,
                  //               width: 1,
                  //             ),
                  //           ),
                  //
                  //           Padding(
                  //             padding: const EdgeInsets.only(
                  //               left: 40,
                  //               right: 0,
                  //             ),
                  //             child: SizedBox(
                  //               width: 100,
                  //               child: InkWell(
                  //                 onTap: () {
                  //                   onDoneTap();
                  //                 },
                  //                 child: AppText(
                  //                   text: submitButtonName,
                  //                   textSize: 14.0,
                  //                   lineHeight: 1.5,
                  //                   style: AppTextStyle.title,
                  //                 ),
                  //               ),
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      commonVerticalSpace(0.01),

                      AppText(
                        text: title ?? '',
                        textSize: 17.0,
                        style: AppTextStyle.medium,
                        textAlign: TextAlign.center,
                        lineHeight: 1.5,
                      ),


                      commonVerticalSpace(0.02),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 45,
                            child: ElevatedButton(
                              style: ButtonStyle(
                                side:
                                    WidgetStateProperty.resolveWith<BorderSide>(
                                      (_) {
                                        return BorderSide.none;
                                      },
                                    ),
                                elevation: MaterialStateProperty.all(0.0),
                                backgroundColor: MaterialStateProperty.all(
                                  const Color(0xffECECEC),
                                ),
                                shape: MaterialStateProperty.all<
                                  RoundedRectangleBorder
                                >(
                                  RoundedRectangleBorder(
                                    // Option 1: Omit side entirely (cleanest, no border)
                                    borderRadius: BorderRadius.circular(40.0),
                                  ),
                                ),
                              ),
                              onPressed: () => onCancelTap(),
                              child: AppText(
                                text: cancelButtonName,
                                textSize: 15.0,
                                color: const Color(0xFF555555),
                                lineHeight: 1.5,
                                style: AppTextStyle.title,
                              ),
                            ),
                          ),

                          SizedBox(
                            width: 140,
                            height: 45,
                            child: ElevatedButton(
                              style: ButtonStyle(
                                elevation: MaterialStateProperty.all<double>(
                                  0.0,
                                ),

                                shape: MaterialStateProperty.all<
                                  RoundedRectangleBorder
                                >(
                                  RoundedRectangleBorder(
                                    side: BorderSide(
                                      color: AppColors.transparentColor,
                                    ),
                                    borderRadius: BorderRadius.circular(40.0),
                                  ),
                                ),
                              ),
                              onPressed: () => onDoneTap(),
                              child: AppText(
                                text: submitButtonName,
                                textSize: 15.0,
                                color:
                                    Theme.of(
                                      context,
                                    ).textTheme.bodyLarge!.color,

                                lineHeight: 1.5,
                                style: AppTextStyle.title,
                              ),
                            ),
                          ),
                        ],
                      ),

                    ],
                  ),
                );
              },
            ),
          ),
    );
  }
}
