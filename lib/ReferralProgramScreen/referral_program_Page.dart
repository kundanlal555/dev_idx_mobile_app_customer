import 'package:idx_client_app/CommonWidget/common_svg_picture_widget.dart';
import 'package:share_plus/share_plus.dart';

import '../AppUtils/app_export_file.dart';

import 'package:dotted_border/dotted_border.dart';

import 'Referral_controller.dart';

class ReferralProgramPage extends StatelessWidget {
  const ReferralProgramPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Referral Program"),
      body: Padding(
        padding: EdgeInsets.only(left: 15, right: 15),
        child: SingleChildScrollView(
          child: Consumer<ReferralController>(
            builder:
                (context, provider, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: SvgPicture.asset(
                        Theme.of(context).textTheme.titleMedium!.color ==
                                AppColors.whiteColor
                            ? AssetsImage.referralProgramBlackSvg
                            : AssetsImage.referralProgramSvg,
                        width: 370,
                        height: 370,
                      ),
                    ),

                    commonVerticalSpace(0.025),
                    AppText(
                      text:
                          "Love our platform? Share it with your friends and get rewarded! Our referral program is designed to appreciate our loyal users for spreading the word.",
                      textSize: 12.0,
                      lineHeight: 1.5,
                      style: AppTextStyle.regular,
                    ),
                    commonVerticalSpace(0.025),
                    AppText(
                      text:
                          "You can still earn referral rewards by sharing your unique code.",
                      textSize: 12.0,
                      lineHeight: 1.5,
                      style: AppTextStyle.regular,
                    ),

                    commonVerticalSpace(0.04),
                    AppText(
                      text: "Share your code",
                      textSize: 12.0,
                      lineHeight: 1.5,
                      style: AppTextStyle.regular,
                    ),
                    commonVerticalSpace(0.01),
                    DottedBorder(
                      options: RoundedRectDottedBorderOptions(
                        dashPattern: [5, 5],
                        strokeWidth: 2,
                        radius: Radius.circular(5),
                        color: Color(0xffC3C3C3),
                        padding: EdgeInsets.all(14),
                        borderPadding: EdgeInsets.all(1),
                      ),

                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(
                            text: provider.notificationEnable,
                            textSize: 15.0,
                            lineHeight: 1.5,
                            style: AppTextStyle.medium,
                          ),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(
                                  text: provider.encryptedUrl,
                                ),
                              );
                            },
                            child: CommonSvgPictureWidget(
                              width: 20,
                              height: 20,
                              image: AssetsImage.copyIcon,
                              color: Theme.of(context).iconTheme.color!,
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

  Widget _buildActionButtons(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Consumer<ReferralController>(
            builder:
                (context, provider, child) => SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      SharePlus.instance.share(
                        ShareParams(
                          text: provider.encryptedUrl,
                          title: "IDX Client",
                        ),
                      );

                    },
                    child: Text(
                      "Invite Friends",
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
