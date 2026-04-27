import '../AppUtils/app_export_file.dart';

class CommonStrongPasswordValidation extends StatelessWidget {
   PasswordStrength text;

   CommonStrongPasswordValidation({required this.text, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        commonVerticalSpace(0.015),
      Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 210,
          height: 5,
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            physics: NeverScrollableScrollPhysics(),
            itemCount: 4,
            itemBuilder: (BuildContext context, int index) {
              return Padding(
                padding: EdgeInsets.only(left: 2, right: 2),
                child: SizedBox(
                  width: 45,
                  height: 5,
                  child: LinearProgressIndicator(
                    color:
                    text == PasswordStrength.Weak
                        ? poorColor(text, index)
                        : text == PasswordStrength.Medium
                        ? mediumColor(text, index)
                        : AppColors.darkGreen,

                    borderRadius: BorderRadius.circular(8),
                    value: 1,
                  ),
                ),
              );
            },
          ),
        ),
        // SizedBox(
        //   width: 210,
        //
        //   child: Row(
        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //     children: [
        //       SizedBox(
        //         width: 45,
        //         height: 5,
        //         child: LinearProgressIndicator(
        //           color: Color(0xff4F8112),
        //
        //           borderRadius: BorderRadius.circular(8),
        //           value: 1,
        //         ),
        //       ),
        //       SizedBox(
        //         width: 50,
        //         height: 5,
        //         child: LinearProgressIndicator(
        //           color: Color(0xff4F8112),
        //
        //           borderRadius: BorderRadius.circular(8),
        //           value: 1,
        //         ),
        //       ),
        //       SizedBox(
        //         width: 50,
        //         height: 5,
        //         child: LinearProgressIndicator(
        //           color: Color(0xff4F8112),
        //
        //           borderRadius: BorderRadius.circular(8),
        //           value: 1,
        //         ),
        //       ),
        //       SizedBox(
        //         width: 50,
        //         height: 5,
        //         child: LinearProgressIndicator(
        //           color: Color(0xff4F8112),
        //
        //           borderRadius: BorderRadius.circular(8),
        //           value: 1,
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        AppText(
          text: text.name,
          color: colorText(text),
          textSize: 14.0,
          style: AppTextStyle.extraBold,
        ),
      ],
    )
      ],
    );
  }
}

Color poorColor(PasswordStrength text, int index) {
  if (text == PasswordStrength.Weak && index == 0) {
    return AppColors.redColor;
  } else {
    return Color(0xffF3F3F3);
  }
}

Color mediumColor(PasswordStrength text, int index) {
  if (text == PasswordStrength.Medium && index < 2) {
    return Color(0xffD7E837);
  } else {
    return Color(0xffF3F3F3);
  }
}

  Color colorText(PasswordStrength text) {
    if (text == PasswordStrength.Weak) {
      return AppColors.redColor;
    } else if (text == PasswordStrength.Medium) {
      return Color(0xffD7E837);
    } else {
      return AppColors.darkGreen;
    }
  }

