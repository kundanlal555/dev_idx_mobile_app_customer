import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart' as google_maps;
import 'package:apple_maps_flutter/apple_maps_flutter.dart' as apple_maps;
import 'package:idx_client_app/AppUtils/app_style.dart';
import 'package:idx_client_app/AppUtils/google_Location_service.dart';
import 'package:idx_client_app/CommonWidget/common_svg_picture_widget.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../AppUtils/app_apple_location_service.dart';
import '../AppUtils/app_export_file.dart';

class RequestedCallPage extends StatefulWidget {
  const RequestedCallPage({super.key});

  @override
  State<RequestedCallPage> createState() => _RequestedCallPageState();
}

class _RequestedCallPageState extends State<RequestedCallPage> {
  RequestedCallController? _requestedCallController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _requestedCallController = context.read<RequestedCallController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Display dialog after UI has rerendered
      _requestedCallController!.resetTextField();
      _requestedCallController!.setInitValue();
      _requestedCallController!.resetTaber();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(left: 20, right: 20),
        child: Consumer<RequestedCallController>(
          builder:
              (context, controller, child) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  commonVerticalSpace(0.08),
                  AppText(
                    text: "Request a call",
                    textSize: 18.0,
                    style: AppTextStyle.medium,
                  ),
                  commonVerticalSpace(0.02),

                  SizedBox(
                    width: double.infinity,

                    height: 32,
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: requestCall.length,

                      scrollDirection: Axis.horizontal,
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: () {
                            controller.setValueTabber(
                              requestCall[index].toLowerCase(),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.only(left: 15, right: 15),

                            alignment: Alignment.center,
                            decoration:
                                controller.tabber.toLowerCase() ==
                                        requestCall[index].toLowerCase()
                                    ? BoxDecoration(
                                      border: Border.all(
                                        color: Color(0xffC3C3C3),
                                      ),
                                      color:
                                          Theme.of(
                                            context,
                                          ).tabBarTheme.indicatorColor,
                                      borderRadius: BorderRadius.circular(
                                        AppStyle.borderRadiusButton,
                                      ),
                                    )
                                    : null,
                            child: AppText(
                              text: requestCall[index],
                              style: AppTextStyle.medium,
                              textSize: 13.0,
                            ),
                          ),
                        );
                      },
                      separatorBuilder:
                          (_, __) => SizedBox(width: requestCall.length * 1.2),
                    ),
                  ),

                  controller.tabber != "sell"
                      ? SizedBox()
                      : locationWidegt(context, controller),
                  commonVerticalSpace(0.01),
                  Padding(
                    padding: const EdgeInsets.only(left: 15, right: 15, top: 5),
                    child: SizedBox(
                      width: double.infinity,

                      height: 30,
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: meetType.length,

                        scrollDirection: Axis.horizontal,
                        itemBuilder: (BuildContext context, int index) {
                          return GestureDetector(
                            onTap: () {
                              controller.setSecondTabberValue(
                                meetType[index][1].toString().toLowerCase(),
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.only(left: 12, right: 12),

                              alignment: Alignment.center,
                              decoration:
                                  controller.secondTabber.toLowerCase() ==
                                          meetType[index][1].toLowerCase()
                                      ? BoxDecoration(
                                        border: Border.all(
                                          color: Color(0xffC3C3C3),
                                        ),
                                        color:
                                            Theme.of(
                                              context,
                                            ).tabBarTheme.indicatorColor,
                                        borderRadius: BorderRadius.circular(
                                          AppStyle.borderRadiusButton,
                                        ),
                                      )
                                      : null,
                              child: Row(
                                spacing: 5,
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Transform.scale(
                                    scale: 1,
                                    child: CommonSvgPictureWidget(
                                      width: 20,
                                      height: 20,
                                      image: meetType[index][0],
                                      color: Theme.of(context).iconTheme.color!,
                                    ),
                                  ),

                                  AppText(
                                    text: meetType[index][1],
                                    style: AppTextStyle.medium,
                                    textSize: 12.0,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        separatorBuilder:
                            (_, __) =>
                                SizedBox(width: requestCall.length * 5.5),
                      ),
                    ),
                  ),

                  personalDetail(controller),
                  CommonHeadingText(name: "Phone Number"),
                  SizedBox(
                    height: AppStyle.textInputHeight,
                    child: PhoneFormField(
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
                      countrySelectorNavigator: CountrySelectorNavigator.dialog(
                        searchBoxDecoration: InputDecoration(
                          contentPadding: EdgeInsets.only(top: 15, left: 5),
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
                              Theme.of(context).textTheme.displayMedium!.color,
                        ),
                        subtitleStyle: TextStyle(
                          color:
                              Theme.of(context).textTheme.displayMedium!.color,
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
                      keyboardAppearance:
                          Theme.of(context).colorScheme.brightness,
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
                              Theme.of(context).textTheme.headlineSmall!.color,
                          // color: AppColors.pureBlackColor,
                        ),
                      ),
                      style: TextStyle(
                        letterSpacing: 1,
                        color: Theme.of(context).textTheme.headlineSmall!.color,
                        // color: AppColors.pureBlackColor,
                      ),
                      shouldLimitLengthByCountry: true,
                      decoration: InputDecoration(
                        hintText: 'Phone Number',

                        fillColor:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                        filled: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppStyle.borderRadiusButton,
                          ),
                          borderSide: BorderSide(
                            color:
                                controller
                                            .phoneController
                                            .initialValue
                                            .nsn
                                            .isNotEmpty &&
                                        controller.validationMap["phone"] !=
                                            false
                                    ? Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant
                                    : controller.validationMap["phone"] != ""
                                    ? AppColors.redColor
                                    : controller.validationMap["phone"] == ""
                                    ? Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant
                                    : Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                            width: 2.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(
                            color:
                                controller.validationMap["phone"] != ""
                                    ? AppColors.redColor
                                    : Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                            width: 2.0,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(
                            color:
                                controller.validationMap["phone"] != ""
                                    ? AppColors.redColor
                                    : AppColors.outLineGrayColor400,
                            width: 2.0,
                          ),
                        ),

                        //     suffix:
                        contentPadding: EdgeInsets.only(top: 12),
                        hintStyle: TextStyle(
                          fontSize: 15.0,
                          fontFamily: fontfamily,
                          color:
                              Theme.of(context).textTheme.headlineSmall!.color,
                          fontStyle: FontStyle.normal,
                        ),
                      ),
                    ),
                  ),
                  controller.validationMap["phone"] == ""
                      ? SizedBox()
                      : validationError(controller.validationMap["phone"]),

                  CommonHeadingText(name: "Email"),
                  CustomTextField(
                    controller: controller.emailController,

                    fillColor: Theme.of(context).colorScheme.onSurfaceVariant,
                    cPadding: EdgeInsets.only(left: 10, top: 10),
                    hintText: "eg : JhonDoe@gmail.com",

                    keyboardType: TextInputType.emailAddress,
                    isValidation:
                        controller.validationMap["email"] != "" ? true : false,
                    error: controller.validationMap["email"],
                    disableBorderColor: AppColors.transparentColor,

                    numberOfLines: 1,
                  ),
                  CommonHeadingText(name: "Messages"),

                  Container(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppStyle.borderRadiusButton,
                      ),
                    ),
                    child: TextField(
                      style: TextStyle(
                        letterSpacing: 1,
                        color: Theme.of(context).textTheme.titleMedium!.color,
                      ),
                      keyboardType: TextInputType.multiline,
                      maxLines: 6,
                      controller: controller.messageController,
                      minLines: 4,
                      keyboardAppearance:
                          Theme.of(context).colorScheme.brightness,
                      decoration: InputDecoration(
                        hintStyle: TextStyle(
                          color: Color(0xffAFAFAF),
                          fontSize: 15.0,
                          fontFamily: fontfamily,
                          height: 1.4,
                        ),
                        hintText: "Write a message",
                        fillColor:
                            Theme.of(context).colorScheme.surfaceContainer,
                        filled: true,
                        // Single source of truth for all borders
                        enabledBorder: _getBorder(controller),
                        disabledBorder: _getBorder(controller),
                        focusedBorder: _getBorder(controller),
                        // Add errorBorder if showing validation text
                        errorBorder:
                            controller.validationMap["message"] != ""
                                ? OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppStyle.borderRadiusButton,
                                  ),
                                  borderSide: BorderSide(
                                    color: AppColors.redColor,
                                    width: 2.0,
                                  ),
                                )
                                : _getBorder(controller),
                        errorStyle: TextStyle(
                          color: AppColors.redColor,
                          fontSize: 12,
                        ),
                        errorMaxLines: 2,
                      ),
                      onTapOutside: (PointerDownEvent event) {
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                    ),
                  ),

                  controller.validationMap["message"] != ""
                      ? validation(controller.validationMap["message"]!)
                      : SizedBox(),
                ],
              ),
        ),
      ),
    );
  }
  OutlineInputBorder _getBorder(RequestedCallController controller) {
    final hasError = controller.validationMap["message"] != "";
    final hasText = controller.messageController.text.trim().isNotEmpty;

    Color borderColor;
    if (hasError) {
      borderColor = AppColors.redColor;
    } else if (hasText) {
      borderColor = AppColors.darkGreen;
    } else {
      borderColor = AppColors.transparentColor;
    }

    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
      borderSide: BorderSide(color: borderColor, width: 2.0),
    );
  }

  Column locationWidegt(
    BuildContext context,
    RequestedCallController controller,
  ) {
    return Column(
      children: [
        commonVerticalSpace(0.01),
        CustomTextField(
          onCLick: () {
            Navigator.pushNamed(
              context,
              setLocationMapRoute,
              arguments:
                  Platform.isAndroid
                      ? {
                        "location": controller.currentPosition,
                        "address": controller.addressController.text,
                      }
                      : {
                        "location": controller.appleCurrentPosition,
                        "address": controller.addressController.text,
                      },
            ).then((value) async {
              if (value != null) {
                final list =
                    value as List<dynamic>; // or List<Map<String, dynamic>>
                final currentLocation = list[0]["CurrentLocation"];
                final address = list[0]["address"];

                if (address == "") {
                  if (Platform.isIOS) {
                    final result =
                        await AppAppleLocationService()
                            .initializeLiveLocation();
                    var _currentPosition = result['latLng'] as LatLng;

                    _requestedCallController!.setCurrentLocation(
                      LatLng(
                        _currentPosition.latitude,
                        _currentPosition.latitude,
                      ),
                      "",
                    );
                  } else {
                    final result =
                        await AppGoogleLocationService()
                            .initializeLiveLocation();
                    var _currentPosition = result['latLng'] as LatLng;
                    _requestedCallController!.setCurrentLocation(
                      LatLng(
                        _currentPosition.latitude,
                        _currentPosition.latitude,
                      ),
                      "",
                    );
                  }
                } else {
                  _requestedCallController!.setCurrentLocation(
                    currentLocation,
                    address,
                  );
                }
              }
            });
          },
          controller: controller.addressController,

          readOnly: true,
          fillColor: Theme.of(context).colorScheme.onSurfaceVariant,
          cPadding: EdgeInsets.only(left: 10, top: 10),
          hintText: "Search your Address",

          keyboardType: TextInputType.text,
          isValidation:
              controller.validationMap["address"] != "" ? true : false,
          error: controller.validationMap["address"],
          disableBorderColor: AppColors.transparentColor,

          numberOfLines: 1,
        ),

        commonVerticalSpace(0.01),
        IgnorePointer(
          ignoring: true,
          child: Container(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            width: double.infinity,
            height: 150,
            child: Consumer<RequestedCallController>(
              builder:
                  (context, mapProvider, child) =>
                      Platform.isAndroid
                          ? google_maps.GoogleMap(
                            initialCameraPosition: google_maps.CameraPosition(
                              target: mapProvider.currentPosition,
                              zoom: 14.0,
                            ),
                            markers:
                                controller.currentPosition.latitude == 0.0
                                    ? {}
                                    : mapProvider.googleMarkers,
                            onMapCreated: mapProvider.setMapController,
                            myLocationEnabled: false,
                            zoomControlsEnabled: false,
                            // Other map options as needed...
                          )
                          : AppleMap(
                            onMapCreated: mapProvider.setMapController,
                            initialCameraPosition: CameraPosition(
                              target: mapProvider.appleCurrentPosition,
                              zoom: 14.0,
                            ),
                            annotations:
                                controller.appleCurrentPosition.latitude == 0.0
                                    ? null
                                    : mapProvider.appleMarkers,
                          ),
            ),
          ),
        ),

        commonVerticalSpace(0.01),
      ],
    );
  }

  Column personalDetail(RequestedCallController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonHeadingText(name: "First Name"),
        CustomTextField(
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
            FilteringTextInputFormatter.deny(
              RegExp(r'\s+'),
              replacementString: ' ',
            ), // prevent first space
            LengthLimitingTextInputFormatter(50),
          ],
          disableBorderColor: AppColors.transparentColor,

          controller: controller.firstNameController,
          cPadding: EdgeInsets.only(left: 10, top: 10),
          hintText: "Enter your first name",
          keyboardType: TextInputType.text,
          fillColor: Theme.of(context).colorScheme.onSurfaceVariant,
          isValidation:
              controller.validationMap["firstName"] != "" ? true : false,
          error: controller.validationMap["firstName"],

          numberOfLines: 1,
          onChanged: (value) {
            final trimmed = value.trimLeft();
            if (trimmed != value) {
              controller.firstNameController.value = TextEditingValue(
                text: trimmed,
                selection: TextSelection.collapsed(offset: trimmed.length),
              );
            }
          },
          // suffixicon:checkIcon(   controller.validationMap["firstName"] == ""?"22":"")
        ),
        CommonHeadingText(name: "Last Name"),
        CustomTextField(
          fillColor: Theme.of(context).colorScheme.onSurfaceVariant,

          cPadding: EdgeInsets.only(left: 10, top: 10),
          hintText: "Enter your last name",
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
            FilteringTextInputFormatter.deny(
              RegExp(r'\s+'),
              replacementString: ' ',
            ), // prevent first space
            LengthLimitingTextInputFormatter(50),
            // Deny spaces
          ],
          disableBorderColor: AppColors.transparentColor,
          keyboardType: TextInputType.text,
          controller: controller.lastNameController,
          isValidation:
              controller.validationMap["lastName"] != "" ? true : false,
          error: controller.validationMap["lastName"],
          numberOfLines: 1,
          onChanged: (value) {
            final trimmed = value.trimLeft();
            if (trimmed != value) {
              controller.firstNameController.value = TextEditingValue(
                text: trimmed,
                selection: TextSelection.collapsed(offset: trimmed.length),
              );
            }
          },
        ),
      ],
    );
  }

  RenderObjectWidget validation(String error) {
    printLog("error", error.toString());
    return error == "strength" || error == ""
        ? SizedBox()
        : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            commonVerticalSpace(0.01),
            AppText(
              text: error,
              style: AppTextStyle.regular,
              textSize: 14.0,
              color: AppColors.redColor,
              lineHeight: 1.4,
            ),
            commonVerticalSpace(0.01),
          ],
        );
  }
}
