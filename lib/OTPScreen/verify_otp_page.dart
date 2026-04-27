import '../AppUtils/app_export_file.dart';

class VerifyOtpPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final String text;

  const VerifyOtpPage({
    required this.title,
    required this.subtitle,
    required this.text,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      appBar: AppBar(
        title: AppText(
          text: "Verify your phone number",
          style: AppTextStyle.medium,
          textSize: 18.0,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            commonVerticalSpace(0.02),
            Center(
              child: AppText(
                text: "We sent a code to +1 3214567890",
                textSize: 16.0,
                style: AppTextStyle.regular,
              ),
            ),
            commonVerticalSpace(0.03),
            Center(
              child: AppText(
                text: "Enter your OTP code here",
                textSize: 16.0,
                style: AppTextStyle.regular,
              ),
            ),
            commonVerticalSpace(0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                OTPDigitTextFieldBox(
                  first: false,
                  last: false,
                  code: (val) {},
                  fieldcontroller: null,
                ),
                commonHorizontalSpace(0.04),

                OTPDigitTextFieldBox(
                  first: false,
                  last: false,
                  code: (val) {},
                  fieldcontroller: null,
                ),
                commonHorizontalSpace(0.04),
                OTPDigitTextFieldBox(
                  first: false,
                  last: false,
                  code: (val) {},
                  fieldcontroller: null,
                ),
                commonHorizontalSpace(0.04),
                OTPDigitTextFieldBox(
                  first: false,
                  last: true,
                  fieldcontroller: null,
                  code: (val) {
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
            RichText(
              text: TextSpan(
                text: "Don't receive the email ? ",
                style: TextStyle(
                  color: AppColors.grayTextColor,
                  fontSize: 14.0,
                  fontWeight: FontWeight.w400,
                  fontFamily: fontfamily,
                ),
                children: <TextSpan>[
                  TextSpan(
                    text: 'Click to resend',
                    recognizer:
                        TapGestureRecognizer()
                          ..onTap =
                              () => Navigator.pushNamed(context, signupRoute,
                                arguments: {
                                  "token":""
                                },
                              ),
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
          ],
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
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, resetPasswordRoute);
              },

              child: Text(
                "Verify",
                style: Theme.of(
                  context,
                ).elevatedButtonTheme.style?.textStyle?.resolve({}),
              ),
            ),
          ),
          commonVerticalSpace(0.03),
        ],
      ),
    );
  }
}
