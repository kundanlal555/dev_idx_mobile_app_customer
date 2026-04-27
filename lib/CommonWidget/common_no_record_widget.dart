

import '../AppUtils/app_export_file.dart';

class NoRecordFoundWidget extends StatelessWidget {
  final VoidCallback onCLick;
  final String subTitle;
  String ?title;
   NoRecordFoundWidget({super.key,required this.onCLick, required this.subTitle,this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        commonVerticalSpace(0.05),
        Center(
          child: SvgPicture.asset(
            AssetsImage.noRecordFound,
            width: 200,
            height: 200,
            // colorFilter: ColorFilter.mode(
            //     AppColors.pureBlackColor,
            //     BlendMode.srcIn)
          ),
        ),
        commonVerticalSpace(0.05),
        AppText(
          text:title?? "No Records Found",
          textSize: 24.0,
          fontWeight: FontWeight.w700,
        ),
        commonVerticalSpace(0.02),
        Padding(
          padding: const EdgeInsets.only(left: 12,right: 12),
          child: AppText(
            text: subTitle,
            textSize: 14.0,
            fontWeight: FontWeight.w500,
            lineHeight: 1.4,
            textAlign: TextAlign.center,
          ),
        ),
        commonVerticalSpace(0.12),
        // Center(
        //   child: SizedBox(
        //       width: MediaQuery.of(context).size.width * 0.75,
        //       height: 52,
        //       child: CustomButtonWidget(
        //         loader: false,
        //         onCLick: onCLick,
        //         name: 'Try again ',
        //       )),
        // ),

      ],
    );
  }
}
