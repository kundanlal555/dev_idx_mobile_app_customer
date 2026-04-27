import '../../AppUtils/app_style.dart';

import '../AppUtils/app_export_file.dart';

typedef StringToVoidFunc = void Function(String);

class CustomTextField extends StatelessWidget {
  final String? hintText;
  final int? lines;
  final bool? isValidation;
  final String? error;
  final bool? obsecureText;
  final Color? borderColor;
  final Widget? preffixicon;
  final Widget? suffixicon;
  final Color? hintTextColor;
  final Color? prefixIconColor;
  final int? numberOfLines;
  final int? minOfLines;
  final double? width;
  final EdgeInsetsGeometry? cPadding;
  final bool? readOnly;
  final TextInputAction? textInputAction;
  final FontWeight? hintFontWeight;
  final double? hintTextSize;
  final TextInputType? keyboardType;
  final bool? enabled;
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;
  final StringToVoidFunc? onChanged;
  final StringToVoidFunc? onFieldSubmitted;
  final VoidCallback? onCLick;
  final double? height;
  final FocusNode? focusNode;
  final FormFieldValidator<String>? userValidator;
  final InputDecoration? decorationBox;
  final bool? autofocus;
  final Color? fillColor;
  final bool? disableBorder;
  final Color? disableBorderColor;

  const CustomTextField({
    super.key,
    this.onChanged,
    this.hintText,
    this.lines,
    this.obsecureText,
    this.borderColor,
    this.preffixicon,
    this.hintTextColor,
    this.prefixIconColor,
    this.numberOfLines,
    this.cPadding,
    this.isValidation,
    this.suffixicon,
    this.readOnly,
    this.textInputAction,
    this.hintFontWeight,
    this.hintTextSize,
    this.fillColor,
    this.keyboardType,
    this.enabled,
    this.controller,
    this.inputFormatters,
    this.width,
    this.onFieldSubmitted,
    this.onCLick,
    this.height,
    this.userValidator,
    this.focusNode,
    this.decorationBox,
    this.error,
    this.minOfLines,
    this.autofocus,
    this.disableBorder,
    this.disableBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: numberOfLines == null ? null : AppStyle.textInputHeight,
          child: TextFormField(

            keyboardAppearance:
            Theme.of(context).colorScheme.brightness,
            onChanged: onChanged,
            focusNode: focusNode,
            autofocus: autofocus ?? false,
            inputFormatters: inputFormatters,
            controller: controller,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            enabled: enabled,
            obscuringCharacter: "*",
            obscureText: obsecureText ?? false,
            readOnly: readOnly ?? false,
            maxLines: numberOfLines,
            minLines: minOfLines,
            style: TextStyle(
              letterSpacing: 1,

              color: Theme.of(context).textTheme.titleMedium!.color,
              // color: AppColors.pureBlackColor,
            ),
            decoration:
                decorationBox ??
                InputDecoration(
                  fillColor:
                      fillColor ?? Theme.of(context).inputDecorationTheme.fillColor,
                  // AppColors.whiteColor,
                  filled: true,
                  suffixIconColor: AppColors.grayLightTextColor,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppStyle.borderRadiusButton,
                    ),
                    borderSide: BorderSide(
                      color:
                          disableBorder == true &&
                                  controller!.text.isNotEmpty &&
                                  isValidation == false
                              ? AppColors.transparentColor
                              : controller != null &&
                                  controller!.text.isNotEmpty &&
                                  isValidation == false
                              ? disableBorderColor ?? AppColors.darkGreen
                              : isValidation == true && error != ""
                              ? AppColors.redColor
                              : AppColors.transparentColor,
                      //AppColors.outLineGrayColor400,
                      width: 2.0,
                    ),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppStyle.borderRadiusButton,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(
                      color:
                          isValidation == true && error != ""
                              ? AppColors.redColor
                              : AppColors.transparentColor,
                      width: 1.0,
                    ),
                  ),
                  hintStyle: TextStyle(
                    color: hintTextColor ?? Color(0xffAFAFAF),
                    fontSize: hintTextSize ?? 15.0,
                    fontFamily: fontfamily,
                    height: 1.4,
                  ),
                  // disabledBorder: InputBorder.none,
                  hintText: hintText ?? "",
                  // hintStyle: TextStyle(
                  //   fontWeight: hintFontWeight,
                  //   fontSize: hintTextSize ?? 15.0,
                  //   fontFamily: fontfamily,
                  //   color: AppColors.lightGray,
                  //   // Theme.of(context).inputDecorationTheme.hintStyle!.color!.withAlpha(150),
                  //   fontStyle: FontStyle.normal,
                  // ),
                  prefixIcon: preffixicon,
                  suffixIcon: suffixicon,
                  contentPadding:
                      cPadding ??
                      const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                ),
            onFieldSubmitted: onFieldSubmitted,
            onTap: onCLick,
            validator: userValidator,
            onTapOutside: (PointerDownEvent event) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
        ),

        isValidation == true ? validationError() : SizedBox(),
      ],
    );
  }

  RenderObjectWidget validationError() {
    printLog("error", error.toString());
    return error == "strength" || error == ""
        ? SizedBox()
        : Column(
          children: [
            commonVerticalSpace(0.01),
            AppText(
              text: error!,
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
