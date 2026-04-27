import 'package:idx_client_app/AppUtils/app_style.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../AppUtils/app_export_file.dart';

class SignupPage extends StatelessWidget {
  SignUpController? _controller;

  SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    _controller = context.read<SignUpController>();
      return WillPopScope(
      onWillPop: () async => false,  // Block back button
      child: Scaffold(
        bottomNavigationBar: _buildActionButtons(context),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonHeaderPart(backButton: false, isSignUpButton: true),
                Padding(
                  padding: EdgeInsets.only(left: 5, right: 5),
                  child: Consumer<SignUpController>(
                    builder:
                        (context, controller, child) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CommonHeadingText(name: 'First Name'),
                            CustomTextField(
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z ]'),
                                ),
                                FilteringTextInputFormatter.deny(
                                  RegExp(r'\s+'),
                                  replacementString: ' ',
                                ),
                                // prevent first space
                                LengthLimitingTextInputFormatter(50),
                              ],
                              onChanged: (value) {
                                final trimmed = value.trimLeft();
                                if (trimmed != value) {
                                  controller
                                      .firstNameController
                                      .value = TextEditingValue(
                                    text: trimmed,
                                    selection: TextSelection.collapsed(
                                      offset: trimmed.length,
                                    ),
                                  );
                                }
                              },
                              controller: controller.firstNameController,
                              cPadding: EdgeInsets.only(left: 10, top: 10),
                              hintText: "Enter your first name",
                              keyboardType: TextInputType.text,
                              fillColor:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                              isValidation:
                                  controller.validationMap["firstName"] != ""
                                      ? true
                                      : false,
                              error: controller.validationMap["firstName"],
                              numberOfLines: 1,
                              // suffixicon:checkIcon(   controller.validationMap["firstName"] == ""?"22":"")
                            ),
                            CommonHeadingText(name: 'Last Name'),
                            CustomTextField(
                              fillColor:
                                  Theme.of(context).colorScheme.onSurfaceVariant,

                              cPadding: EdgeInsets.only(left: 10, top: 10),
                              hintText: "Enter your last name",
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z ]'),
                                ),
                                FilteringTextInputFormatter.deny(
                                  RegExp(r'\s+'),
                                  replacementString: ' ',
                                ),
                                // prevent first space
                                LengthLimitingTextInputFormatter(50),
                              ],
                              keyboardType: TextInputType.text,
                              controller: controller.lastNameController,
                              isValidation:
                                  controller.validationMap["lastName"] != ""
                                      ? true
                                      : false,
                              error: controller.validationMap["lastName"],
                              numberOfLines: 1,
                              onChanged: (value) {
                                final trimmed = value.trimLeft();
                                if (trimmed != value) {
                                  controller
                                      .lastNameController
                                      .value = TextEditingValue(
                                    text: trimmed,
                                    selection: TextSelection.collapsed(
                                      offset: trimmed.length,
                                    ),
                                  );
                                }
                              },
                            ),
                            CommonHeadingText(name: 'Email'),
                            CustomTextField(
                              fillColor:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                              cPadding: EdgeInsets.only(left: 10, top: 10),
                              hintText: "eg : JhonDoe@gmail.com",
                              keyboardType: TextInputType.text,
                              onChanged: (value) {
                                controller.emailOTP = "";
                              },
                              isValidation:
                                  controller.validationMap["email"] != ""
                                      ? true
                                      : false,
                              error: controller.validationMap["email"],
                              controller: controller.emailController,
                              numberOfLines: 1,
                              suffixicon:
                                  !isValidEmail(
                                            controller.emailController.text,
                                          ) ||
                                          controller.emailController.text.isEmpty
                                      ? SizedBox()
                                      : controller.emailOTP != ""
                                      ? Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Icon(
                                          Icons.check,
                                          color: AppColors.greenColor,
                                        ),
                                      )
                                      : InkWell(
                                        onTap: () {
                                          controller.generateOTP(true);
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            left: 10,
                                            top: 15,
                                            right: 10,
                                          ),
                                          child: AppText(
                                            text: "Verify",
                                            textSize: 14.0,
                                          ),
                                        ),
                                      ),
                            ),
                            CommonHeadingText(name: 'Phone'),
                            PhoneFormField(
                              keyboardAppearance:
                                  Theme.of(context).colorScheme.brightness,

                              onTapOutside: (PointerDownEvent event) {
                                FocusManager.instance.primaryFocus?.unfocus();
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
                                            Theme.of(
                                              context,
                                            ).textTheme.displayMedium!.color,
                                      ),
                                      hintText: "Search Country",
                                      hintStyle: TextStyle(
                                        color:
                                            Theme.of(
                                              context,
                                            ).textTheme.displayMedium!.color,
                                        // color: AppColors.pureBlackColor,
                                      ),
                                    ),
                                    titleStyle: TextStyle(
                                      color:
                                          Theme.of(
                                            context,
                                          ).textTheme.displayMedium!.color,
                                    ),
                                    subtitleStyle: TextStyle(
                                      color:
                                          Theme.of(
                                            context,
                                          ).textTheme.displayMedium!.color,
                                    ),
                                  ),
                              onChanged: (phoneNumber) {
                                controller.setCountryCode(
                                  phoneNumber.countryCode,
                                  phoneNumber,
                                );
                                controller.setphone(phoneNumber.nsn);
                              },
                              enabled: true,

                              isCountryButtonPersistent: true,
                              countryButtonStyle: CountryButtonStyle(
                                showDropdownIcon: true,
                                dropdownIconColor: AppColors.outLineGrayColor400,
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
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: _getPhoneBorderColor(controller),
                                    width: 2.0,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(5),
                                  borderSide: BorderSide(
                                    color: _getPhoneBorderColor(controller),

                                    width: 2.0,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(5),
                                  borderSide: BorderSide(
                                    color: _getPhoneBorderColor(controller),
                                    width: 2.0,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(5),
                                  borderSide: BorderSide(
                                    color: _getPhoneBorderColor(controller),
                                    width: 2.0,
                                  ),
                                ),
                                suffixIcon:
                                    controller.enabledMethods["phone"] == false
                                        ? SizedBox()
                                        : controller.phoneController.value.nsn
                                                    .trim()
                                                    .length <=
                                                10 &&
                                            controller
                                                .phoneController
                                                .value
                                                .nsn
                                                .isNotEmpty
                                        ? controller.phoneOTP != ""
                                            ? Padding(
                                              padding: EdgeInsets.only(
                                                left: 10,
                                                right: 10,
                                              ),
                                              child: Icon(
                                                Icons.check,
                                                color:
                                                    controller.phoneOTP == ""
                                                        ? AppColors
                                                            .outLineGrayColor400
                                                        : AppColors.darkGreen,
                                              ),
                                            )
                                            : InkWell(
                                              onTap: () {
                                                FocusManager.instance.primaryFocus
                                                    ?.unfocus();
                                                controller.generateOTP(false);
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                  left: 10,
                                                  right: 10,
                                                  top: 15,
                                                ),
                                                child: AppText(
                                                  text: "Verify",
                                                  textSize: 14.0,
                                                ),
                                              ),
                                            )
                                        : SizedBox(),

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

                            controller.validationMap["phone"] == "" &&
                                    controller.phoneOTP == ""
                                ? SizedBox()
                                : validationError(
                                  controller.validationMap["phone"],
                                ),

                            CommonHeadingText(name: 'Password'),
                            CustomTextField(
                              fillColor:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                              obsecureText: controller.visibilityNewPassword,
                              isValidation:
                                  controller.validationMap["password"] != "" ||
                                          checkPasswordStrength(
                                                controller
                                                    .passwordController
                                                    .text,
                                              ) !=
                                              PasswordStrength.Strong
                                      ? true
                                      : false,
                              error:
                                  controller.validationMap["password"] == ""
                                      ? ""
                                      : controller.validationMap["password"],
                              controller: controller.passwordController,
                              cPadding: EdgeInsets.only(left: 10, top: 10),
                              hintText: "******",
                              keyboardType: TextInputType.text,
                              numberOfLines: 1,
                              suffixicon: InkWell(
                                onTap: () {
                                  controller.setCheckVisibilityPassword(
                                    0,
                                    controller.visibilityNewPassword,
                                  );
                                },
                                child: Icon(
                                  !controller.visibilityNewPassword
                                      ? Icons.remove_red_eye
                                      : Icons.visibility_off,
                                ),
                              ),
                            ),
                            controller.passwordController.text.isEmpty
                                ? SizedBox()
                                : CommonStrongPasswordValidation(
                                  text: checkPasswordStrength(
                                    controller.passwordController.text,
                                  ),
                                ),
                            CommonHeadingText(name: 'Confirm Password'),
                            CustomTextField(
                              fillColor:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                              cPadding: EdgeInsets.only(left: 10, top: 10),
                              hintText: "******",
                              keyboardType: TextInputType.text,
                              obsecureText: controller.visibilityReNewPassword,
                              numberOfLines: 1,
                              controller: controller.passwordConfirmController,
                              isValidation:
                                  controller.validationMap["passwordConfirm"] !=
                                              "" &&
                                          checkPasswordStrength(
                                                controller
                                                    .passwordConfirmController
                                                    .text,
                                              ) !=
                                              PasswordStrength.Strong
                                      ? true
                                      : false,
                              error: controller.validationMap["passwordConfirm"],
                              suffixicon: InkWell(
                                onTap: () {
                                  controller.setCheckVisibilityPassword(
                                    1,
                                    controller.visibilityReNewPassword,
                                  );
                                },
                                child: Icon(
                                  !controller.visibilityReNewPassword
                                      ? Icons.remove_red_eye
                                      : Icons.visibility_off,
                                ),
                              ),
                            ),
                          ],
                        ),
                  ),
                ),
              ],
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
            width: MediaQuery.of(context).size.width * 0.5,
            height: AppStyle.heightButton,
            child: Consumer<SignUpController>(
              builder:
                  (context, controller, child) => ElevatedButton(
                    onPressed: () {
                      if (controller.isFormValid) {
                        controller.signApi();
                      }
                    },
                    child: Text(
                      "Sign Up",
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

  Color _getPhoneBorderColor(SignUpController controller) {
    final hasPhone =
        controller.phoneController.value.nsn.isEmpty; // ✅ TRUE when empty
    final validation = controller.validationMap["phone"] ?? "";
    final isEnabled = controller.enabledMethods["phone"] ?? false;
    print(
      "DEBUG: hasPhone=$hasPhone, validation='$validation', enabled=$isEnabled",
    );



    // 3. ENABLED + FILLED + ERROR → Red ✓
    if (validation.isNotEmpty) return AppColors.redColor;

    // 4. ENABLED + FILLED + VALID → Green ✓
    return validation.isEmpty && !hasPhone && controller.phoneController.value.nsn.length<10
        ? AppColors.darkGreen
        : AppColors.transparentColor;
  }
}

RenderObjectWidget validationError(String? error) {
  printLog("error", error.toString());
  return error == null
      ? SizedBox()
      : Column(
        children: [
          commonVerticalSpace(0.01),
          AppText(
            text: error,
            style: AppTextStyle.regular,
            textSize: 14.0,
            color: AppColors.redColor,
          ),
        ],
      );
}
