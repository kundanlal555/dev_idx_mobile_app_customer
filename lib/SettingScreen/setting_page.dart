import 'package:idx_client_app/CommonWidget/common_svg_picture_widget.dart';

import '../AppUtils/app_export_file.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Consumer<SettingController>(
          builder:
              (context, controller, child) => Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    ///color222222
                    decoration: BoxDecoration(
                      // color: Theme.of(context).colorScheme.onPrimaryContainer,

                      // boxShadow: [
                      //   BoxShadow(
                      //     color: AppColors.blackColor.withAlpha(30),
                      //     offset: Offset(0, 4),
                      //     blurRadius: 4.0,
                      //   ),
                      // ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20),
                      child: Column(
                        children: [
                          commonVerticalSpace(0.06),
                          Center(
                            child: SizedBox(
                              width: 200,
                              height: 100,
                              child: NetworkImageWidget(
                                fit: BoxFit.contain,

                                imageUrl:
                                PrefUtils()
                                    .getUserModel()
                                    ?.companySetting!
                                    .primaryLogoFile==null?"":
                                    PrefUtils()
                                        .getUserModel()
                                        ?.companySetting!
                                        .primaryLogoFile!
                                        .fileUrl,
                                firstName:
                                    PrefUtils()
                                        .getUserModel()
                                        ?.companySetting
                                        ?.user
                                        ?.firstName ??
                                    "",
                                lastName:
                                    PrefUtils()
                                        .getUserModel()
                                        ?.companySetting
                                        ?.user
                                        ?.lastName ??
                                    "",
                              ),
                            ),
                          ),
                          commonVerticalSpace(0.02),
                          AppText(
                            text:
                                "${PrefUtils().getUserModel()?.companySetting?.user?.firstName ?? ""} ${PrefUtils().getUserModel()?.companySetting?.user?.lastName ?? ""}",
                            style: AppTextStyle.medium,
                            textSize: 22.0,
                            color:
                                Theme.of(context).textTheme.titleLarge!.color,
                          ),
                          commonVerticalSpace(0.012),
                          AppText(
                            text:
                                PrefUtils()
                                    .getUserModel()
                                    ?.companySetting
                                    ?.company
                                    .legalName ??
                                "",
                            style: AppTextStyle.medium,
                            textSize: 14.0,
                            color:
                                Theme.of(context).textTheme.titleLarge!.color,
                          ),
                          commonVerticalSpace(0.015),
                        ],
                      ),
                    ),
                  ),
                  commonVerticalSpace(0.02),
                  ListView.builder(
                    padding: EdgeInsets.only(left: 5, right: 5),
                    itemCount: settingTitle.length,
                    physics: NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder: (context, i) {
                      return Padding(
                        padding: EdgeInsets.all(12),
                        child: InkWell(
                          splashColor: Colors.transparent,
                          // You can adjust or remove to change effect
                          highlightColor: Colors.transparent,
                          onTap: () {
                            controller.openPage(i, context);
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    width: 25,
                                    height: 25,
                                    settingTitle[i][0],
                                    color: Theme.of(context).iconTheme.color,
                                  ),

                                  commonHorizontalSpace(0.04),
                                  AppText(text: settingTitle[i][1]),
                                ],
                              ),
                              Icon(Icons.arrow_forward_ios, size: 15,color:Theme.of(context).colorScheme.onPrimaryFixed,),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  Padding(
                    padding: EdgeInsets.only(left: 20, right: 20),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        commonVerticalSpace(0.01),
                        Divider(),
                        commonVerticalSpace(0.07),
                        GestureDetector(
                          onTap: () {
                            controller.setLogout();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CommonSvgPictureWidget(
                                width: 25,
                                height: 25,
                                image: AssetsImage.logoutIcon,
                                color: AppColors.redColor,
                              ),

                              commonHorizontalSpace(0.04),
                              AppText(
                                text: "Logout",
                                color: AppColors.redColor,
                              ),
                            ],
                          ),
                        ),
                        commonVerticalSpace(0.18),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, sendFeedBackRoute);
                          },
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: AppText(
                              text: "Send Feedback",
                              style: AppTextStyle.regular,
                              textSize: 12.0,
                            ),
                          ),
                        ),

                        commonVerticalSpace(0.015),
                        GestureDetector(
                          onTap: () {

                          },
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: AppText(
                              text: "Privacy",
                              style: AppTextStyle.regular,
                              textSize: 12.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        ),
      ),
    );
  }
}
