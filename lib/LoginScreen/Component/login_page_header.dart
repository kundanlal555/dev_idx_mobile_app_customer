import 'package:cached_network_image/cached_network_image.dart';

import '../../AppUtils/app_export_file.dart';

class LoginPageHeader extends StatelessWidget {
  const LoginPageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          commonVerticalSpace(0.08),
          PrefUtils().loadCompanyDetail() == null
          ||
              PrefUtils()
                  .loadCompanyDetail()!
                  .primaryLogoFile==null
              ? Transform.scale(
                scale: 1.5,
                child: Image.asset(
                  AssetsImage.logoPngIcon,
                  width: 50,
                  height: 50,
                ),
              )
              : CachedNetworkImage(
            memCacheWidth: 120,
            memCacheHeight:120, // ✅ Full height cache
            imageUrl:   PrefUtils()
                .loadCompanyDetail()!
                .primaryLogoFile!
                .fileUrl ??"",
            imageBuilder: (context, imageProvider) => Container(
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
            progressIndicatorBuilder: (context, url, downloadProgress) =>
                Center(child: CircularProgressIndicator()),
            errorWidget: (context, url, error) =>Transform.scale(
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



          commonVerticalSpace(0.03),
          AppText(
            text:
                PrefUtils().loadCompanyDetail() == null
                    ? "IDX Client"
                    : PrefUtils().loadCompanyDetail()?.company.legalName ?? "",
            fontWeight: FontWeight.w800,
            textSize: 24.0,
          ),
          commonVerticalSpace(0.03),

          // commonVerticalSpace(0.06),
        ],
      ),
    );
  }
}
