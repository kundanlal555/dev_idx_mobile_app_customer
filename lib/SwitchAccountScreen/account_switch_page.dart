import 'package:idx_client_app/SwitchAccountScreen/Controller/account_switch_controller.dart';
import 'package:idx_client_app/SwitchAccountScreen/verify_password_component.dart';

import '../AppUtils/app_export_file.dart';
import '../Model/account_switch_model_response.dart';

class AccountSwitchPage extends StatelessWidget {
  AccountSwitchModel? accountSwitchModel;

  AccountSwitchPage({super.key, required this.accountSwitchModel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Consumer<AccountSwitchController>(
            builder:
                (context, controller, child) => SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: CircleAvatar(
                            radius: 12.0,

                            backgroundColor:
                                Theme.of(
                                  navigatorGlobalKey.currentState!.context,
                                ).scaffoldBackgroundColor,
                            child: Padding(
                              padding: EdgeInsets.only(left: 5),
                              child: Icon(
                                Icons.arrow_back_ios,
                                color:
                                    Theme.of(
                                      navigatorGlobalKey.currentState!.context,
                                    ).iconTheme.color,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      commonVerticalSpace(0.02),
                      AppText(
                        text: "Account Access",
                        color: AppColors.blueColor,
                        textSize: 14.0,
                        style: AppTextStyle.title,
                        lineHeight: 1.4,
                      ),
                      commonVerticalSpace(0.01),
                      AppText(
                        text: "Access Your Regional Workspace",

                        textSize: 22.0,
                        style: AppTextStyle.title,
                        lineHeight: 1.4,
                        textAlign: TextAlign.left,
                      ),

                      AppText(
                        text:
                            "you are successfully signed in.Please select your region to continue.",

                        textSize: 15.0,
                        style: AppTextStyle.regular,
                        lineHeight: 1.6,
                        textAlign: TextAlign.left,
                      ),
                      commonVerticalSpace(0.04),
                      AppText(
                        text: "Available Workspaces",
                        textSize: 17.0,
                        style: AppTextStyle.title,
                        lineHeight: 1.4,
                        textAlign: TextAlign.left,
                      ),
                      commonVerticalSpace(0.002),
                      AppText(
                        text:
                            "Select a high-performance cluster to begin your session.",
                        textSize: 14.0,
                        style: AppTextStyle.regular,
                        lineHeight: 1.4,
                        textAlign: TextAlign.left,
                      ),
                      commonVerticalSpace(0.002),
                      ListView.builder(
                        shrinkWrap: true,
                        itemCount: accountSwitchModel!.options.length,
                        // Number of items to display in the list.
                        physics: NeverScrollableScrollPhysics(),
                        // Builds each item in the list dynamically based on the index.
                        itemBuilder: (BuildContext context, int index) {
                          return Container(
                            decoration: BoxDecoration(
                              color:
                                  Theme.of(
                                    context,
                                  ).inputDecorationTheme.fillColor,
                              borderRadius: BorderRadius.circular(10),
                              shape: BoxShape.rectangle,

                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.grayLightTextColor.withAlpha(
                                    15,
                                  ),
                                  offset: Offset(4, 0),
                                  blurRadius: 4, // Optional: softens for glow
                                ),
                                BoxShadow(
                                  color: AppColors.grayLightTextColor.withAlpha(
                                    20,
                                  ),
                                  offset: Offset(0, -4),
                                  blurRadius: 4,
                                ),
                                BoxShadow(
                                  color: AppColors.grayLightTextColor.withAlpha(
                                    20,
                                  ),
                                  offset: Offset(0, 4),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(8.0),
                            margin: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width:80,
                                      height: 80,
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.blueColor.withAlpha(
                                          20,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: NetworkImageWidget(
                                        imageUrl:
                                            accountSwitchModel
                                                ?.options[index]
                                                .companyLogo,
                                        firstName:
                                            accountSwitchModel
                                                ?.options[index]
                                                .companyName ??
                                            "",
                                        lastName:
                                            "${accountSwitchModel?.options[index].companyName ?? ""}",
                                        fit: BoxFit.scaleDown,
                                      ),
                                    ),
                                    commonHorizontalSpace(0.02),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,

                                        children: [
                                          accountSwitchModel
                                                      ?.options[index]
                                                      .address !=
                                                  null
                                              ? commonVerticalSpace(0.01)
                                              : SizedBox(),
                                          AppText(
                                            text:
                                                accountSwitchModel!
                                                    .options[index]
                                                    .companyName??"",
                                            lineHeight: 1.5,
                                            textSize: 16.0,
                                            style: AppTextStyle.title,
                                          ),
                                          accountSwitchModel
                                                      ?.options[index]
                                                      .address ==
                                                  null
                                              ? SizedBox()
                                              : AppText(
                                                text:
                                                    accountSwitchModel
                                                        ?.options[index]
                                                        .address ??
                                                    "",
                                                lineHeight: 1.4,
                                                textSize: 12.0,
                                                maxlines: 2,
                                                style: AppTextStyle.regular,
                                              ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                commonVerticalSpace(0.01),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.8,
                                  height: 45,
                                  child: ElevatedButton(
                                    onPressed: () {
                                    controller.setPassword();
                                      showDialog<void>(
                                        context:
                                            navigatorGlobalKey
                                                .currentState!
                                                .context,
                                        barrierDismissible: true,
                                        builder:
                                            (_) => Dialog(
                                              backgroundColor:
                                                  Colors.transparent,
                                              child: VerifyPasswordComponent(
                                                accountSwitchController:
                                                    controller,
                                                options:
                                                    accountSwitchModel
                                                        ?.options ??
                                                    [],
                                                index: index,
                                              ),
                                            ),
                                      );
                                    },
                                    child: Text(
                                      "Launch Workspace",
                                      style: Theme.of(context)
                                          .elevatedButtonTheme
                                          .style
                                          ?.textStyle
                                          ?.resolve({}),
                                    ),
                                  ),
                                ),
                                commonVerticalSpace(0.01),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
