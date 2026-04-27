import 'dart:io';

import 'package:idx_client_app/AppUtils/app_style.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../AppUtils/app_export_file.dart';
import '../helper/avatar_color_generator.dart';
import 'Controller/profile_controller.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,

      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Profile"),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Consumer<ProfileController>(
            builder:
                (context, controller, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          GestureDetector(
                            onTap: () {
                              controller.isEdit
                                  ? ""
                                  : controller.cameraHelper.openImagePicker();
                            },
                            child: Container(
                              padding: EdgeInsets.all(3),
                              height: 120,
                              width: 120,
                              decoration: BoxDecoration(
                                color: AppColors.transparentColor,
                                shape: BoxShape.circle,
                              ),
                              child: Container(
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AvatarColorGenerator.getColor(
                                    PrefUtils()
                                            .getUserModel()
                                            ?.profile
                                            ?.firstName ??
                                        "",
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: ClipOval(
                                  child:
                                      controller.imageFile == null
                                          ? NetworkImageWidget(
                                            firstName:
                                                PrefUtils()
                                                    .getUserModel()
                                                    ?.profile
                                                    ?.firstName ??
                                                controller
                                                    .firstNameController
                                                    .text,
                                            lastName:
                                                PrefUtils()
                                                    .getUserModel()
                                                    ?.profile
                                                    ?.lastName ??
                                                "",
                                            imageUrl: controller.imageUrl,
                                            fit: BoxFit.cover,
                                          )
                                          : Image.file(
                                            File(controller.imageFile!.path),
                                            fit: BoxFit.cover,
                                          ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    commonVerticalSpace(0.02),
                    Center(
                      child: AppText(
                        text:
                            "${controller.firstNameController.text.toString()} ${controller.lastNameController.text}",
                        textSize: 22.0,
                        style: AppTextStyle.medium,
                        textAlign: TextAlign.center,
                        lineHeight: 1.3,
                      ),
                    ),
                    commonVerticalSpace(0.02),
                    displayTextIcon("First Name", () {
                      controller.setValueEditValue("firstName", false);
                    }),
                    CustomTextField(
                      onChanged: (value)
                      {
                        final trimmed = value.trimLeft();
                        if (trimmed != value) {
                          controller.firstNameController.value = TextEditingValue(
                            text: trimmed,
                            selection: TextSelection.collapsed(offset: trimmed.length),
                          );
                        }
                      },
                      disableBorder: controller.isEdit,
                      readOnly: controller.isEdit,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                        FilteringTextInputFormatter.deny(RegExp(r'\s+'), replacementString: ' '), // prevent first space
                        LengthLimitingTextInputFormatter(50),

                        // Deny spaces
                      ],

                      controller: controller.firstNameController,
                      cPadding: EdgeInsets.only(left: 10, top: 10),
                      hintText: "First Name",
                      keyboardType: TextInputType.text,
                      isValidation:

                                  controller.isEdit == false &&
                                  controller.validationMap["firstName"] != ""
                              ? true
                              : false,
                      error: controller.validationMap["firstName"],

                      numberOfLines: 1,
                    ),
                    displayTextIcon("Last Name", () {

                      controller.setValueEditValue("lastName", false);
                    }),
                    CustomTextField(
                      disableBorder: controller.isEdit,
                      readOnly: controller.isEdit,

                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                          FilteringTextInputFormatter.deny(RegExp(r'\s+'), replacementString: ' '), // prevent first space
                          LengthLimitingTextInputFormatter(50),
                        ],
                        // Deny spaces

                      controller: controller.lastNameController,
                      cPadding: EdgeInsets.only(left: 10, top: 10),
                      hintText: "Last Name",
                      onChanged: (value)
                      {
                        final trimmed = value.trimLeft();
                        if (trimmed != value) {
                          controller.lastNameController.value = TextEditingValue(
                            text: trimmed,
                            selection: TextSelection.collapsed(offset: trimmed.length),
                          );
                        }
                      },
                      keyboardType: TextInputType.text,
                      isValidation:

                                  controller.isEdit == false &&
                                  controller.validationMap["lastName"] != ""
                              ? true
                              : false,
                      error: controller.validationMap["lastName"],
                      numberOfLines: 1,
                    ),
       displayTextIcon("Email", () {
                      controller.setValueEditValue("email", false);
                    }),

                     CustomTextField(
                      disableBorder: controller.isEdit,
                      readOnly: controller.isEdit,
                      cPadding: EdgeInsets.only(left: 10, top: 10),
                      hintText: "eg : JhonDoe@gmail.com",
                      keyboardType: TextInputType.text,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        // Deny spaces
                      ],
                      onChanged: (value) {
                        controller.setEmail();
                      },
                      isValidation:

                                  controller.isEdit == false &&
                                      controller.enabledMethods["email"]==false?false:    controller.validationMap["email"] != ""
                              ? true
                              : false,
                      error:
                      controller.enabledMethods["email"]==false?"":
                      controller.validationMap["email"],
                      controller: controller.emailController,
                      numberOfLines: 1,
                      suffixicon:
                          !isValidEmail(controller.emailController.text) ||
                                  controller.emailController.text.isEmpty ||        controller.enabledMethods["email"]==false
                              ? SizedBox()
                              : controller.emailOTP != ""
                              ? Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(
                                  Icons.check,
                                  color:
                                      controller.isEdit
                                          ? AppColors.outLineGrayColor400
                                          : AppColors.darkGreen,
                                ),
                              )
                              : InkWell(
                                onTap: () {
                                  controller.generateOTPEmail();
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
       displayTextIcon("Phone Number", () {
                      controller.setValueEditValue("phone", false);
                    }),
                 IgnorePointer(
                      ignoring: controller.isEdit,
                      child: SizedBox(
                        height: AppStyle.textInputHeight,
                        child: PhoneFormField(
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
                            controller.setphone();
                          },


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
                                ).inputDecorationTheme.fillColor,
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
                                color:_getPhoneBorderColor(controller),

                                width: 2.0,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                              borderSide: BorderSide(
                                color:
                                _getPhoneBorderColor(controller),
                                width: 2.0,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                              borderSide: BorderSide(
                                color:_getPhoneBorderColor(controller),
                                width: 2.0,
                              ),
                            ),
                            //     suffix:

                            //     suffix:
                            suffixIcon:
                            controller.enabledMethods["phone"]==true?
                                controller.phoneController.value.nsn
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
                                                controller.isEdit
                                                    ? AppColors
                                                        .outLineGrayColor400
                                                    : AppColors.darkGreen,
                                          ),
                                        )
                                        : controller.enabledMethods["phone"]==true? InkWell(
                                          onTap: () {
                                            FocusManager.instance.primaryFocus
                                                ?.unfocus();
                                            controller.generateOTPPhone();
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
                                        ):SizedBox()
                                    : SizedBox():SizedBox(),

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
                    ),

                    controller.enabledMethods["phone"]==true?   controller.enabledMethods["phone"]==false?SizedBox.shrink():          controller.validationMap["phone"] == ""
                        ? SizedBox()
                        : validationError(controller.validationMap["phone"]):SizedBox(),

                    displayTextIcon("Address", () {
                      controller.setValueEditValue("address", false);
                    }),
                    CustomTextField(
                      disableBorder: controller.isEdit,
                      readOnly: controller.isEdit,
                      controller: controller.addressController,
                      cPadding: EdgeInsets.only(left: 10, top: 10),
                      hintText: "Enter you Address",
                      inputFormatters: [LengthLimitingTextInputFormatter(500)],
                      isValidation:

                                  controller.isEdit == false &&
                                  controller.validationMap["address"] != ""
                              ? true
                              : false,
                      error: controller.validationMap["address"],
                      keyboardType: TextInputType.text,

                      numberOfLines: 1,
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
            width: MediaQuery.of(context).size.width * 0.6,
            height: 54,
            child: Consumer<ProfileController>(
              builder:
                  (context, controller, child) => ElevatedButton(
                    onPressed: () {
                      if (controller.isEdit == false) {
                        if (controller.isFormValid) {
                          controller.updateProfile();
                        }
                      } else {
                        controller.setEditValue(false);
                      }
                    },
                    child: Text(
                      controller.isEdit ? "Edit" : "Submit",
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

  Color _getPhoneBorderColor(ProfileController controller) {
    final hasPhone =
    (controller.phoneController.initialValue.nsn.isNotEmpty ||
        controller.phoneController.value.nsn.isNotEmpty);

    final hasError = controller.validationMap["phone"]?.isNotEmpty ?? false;
    final isEnabledMethodPhone = controller.enabledMethods["phone"] == true;
    final isEdit = controller.isEdit;

    // Case: phone has value AND enabled is false → show green
    if (hasPhone && !isEnabledMethodPhone) {
      return isEdit ? AppColors.transparentColor : AppColors.darkGreen;
    }

    // If there’s an error, only show red if enabled; otherwise transparent
    if (hasError) {
      return isEdit
          ? AppColors.transparentColor
          : (isEnabledMethodPhone ? AppColors.redColor : AppColors.transparentColor);
    }

    // Default: enabled and no error → show green; not enabled → transparent
    return isEdit
        ? AppColors.transparentColor
        : (isEnabledMethodPhone ? AppColors.darkGreen : AppColors.transparentColor);
  }


}

GestureDetector displayTextIcon(String name, VoidCallback clickTap) {
  return GestureDetector(
    onTap: clickTap,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CommonHeadingText(name: name),
        // Image.asset(
        //   AssetsImage.editIcon,
        //   color:
        //       Theme.of(
        //         navigatorGlobalKey.currentState!.context,
        //       ).iconTheme.color,
        // ),
      ],
    ),
  );
}
