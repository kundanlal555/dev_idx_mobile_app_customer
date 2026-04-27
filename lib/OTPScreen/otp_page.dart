import '../AppUtils/app_export_file.dart';

class OtpPage extends StatelessWidget {
  const OtpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),

      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        child: SingleChildScrollView(
          child: Consumer<OTPController>(
            builder:
                (context, controller, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CommonHeaderPart(backButton: true),
                    commonVerticalSpace(0.02),
                    AppText(
                      text:
                          "An OTP was sent to the register ${controller.email==""?'phone number':'email'}. Please provide the OTP below to forget the password",
                      lineHeight: 1.4,
                      style: AppTextStyle.regular,
                      textSize: 14.0,
                      color: AppColors.lightLittleGray,
                      textAlign: TextAlign.center,
                    ),
                    commonVerticalSpace(0.02),
                    AppText(
                      text: "OTP via email",
                      lineHeight: 1.4,
                      style: AppTextStyle.medium,
                      textSize: 16.0,
                      textAlign: TextAlign.center,
                    ),

                    commonVerticalSpace(0.03),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        OTPDigitTextFieldBox(
                          first: false,
                          last: false,
                          code: (val) {},
                          fieldcontroller: controller.firstOtpController,
                        ),
                        commonHorizontalSpace(0.04),

                        OTPDigitTextFieldBox(
                          first: false,
                          last: false,
                          code: (val) {},
                          fieldcontroller: controller.secondOtpController,
                        ),
                        commonHorizontalSpace(0.04),
                        OTPDigitTextFieldBox(
                          first: false,
                          last: false,
                          code: (val) {},
                          fieldcontroller: controller.thirdOtpController,
                        ),
                        commonHorizontalSpace(0.04),
                        OTPDigitTextFieldBox(
                          first: false,
                          last: true,
                          fieldcontroller: controller.fourOtpController,
                          code: (val) {
                            FocusManager.instance.primaryFocus?.unfocus();
                            //     ? Navigator.pushNamed(
                            //     context, '/resetPasswordScreen')
                            //     : Navigator.pushNamed(
                            //     context, '/createPinScreen');
                          },
                        ),
                      ],
                    ),

                    // controller.isFormValid?SizedBox():      commonVerticalSpace(0.02),
                    // controller.isFormValid?SizedBox():   AppText(
                    //   text: "OTP is invalid",
                    //   lineHeight: 1.4,
                    //   color: AppColors.redColor,
                    //   style: AppTextStyle.medium,
                    //   textSize: 14.0,
                    //   textAlign: TextAlign.center,
                    // ),
                    commonVerticalSpace(0.02),


                    controller.secondsRemaining != 0
                        ? RichText(
                      text: TextSpan(
                        text: "Resend code in",
                        style: TextStyle(
                          color:
                          Theme.of(
                            context,
                          ).textTheme.titleMedium!.color,
                          fontFamily: fontfamily,
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text:
                            " ${controller.secondsRemaining ~/ 60}:${(controller.secondsRemaining % 60).toString().padLeft(2, '0')}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                              fontFamily: fontfamily,
                            ),
                          ),
                        ],
                      ),
                    )
                        : RichText(
                          text: TextSpan(
                            text: "Don't receive the email ? ",
                            style: TextStyle(
                              color:
                                  Theme.of(
                                    context,
                                  ).textTheme.displaySmall!.color,
                              fontSize: 14.0,
                              fontWeight: FontWeight.w400,
                              fontFamily: fontfamily,
                            ),
                            children: <TextSpan>[
                              TextSpan(
                                text: 'Click to resend',
                                recognizer:
                                    TapGestureRecognizer()
                                      ..onTap = () => controller.recentOtp(),
                                style: TextStyle(
                                  color: AppColors.littleBlueColor,
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: fontfamily,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}

Widget _buildActionButtons(BuildContext context) {
  return SizedBox(
    width: double.maxFinite,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.5,
          height: 54,
          child: Consumer<OTPController>(
            builder:
                (context, controller, child) => ElevatedButton(
                  onPressed: () {
                    if (controller.firstOtpController.text != "" &&
                        controller.secondOtpController.text != "" &&
                        controller.thirdOtpController.text != "" &&
                        controller.fourOtpController.text != "") {
                   controller.verifyOTP();
                    } else {
                      getFailedMessage("Please enter the correct OTP");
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

class OTPDigitTextFieldBox extends StatefulWidget {
  final bool? first;
  final bool? last;
  final Function code;
  final TextEditingController? fieldcontroller;

  const OTPDigitTextFieldBox({
    super.key,
    required this.first,
    required this.last,
    required this.code,
    required this.fieldcontroller,
  });

  @override
  State<OTPDigitTextFieldBox> createState() => _OTPDigitTextFieldBoxState();
}

class _OTPDigitTextFieldBoxState extends State<OTPDigitTextFieldBox> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();

    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      clipBehavior: Clip.none,
      duration: Duration(milliseconds: 200),
      width: 48,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),

        boxShadow:
            _isFocused
                ? [
                  BoxShadow(
                    color: Color(0xff000000).withAlpha(80),
                    blurRadius: 4,
                    offset: const Offset(0, 4),
                  ),
                ]
                : [],
      ),
      child: TextFormField(
        obscureText: true,
        keyboardAppearance: Theme.of(context).colorScheme.brightness,
        decoration: InputDecoration(
          filled: true,
          //
          fillColor: Theme.of(context).colorScheme.primaryContainer,

          // AppColors.whiteColor,

          //
          border: InputBorder.none,

          disabledBorder: InputBorder.none,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: BorderSide(
              color:
                  Theme.of(context).colorScheme.primaryContainer ==
                          AppColors.whiteColor
                      ? Color(0xffBCBCBC)
                      : Theme.of(context).colorScheme.primaryContainer,
            ),
          ),
          focusedBorder: InputBorder.none,
        ),
        controller: widget.fieldcontroller,
        focusNode: _focusNode,
        textAlign: TextAlign.center,
        style: TextStyle(
          letterSpacing: 1,

          color: Theme.of(context).textTheme.titleMedium!.color,
          // color: AppColors.pureBlackColor,
        ),
        keyboardType: TextInputType.numberWithOptions(
          signed: false,
          decimal: false,
        ),

        // textInputAction: TextInputAction.done,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
          FilteringTextInputFormatter.deny(' '),
        ],
        onChanged: (value) {
          if (value.length == 1 && widget.last == false) {
            widget.code(value);
            FocusScope.of(context).nextFocus();
          } else if (value.isEmpty && widget.first == false) {
            FocusScope.of(context).previousFocus();
          } else if (value.length == 1 && widget.last == true) {
            widget.code(value);
          }
        },
        onTapOutside: (PointerDownEvent event) {
          FocusManager.instance.primaryFocus?.unfocus();
        },
      ),
    );
  }
}
