import 'package:cached_network_image/cached_network_image.dart';
import '../../CommonWidget/common_svg_picture_widget.dart';

import '../AppUtils/app_export_file.dart';

class CommonHeaderPart extends StatelessWidget {
  bool backButton = false;
  bool? isSignUpButton = false;

  CommonHeaderPart({required this.backButton, this.isSignUpButton, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        commonVerticalSpace(0.07),

        backButton ||isSignUpButton!=true
            ? GestureDetector(
              onTap: () {
                if (isSignUpButton == true) {


                  PrefUtils().getUserModel()==null
                      ? Navigator.pushNamedAndRemoveUntil(
                        navigatorGlobalKey.currentState!.context,
                        loginRoute,
                        (route) => false,
                      )
                      : Navigator.pop(context);
                } else {
                  Navigator.pop(context);
                }
              },
              child: Align(
                alignment: Alignment.topLeft,
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor:
                      Theme.of(context).colorScheme.onSurfaceVariant,
                  child: Transform.scale(
                    scale: 0.6,
                    child: CommonSvgPictureWidget(
                      width: 25,
                      height: 25,

                      color: Theme.of(context).iconTheme.color!,
                      image: AssetsImage.forwardSVG,
                    ),
                  ),
                ),
              ),
            )
            : Align(
          alignment: Alignment.topLeft,
          child: CircleAvatar(
            radius: 15,
            backgroundColor:
            Colors.transparent,

          ),
        ),

        PrefUtils().loadCompanyDetail() == null ||
                PrefUtils().loadCompanyDetail()!.primaryLogoFile == null
            ? Transform.scale(
              scale: 1.4,
              child: Image.asset(
                AssetsImage.logoPngIcon,
                width: 50,
                height: 50,
              ),
            )
            : CachedNetworkImage(
              memCacheWidth: 150,
              memCacheHeight: 150,
              // ✅ Full height cache
              imageUrl:
                  PrefUtils().loadCompanyDetail()!.primaryLogoFile!.fileUrl ??
                  "",
              imageBuilder:
                  (context, imageProvider) => Container(
                    height: 150,

                    width: 200,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.contain, // ✅ Covers entire area
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
              progressIndicatorBuilder:
                  (context, url, downloadProgress) =>
                      Center(child: CircularProgressIndicator()),
              errorWidget:
                  (context, url, error) => Transform.scale(
                    scale: 1.5,
                    child: Image.asset(
                      AssetsImage.logoPngIcon,
                      width: 50,
                      height: 50,
                    ),
                  ),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
        commonVerticalSpace(0.025),
        AppText(
          text:
              PrefUtils().loadCompanyDetail() == null
                  ? "IDX Client"
                  : PrefUtils().loadCompanyDetail()?.company.legalName ?? "",
          fontWeight: FontWeight.w800,
          textSize: 24.0,
        ),
        PrefUtils().loadCompanyDetail() == null
            ? commonVerticalSpace(0.02)
            : commonVerticalSpace(0.04),
        // commonVerticalSpace(0.06),
        // Center(
        //   child: AppText(
        //     text: "The Spaces",
        //     fontWeight: FontWeight.w500,
        //     textSize: 24.0,
        //   ),
        // ),
      ],
    );
  }
}
