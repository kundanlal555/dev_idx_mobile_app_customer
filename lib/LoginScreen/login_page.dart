import 'dart:io';

import '../../AppUtils/app_style.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../LoginScreen/Component/login_page_header.dart';
import '../AppUtils/app_export_file.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevents default pop
      onPopInvoked: (didPop) async {
        if (!didPop) {
          context.read<loginController>().resetToDefault();
        }
      },

      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Consumer<loginController>(
              builder:
                  (context, controller, child) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LoginPageHeader(),

                      controller.enabledMethods["phone"] == true &&
                              controller.enabledMethods["email"] == true
                          ? Padding(
                            padding: const EdgeInsets.only(
                              left: 15,
                              right: 15,
                              top: 5,
                            ),
                            child: SizedBox(
                              width: double.infinity,

                              height: 30,
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                itemCount: controller.loginHeading.length,

                                scrollDirection: Axis.horizontal,
                                itemBuilder: (BuildContext context, int index) {
                                  return GestureDetector(
                                    onTap: () {
                                      controller.setTabber(index);
                                    },
                                    child: Container(
                                      padding: EdgeInsets.only(
                                        left: 12,
                                        right: 12,
                                      ),

                                      alignment: Alignment.center,
                                      decoration:
                                          controller.tabber == index
                                              ? BoxDecoration(
                                                border: Border.all(
                                                  color: Color(0xffC3C3C3),
                                                ),
                                                color:
                                                    Theme.of(context)
                                                        .tabBarTheme
                                                        .indicatorColor,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppStyle
                                                          .borderRadiusButton,
                                                    ),
                                              )
                                              : BoxDecoration(),
                                      child: AppText(
                                        text: controller.loginHeading[index],
                                        style: AppTextStyle.medium,
                                        textSize: 15.0,
                                      ),
                                    ),
                                  );
                                },
                                separatorBuilder:
                                    (_, __) => SizedBox(
                                      width: requestCall.length * 5.5,
                                    ),
                              ),
                            ),
                          )
                          : SizedBox.shrink(),
                      // RESET BUTTON - RIGHT ALIGNED
                      controller.enabledMethods["phone"] == true &&
                              controller.enabledMethods["email"] == true
                          ? commonVerticalSpace(0.01)
                          : SizedBox.shrink(),
                      Padding(
                        padding: EdgeInsets.only(left: 5, right: 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CommonHeadingText(
                              name: controller.tabber == 0 ? 'Email' : "Phone",
                            ),
                            controller.tabber == 0
                                ? CustomTextField(
                                  keyboardType: TextInputType.emailAddress,
                                  focusNode: controller.emailFocusNode,
                                  controller: controller.emailController,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (value) {
                                    if (value.isEmpty) {
                                      controller.setMutipleValue(true);
                                    }
                                    // // ✅ FIXED: Only call if valid email + not empty
                                    // if (controller.emailController.text
                                    //     .trim().isNotEmpty &&  controller.validationMap["email"] =="") {
                                    //   _debouncer?.run(() {
                                    //     controller
                                    //         .switchCompany(); // ✅ NEW method
                                    //   });
                                    // }
                                  },
                                  cPadding: EdgeInsets.only(left: 10, top: 10),

                                  isValidation:
                                      controller.validationMap["email"] != ""
                                          ? true
                                          : false,
                                  error: controller.validationMap["email"],

                                  numberOfLines: 1,
                                  fillColor:
                                      Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                )
                                : SizedBox(
                                  height: AppStyle.textInputHeight,
                                  child: PhoneFormField(
                                    onTapOutside: (PointerDownEvent event) {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                    },
                                    controller: controller.phoneController,

                                    // validator: PhoneValidator.compose([
                                    //   PhoneValidator.validMobile(context),
                                    //   PhoneValidator.required(
                                    //     context,
                                    //     errorText: controller.validationMap["phone"],
                                    //   ),
                                    //   PhoneValidator.validType(
                                    //     context,
                                    //     PhoneNumberType.mobile,
                                    //     errorText: "Phone Number is invalid",
                                    //   ),
                                    //       (phoneNumber) {
                                    //
                                    //
                                    //   },
                                    // ]),
                                    countrySelectorNavigator:
                                        CountrySelectorNavigator.dialog(
                                          searchBoxDecoration: InputDecoration(
                                            contentPadding: EdgeInsets.only(
                                              top: 15,
                                              left: 5,
                                            ),
                                            suffixIcon: Icon(
                                              Icons.search,
                                              color:
                                                  Theme.of(context)
                                                      .textTheme
                                                      .displayMedium!
                                                      .color,
                                            ),
                                            hintText: "Search Country",
                                            hintStyle: TextStyle(
                                              color:
                                                  Theme.of(context)
                                                      .textTheme
                                                      .displayMedium!
                                                      .color,
                                              // color: AppColors.pureBlackColor,
                                            ),
                                          ),
                                          titleStyle: TextStyle(
                                            color:
                                                Theme.of(context)
                                                    .textTheme
                                                    .displayMedium!
                                                    .color,
                                          ),
                                          subtitleStyle: TextStyle(
                                            color:
                                                Theme.of(context)
                                                    .textTheme
                                                    .displayMedium!
                                                    .color,
                                          ),
                                        ),
                                    onChanged: (phoneNumber) {
                                      controller.setCountryCode(
                                        phoneNumber.countryCode,
                                        phoneNumber,
                                      );
                                    },
                                    enabled: true,

                                    isCountryButtonPersistent: true,
                                    countryButtonStyle: CountryButtonStyle(
                                      showDropdownIcon: true,
                                      dropdownIconColor:
                                          AppColors.outLineGrayColor400,
                                      showDialCode: true,
                                      showIsoCode: true,
                                      showFlag: true,
                                      flagSize: 16,
                                      textStyle: TextStyle(
                                        letterSpacing: 1,
                                        color:
                                            Theme.of(
                                              context,
                                            ).textTheme.headlineSmall!.color,
                                        // color: AppColors.pureBlackColor,
                                      ),
                                    ),
                                    style: TextStyle(
                                      letterSpacing: 1,
                                      color:
                                          Theme.of(
                                            context,
                                          ).textTheme.headlineSmall!.color,
                                      // color: AppColors.pureBlackColor,
                                    ),
                                    shouldLimitLengthByCountry: true,
                                    decoration: InputDecoration(
                                      fillColor:
                                          Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                      // AppColors.whiteColor,
                                      filled: true,
                                      hintText: 'Phone Number',
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: BorderSide(
                                          color:
                                              controller
                                                          .phoneController
                                                          .initialValue
                                                          .nsn
                                                          .isNotEmpty &&
                                                      controller
                                                              .validationMap["phone"] !=
                                                          false
                                                  ? AppColors.transparentColor
                                                  : controller
                                                          .validationMap["phone"] !=
                                                      ""
                                                  ? AppColors.redColor
                                                  : controller.validationMap["phone"] ==
                                                          "" &&
                                                      controller
                                                          .phoneController
                                                          .initialValue
                                                          .nsn
                                                          .isNotEmpty
                                                  ? AppColors.darkGreen
                                                  : AppColors.transparentColor,
                                          width: 2.0,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: BorderSide(
                                          color:
                                              controller.validationMap["phone"] !=
                                                      ""
                                                  ? AppColors.redColor
                                                  : AppColors.transparentColor,
                                          width: 2.0,
                                        ),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: BorderSide(
                                          color:
                                              controller.validationMap["phone"] !=
                                                      ""
                                                  ? AppColors.redColor
                                                  : AppColors.transparentColor,
                                          width: 2.0,
                                        ),
                                      ),

                                      //     suffix:
                                      contentPadding: EdgeInsets.only(top: 12),
                                      hintStyle: TextStyle(
                                        fontSize: 15.0,
                                        fontFamily: fontfamily,
                                        color:
                                            Theme.of(
                                              context,
                                            ).textTheme.headlineSmall!.color,
                                        fontStyle: FontStyle.normal,
                                      ),
                                    ),
                                  ),
                                ),

                            controller.validationMap["phone"] == "" ||
                                    controller.tabber == 0
                                ? SizedBox()
                                : validationError(
                                  controller.validationMap["phone"],
                                ),
                            controller.isMultipleUser
                                ? SizedBox()
                                : CommonHeadingText(name: 'Password'),
                            controller.isMultipleUser
                                ? SizedBox()
                                : CustomTextField(
                                  obsecureText: controller.visibilityPassword,
                                  textInputAction: TextInputAction.done,
                                  controller: controller.passwordController,
                                  focusNode: controller.passwordFocusNode,
                                  cPadding: EdgeInsets.only(left: 10, top: 10),
                                  keyboardType: TextInputType.text,

                                  numberOfLines: 1,
                                  isValidation:
                                      controller.validationMap["password"] != ""
                                          ? true
                                          : false,
                                  error: controller.validationMap["password"],
                                  suffixicon: InkWell(
                                    onTap: () {
                                      controller.setCheckVisibilityPassword(
                                        controller.visibilityPassword,
                                      );
                                    },
                                    child: Icon(
                                      !controller.visibilityPassword
                                          ? Icons.remove_red_eye
                                          : Icons.visibility_off,
                                    ),
                                  ),
                                  fillColor:
                                      Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                ),
                            commonVerticalSpace(0.01),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (controller.isRemember) {
                                      controller.setRememberValue(false);
                                    } else {
                                      controller.setRememberValue(true);
                                    }
                                  },
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        height: 24.0,
                                        width: 24.0,
                                        child: Checkbox(
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,

                                          value: controller.isRemember,
                                          onChanged: (value) {
                                            controller.setRememberValue(value!);
                                          },
                                        ),
                                      ),
                                      commonHorizontalSpace(0.01),

                                      AppText(
                                        text: "Remember me",
                                        textSize: 15.0,
                                        lineHeight: 1.4,
                                        style: AppTextStyle.regular,
                                        color:
                                            Theme.of(
                                              context,
                                            ).textTheme.bodyMedium!.color,
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      forgotPasswordRoute,
                                    ).then((value) {
                                      controller.setLoginController();
                                    });
                                  },
                                  child: Center(
                                    child: Stack(
                                      children: [
                                        AppText(
                                          text: "Forgot the password?",
                                          color:
                                              Theme.of(
                                                context,
                                              ).textTheme.bodyMedium!.color,
                                          textSize: 12.0,
                                          style: AppTextStyle.regular,
                                          lineHeight: 2.9,

                                          // underline: true,
                                          // underlineColor:
                                          //     Theme.of(
                                          //       context,
                                          //     ).textTheme.bodyMedium!.color,
                                        ),

                                        Positioned(
                                          width: 140,
                                          height: 20,
                                          bottom: -1,
                                          child: Divider(
                                            color: Color(0xff6B6B6B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            commonVerticalSpace(0.05),
                            _buildActionButtons(context),
                            commonVerticalSpace(0.02),
                            // Center(
                            //   child: RichText(
                            //     text: TextSpan(
                            //       text: "Don’t have an account ? ",
                            //       style: TextStyle(
                            //         color:
                            //             Theme.of(
                            //               context,
                            //             ).textTheme.labelMedium!.color,
                            //         fontSize: 14.0,
                            //         fontWeight: FontWeight.w400,
                            //         fontFamily: fontfamily,
                            //       ),
                            //       children: <TextSpan>[
                            //         TextSpan(
                            //           text: 'Create Account',
                            //
                            //           recognizer:
                            //               TapGestureRecognizer()
                            //                 ..onTap =
                            //                     () => Navigator.pushNamed(
                            //                       context,
                            //                       signupRoute,
                            //                       arguments: {
                            //                         "token":""
                            //                       },
                            //                     ),
                            //           style: TextStyle(
                            //             color:
                            //                 Theme.of(
                            //                   context,
                            //                 ).textTheme.displayLarge!.color,
                            //             fontSize: 14.0,
                            //             height: 1.5,
                            //             decoration: TextDecoration.underline,
                            //             fontWeight: FontWeight.w500,
                            //             fontFamily: fontfamily,
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //   ),
                            // ),
                            // commonVerticalSpace(0.03),
                            controller.enabledMethods["google"] == false &&
                                    controller.enabledMethods["apple"] == false
                                ? SizedBox()
                                : Padding(
                                  padding: EdgeInsets.only(left: 20, right: 20),
                                  child: LineDivider(title: "or continue with"),
                                ),
                            commonVerticalSpace(0.02),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                commonHorizontalSpace(0.02),
                                // displayIcon(
                                //   AssetsImage.facebookSvgIcon,
                                //   context,
                                //   controller,
                                //   "facebook",
                                // ),
                                controller.enabledMethods["google"] == true
                                    ? displayIcon(
                                      AssetsImage.googleSvgIcon,
                                      context,
                                      controller,
                                      "google",
                                    )
                                    : displayIcon(
                                      AssetsImage.appleSvgIcon,
                                      context,
                                      controller,
                                      "apple",
                                    ),
                                controller.enabledMethods["google"] == true &&
                                        controller.enabledMethods["apple"] ==
                                            true
                                    ? commonHorizontalSpace(0.08)
                                    : SizedBox(),
                                controller.enabledMethods["google"] == true &&
                                        controller.enabledMethods["apple"] ==
                                            true
                                    ? displayIcon(
                                      AssetsImage.appleSvgIcon,
                                      context,
                                      controller,
                                      "apple",
                                    )
                                    : commonHorizontalSpace(0.08),
                              ],
                            ),
                            commonVerticalSpace(0.02),

                            PrefUtils().loadAuthModel()?.isNotEmpty == true
                                ? GestureDetector(
                                  onTap: () => controller.resetToDefault(),
                                  child: Center(
                                    child: Stack(
                                      children: [
                                        AppText(
                                          text: "Reset to Default",
                                          color: AppColors.redColor,
                                          textSize: 12.0,
                                          style: AppTextStyle.regular,
                                          lineHeight: 2.9,
                                        ),
                                        Positioned(
                                          width: 140,
                                          height: 20,
                                          bottom: -1,
                                          child: Divider(
                                            color: AppColors.redColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                : const SizedBox.shrink(),
                          ],
                        ),
                      ),
                    ],
                  ),
            ),
          ),
        ),
      ),
    );
  }

  InkWell displayIcon(
    String image,
    BuildContext context,
    loginController controller,
    String type,
  ) {
    return InkWell(
      splashColor: Colors.transparent,
      // You can adjust or remove to change effect
      highlightColor: Colors.transparent,
      // removes the highlight color on tap
      onTap: () async {
        if (type == "facebook") {
          controller.facebookLogin();
        } else if (type == "google") {
          controller.googleLogin(context);
        } else {
          if (Platform.isIOS) {
            controller.appleSignIn();
          } else {
            controller.signInWithAppleOnAndroid();
          }
        }
        // controller.googleLogin(context);
      },
      child: Container(
        width: 80,
        height: 60,
        decoration: BoxDecoration(
          color:
              Theme.of(context).scaffoldBackgroundColor == AppColors.whiteColor
                  ? AppColors.whiteColor
                  : AppColors.darkGrayColor,
          border: Border.all(color: AppColors.lightGray.withAlpha(40)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedScale(
          duration: Duration(seconds: 1),
          scale: 0.5,
          child: SvgPicture.asset(
            image,
            color:
                Theme.of(context).scaffoldBackgroundColor ==
                        AppColors.whiteColor
                    ? null
                    : AssetsImage.appleSvgIcon == image
                    ? Colors.white
                    : null,
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            height: AppStyle.heightButton,
            child: Consumer<loginController>(
              builder:
                  (context, controller, child) => ElevatedButton(
                    onPressed: () {
                      if (controller.isFormValid == true) {
                        PrefUtils().clear();
                        controller.isMultipleUser
                            ? controller.switchCompany()
                            : controller.login();
                      } else {}
                    },
                    child: Text(
                      "Log In",
                      style: Theme.of(
                        context,
                      ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                    ),
                  ),
            ),
          ),
          commonVerticalSpace(0.03),
        ],
      ),
    );
  }
}
