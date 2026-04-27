import '../AppUtils/app_export_file.dart';
import '../Model/account_switch_model_response.dart';
import 'Controller/account_switch_controller.dart';

class VerifyPasswordComponent extends StatelessWidget {
  List<Option> options;
  int index;
  AccountSwitchController accountSwitchController;

  VerifyPasswordComponent({
    required this.options,
    required this.index,
    required this.accountSwitchController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).colorScheme.onPrimaryContainer,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),

      child: StatefulBuilder(
        builder: (dialogContext, setState) {
          return Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: AppText(
                      text: options[index].companyName??"",
                      textSize: 18.0,
                      style: AppTextStyle.title,
                    ),
                  ),
                  commonVerticalSpace(0.02),
                  Center(
                    child: Container(
                      width: 150,
                      height: 150,
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(

                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: NetworkImageWidget(
                        imageUrl: options[index].companyLogo,
                        firstName: options[index].companyName ?? "",
                        lastName: options[index].companyName ?? "",
                        fit: BoxFit.scaleDown,

                      ),
                    ),
                  ),

                  CommonHeadingText(name: 'Password'),
                  CustomTextField(
                    keyboardType: TextInputType.visiblePassword, // ✅ Better for
                    obsecureText: accountSwitchController.visibilityPassword,
                    textInputAction: TextInputAction.done,
                    controller: accountSwitchController.passwordController,
                    cPadding: EdgeInsets.only(left: 10, top: 10),


                    numberOfLines: 1,
                    isValidation:
                        accountSwitchController.isPasswordFocused == false &&
                                accountSwitchController
                                        .validationMap["password"] !=
                                    ""
                            ? true
                            : false,
                    error: accountSwitchController.validationMap["password"],
                    suffixicon: InkWell(
                      onTap: () {
                        accountSwitchController.setCheckVisibilityPassword(
                          accountSwitchController.visibilityPassword,
                        );

                        setState(() {  });
                      },
                      child: Icon(
                        !accountSwitchController.visibilityPassword
                            ? Icons.remove_red_eye
                            : Icons.visibility_off,
                      ),
                    ),
                    fillColor: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),

                  commonVerticalSpace(0.01),
                  const Divider(color: Color(0xffD4D4D4)),
                  commonVerticalSpace(0.03),
                ],
              ),
              // Buttons Positioned below
              Positioned(
                left: 0,
                right: 0,
                bottom: -3, // Adjust to match Figma spacing
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20),
                      child: SizedBox(
                        width: 100,
                        child: InkWell(
                          onTap: () {


                            Navigator.pop(
                              navigatorGlobalKey.currentState!.context,
                            );
                          },
                          child: AppText(
                            text: "Cancel",
                            textSize: 14.0,
                            color: Color(0xFF555555),
                            lineHeight: 1.5,
                            style: AppTextStyle.medium,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 36,
                      child: VerticalDivider(
                        color: Color(0xffD4D4D4),
                        thickness: 1,
                        width: 1,
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(left: 40, right: 0),
                      child: SizedBox(
                        width: 100,
                        child: InkWell(
                          onTap: () async {
                            if (accountSwitchController.isFormValid) {
                              PrefUtils().clear();
                              PrefUtils().saveCompanyId(options[index].companyId.toString());
                              PrefUtils().saveAgentId(options[index].agentId.toString());
                              await accountSwitchController.login();// Show validation errors
                              setState(() {});  // Show validation errors
                            } else {
                              setState(() {});  // Show validation errors
                            }


                          },
                          child: AppText(
                            text: "Save",
                            textSize: 14.0,
                            lineHeight: 1.5,
                            style: AppTextStyle.title,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
