import '../../AppUtils/app_style.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../AppUtils/app_export_file.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        bottomNavigationBar: _buildActionButtons(context),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Consumer<ForgotPasswordController>(
            builder:
                (context, controller, child) => SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonHeaderPart(backButton: true),

                      controller.authpref.isEmpty
                          ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                            children: [
                              commonHorizontalSpace(0.02),
                              InkWell(
                                onTap: () {
                                  controller.setValueTaber(false);
                                },
                                child: AppText(
                                  text: "Email",
                                  textSize: 18.0,
                                  style: AppTextStyle.regular,
                                ),
                              ),
                              commonHorizontalSpace(0.04),
                              InkWell(
                                onTap: () {
                                  controller.setValueTaber(true);
                                },
                                child: AppText(
                                  text: "Phone number",
                                  textSize: 18.0,
                                  style: AppTextStyle.regular,
                                ),
                              ),
                            ],
                          )
                          : controller.enabledMethods["email"] == true &&
                              controller.enabledMethods["phone"] == true
                          ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                            children: [
                              commonHorizontalSpace(0.02),
                              InkWell(
                                onTap: () {
                                  controller.setValueTaber(false);
                                },
                                child: AppText(
                                  text: "Email",
                                  textSize: 18.0,
                                  style: AppTextStyle.regular,
                                ),
                              ),
                              commonHorizontalSpace(0.04),
                              InkWell(
                                onTap: () {
                                  controller.setValueTaber(true);
                                },
                                child: AppText(
                                  text: "Phone number",
                                  textSize: 18.0,
                                  style: AppTextStyle.regular,
                                ),
                              ),
                            ],
                          )
                          : SizedBox(),
                      commonVerticalSpace(0.01),
                      controller.enabledMethods["email"] == true &&
                              controller.enabledMethods["phone"] == true
                          ? CommonBoxShadowWidget(
                            BorderRadiusCircle: 1.0,
                            cMargin: EdgeInsets.only(left: 5, right: 5),
                            cPadding: EdgeInsets.zero,
                            color: Color(0xffDBDBDB),
                            child: Row(
                              children: [
                                Expanded(
                                  child: LinearProgressIndicator(
                                    color: AppColors.redColor,
                                    minHeight: 4,
                                    backgroundColor: AppColors.transparentColor,

                                    value:
                                        controller.isTabValue != true ? 1 : 0,
                                  ),
                                ),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    color: AppColors.redColor,
                                    minHeight: 4,
                                    backgroundColor: AppColors.transparentColor,

                                    value: controller.isTabValue ? 1 : 0,
                                  ),
                                ),
                              ],
                            ),

                            // Theme.of(context).colorScheme.onPrimaryContainer,
                          )
                          : SizedBox(),
                      controller.isTabValue
                          ? Container(
                            padding: const EdgeInsets.only(left: 5, right: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                commonVerticalSpace(0.02),
                                CommonHeadingText(name: 'Phone Number'),
                                SizedBox(
                                  height: AppStyle.textInputHeight,
                                  child: PhoneFormField(
                                    onTapOutside: (PointerDownEvent event) {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                    },
                                    controller: controller.phoneController,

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
                                                      validationMap["phone"] !=
                                                          false
                                                  ? AppColors.transparentColor
                                                  : validationMap["phone"] != ""
                                                  ? AppColors.redColor
                                                  : validationMap["phone"] ==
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
                                              validationMap["phone"] != ""
                                                  ? AppColors.redColor
                                                  : AppColors.transparentColor,
                                          width: 2.0,
                                        ),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: BorderSide(
                                          color:
                                              validationMap["phone"] != ""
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
                                validationMap["phone"] != ""
                                    ? validationError(validationMap["phone"])
                                    : SizedBox(),
                                validationMap["phone"] != ""
                                    ? commonVerticalSpace(0.025)
                                    : commonVerticalSpace(0.04),

                                AppText(
                                  text:
                                      "We'll text you a OTP to verify you are really you. Message and data rates may apply",
                                  textSize: 12.0,
                                  style: AppTextStyle.regular,
                                  color:
                                      Theme.of(
                                        context,
                                      ).textTheme.displayMedium!.color,
                                  lineHeight: 1.4,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                          : Container(
                            padding: const EdgeInsets.only(left: 5, right: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                commonVerticalSpace(0.02),
                                CommonHeadingText(name: 'Email'),
                                CustomTextField(
                                  autofocus: true,
                                  hintText: "eg : JhonDoe@gmail.com",
                                  keyboardType: TextInputType.emailAddress,
                                  isValidation:
                                      validationMap["email"] != ""
                                          ? true
                                          : false,
                                  error: validationMap["email"],
                                  controller: controller.emailController,
                                  textInputAction: TextInputAction.next,
                                  cPadding: EdgeInsets.only(left: 10, top: 10),
                                  fillColor:
                                      Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                  // isValidation:
                                  // controller.isEmailFocused == false &&
                                  //     validationMap["email"] != ""
                                  //     ? true
                                  //     : false,
                                  // error: validationMap["email"],
                                  numberOfLines: 1,
                                ),

                                controller.isTabValue == true
                                    ? validationError(validationMap["phone"])
                                    : SizedBox(),
                                validationMap["email"] != ""
                                    ? commonVerticalSpace(0.02)
                                    : commonVerticalSpace(0.04),

                                AppText(
                                  text:
                                      "We'll text you a OTP to verify you are really you. Message and data rates may apply",
                                  textSize: 12.0,
                                  style: AppTextStyle.regular,
                                  color:
                                      Theme.of(
                                        context,
                                      ).textTheme.displayMedium!.color,
                                  lineHeight: 1.4,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),

                      PrefUtils().loadAuthModel()?.isNotEmpty == true
                          ? Align(
                            alignment: Alignment.topRight,
                            child: GestureDetector(
                              onTap: () {
                                controller.resetToDefault();
                              },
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
                                    child: Divider(color: AppColors.redColor),
                                  ),
                                ],
                              ),
                            ),
                          )
                          : const SizedBox.shrink(),
                    ],
                  ),
                ),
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
            width: MediaQuery.of(context).size.width * 0.55,
            height: AppStyle.heightButton,
            child: Consumer<ForgotPasswordController>(
              builder:
                  (context, controller, child) => ElevatedButton(
                    onPressed: () {
                      if (controller.isTabValue == true &&
                          controller.isFormValid) {
                        controller.generateOTP(false);
                      } else if (controller.isTabValue == false &&
                          controller.isEmailFormValid) {
                        controller.generateOTP(true);
                      } else {
                        printLog("key", controller.isTabValue.toString());
                        printLog("key", controller.isEmailFormValid.toString());
                      }
                    },
                    child: Text(
                      "Next",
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

  Column validationError(String? error) {
    return Column(
      children: [
        commonVerticalSpace(0.01),
        AppText(
          text: error!,
          style: AppTextStyle.regular,
          textSize: 14.0,
          color: AppColors.redColor,
        ),
        commonVerticalSpace(0.01),
      ],
    );
  }
}
