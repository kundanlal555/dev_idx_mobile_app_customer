import '.././AppUtils/app_export_file.dart';
import 'Controller/verify_otp_controller.dart';

class VerifyProfilePage extends StatelessWidget {
  final String titleAppBar;
  final String title;
  final String titleOtp;

  const VerifyProfilePage({
    required this.titleAppBar,
    required this.title,
    required this.titleOtp,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: titleAppBar),
      body: Padding(
        padding: EdgeInsets.only(right: 15, left: 15),
        child: Consumer<VerifyOTPController>(
          builder:
              (context, controller, child) => Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  commonVerticalSpace(0.05),
                  Center(
                    child: AppText(
                      text: title,
                      textSize: 14.0,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.regular,
                      color: AppColors.lightLittleGray,
                      lineHeight: 1.5,
                    ),
                  ),
                  commonVerticalSpace(0.025),
                  Center(
                    child: AppText(
                      text: titleOtp,
                      textSize: 16.0,
                      style: AppTextStyle.medium,
                    ),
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
                          // arguments == true
                          //     ? Navigator.pushNamed(
                          //     context, '/resetPasswordScreen')
                          //     : Navigator.pushNamed(
                          //     context, '/createPinScreen');
                        },
                      ),
                    ],
                  ),
                  commonVerticalSpace(0.025),
                  Center(
                    child:
                        controller.secondsRemaining != 0
                            ? RichText(
                              text: TextSpan(
                                text: "Resend code in ",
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
                              color: Color(0xFF6B6B6B),
                              fontSize: 14.0,
                              fontWeight: FontWeight.w400,
                              fontFamily: fontfamily,
                            ),
                            children: <TextSpan>[
                              TextSpan(
                                text: 'Click to resend',
                                recognizer:
                                TapGestureRecognizer()
                                  ..onTap = () {
                                    if (controller.secondsRemaining == 0) {
                                      controller.setSignController(
                                        titleAppBar,
                                      );
                                    }
                                  },
                                style: TextStyle(
                                  color: AppColors.littleBlueColor,
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: fontfamily,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ),
                  commonVerticalSpace(0.01),

                ],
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
            child: Consumer<VerifyOTPController>(
              builder:
                  (context, controller, child) => ElevatedButton(
                    onPressed: () {
                      if (controller.firstOtpController.text.isNotEmpty &&
                          controller.secondOtpController.text.isNotEmpty &&
                          controller.thirdOtpController.text.isNotEmpty &&
                          controller.fourOtpController.text.isNotEmpty) {
                        if (controller.profileRoute == true) {
                          controller.verifyEmailPhone();
                        } else {
                          controller.verifyOTP();
                        }
                      } else {
                        getFailedMessage("Enter valid OTP");
                      }
                    },
                    child: Text(
                      "Verify",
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
