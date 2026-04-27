import '../AppUtils/app_export_file.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context).colorScheme.onSecondaryFixed,
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Change Password"),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Consumer<ChangePasswordController>(
          builder:
              (context, changePasswordController, child) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              changePasswordController.isShowOldPassword==0? SizedBox():   CommonHeadingText(name: 'Old Password'),
                  changePasswordController.isShowOldPassword==0? SizedBox():     CustomTextField(
                    numberOfLines: 1,

                    textInputAction: TextInputAction.next,
                    obsecureText:
                        changePasswordController.visibilityOldPassword,

                    controller: changePasswordController.oldPasswordController,
                    cPadding: EdgeInsets.only(left: 10, top: 10),
                    keyboardType: TextInputType.text,
                    suffixicon: InkWell(
                      onTap: () {
                        changePasswordController.setCheckVisibilityPassword(
                          2,
                          changePasswordController.visibilityOldPassword,
                        );
                      },
                      child: Icon(
                        !changePasswordController.visibilityOldPassword
                            ? Icons.remove_red_eye
                            : Icons.visibility_off,
                      ),
                    ),
                    error:
                        changePasswordController.validationMap["oldPassword"],
                    isValidation:

                                changePasswordController
                                        .validationMap["oldPassword"] !=
                                    ""
                            ? true
                            : false,
                  ),
                  CommonHeadingText(name: 'New Password'),
                  CustomTextField(
                    numberOfLines: 1,
                    textInputAction: TextInputAction.next,
                    obsecureText:
                        changePasswordController.visibilityNewPassword,

                    controller: changePasswordController.newPasswordController,
                    cPadding: EdgeInsets.only(left: 10, top: 10),
                    keyboardType: TextInputType.text,
                    suffixicon: InkWell(
                      onTap: () {
                        changePasswordController.setCheckVisibilityPassword(
                          1,
                          changePasswordController.visibilityNewPassword,
                        );
                      },
                      child: Icon(
                        !changePasswordController.visibilityNewPassword
                            ? Icons.remove_red_eye
                            : Icons.visibility_off,
                      ),
                    ),
                    error:
                        changePasswordController.validationMap["newPassword"],
                    isValidation:

                                changePasswordController
                                        .validationMap["newPassword"] !=
                                    ""
                            ? true
                            : false,
                  ),
                  changePasswordController.newPasswordController.text.isEmpty
                      ? SizedBox()
                      : CommonStrongPasswordValidation(
                        text: checkPasswordStrength(
                          changePasswordController.newPasswordController.text,
                        ),
                      ),
                  CommonHeadingText(name: 'Confirm Password'),
                  CustomTextField(
                    numberOfLines: 1,
                    textInputAction: TextInputAction.done,
                    obsecureText:
                        changePasswordController.visibilityReNewPassword,

                    controller:
                        changePasswordController.confirmPasswordController,
                    cPadding: EdgeInsets.only(left: 10, top: 10),
                    keyboardType: TextInputType.text,
                    suffixicon: InkWell(
                      onTap: () {
                        changePasswordController.setCheckVisibilityPassword(
                          3,
                          changePasswordController.visibilityReNewPassword,
                        );
                      },
                      child: Icon(
                        !changePasswordController.visibilityReNewPassword
                            ? Icons.remove_red_eye
                            : Icons.visibility_off,
                      ),
                    ),
                    error:
                        changePasswordController.validationMap["confirmPassword"],
                    isValidation:

                                changePasswordController
                                        .validationMap["confirmPassword"] !=
                                    ""
                            ? true
                            : false,
                  ),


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
            child: Consumer<ChangePasswordController>(
              builder:
                  (context, changePasswordController, child) => ElevatedButton(
                    onPressed: () {
                      if (changePasswordController.isFormValid) {
                        changePasswordController.changePassword();
                      } else {}
                    },
                    child: Text(
                      "Change",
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
