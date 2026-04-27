import 'package:idx_client_app/AppUtils/app_style.dart';

import '../AppUtils/app_export_file.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),

      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonHeaderPart(backButton: true),
              commonVerticalSpace(0.03),
              Padding(
                padding: EdgeInsets.only(left: 5, right: 5),
                child: Consumer<ResetPasswordController>(
                  builder:
                      (context, resetPasswordController, child) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CommonHeadingText(name: "New Password"),
                          CustomTextField(
                            textInputAction: TextInputAction.next,
                            obsecureText:
                                resetPasswordController.visibilityNewPassword,
                            focusNode:
                                resetPasswordController.newPasswordFocusNode,
                            controller:
                                resetPasswordController.newPasswordController,
                            cPadding: EdgeInsets.only(left: 10, top: 10),
                            keyboardType: TextInputType.text,
                            suffixicon: InkWell(
                              onTap: () {
                                resetPasswordController
                                    .setCheckVisibilityPassword(
                                      1,
                                      resetPasswordController
                                          .visibilityNewPassword,
                                    );
                              },
                              child: Icon(
                                !resetPasswordController.visibilityNewPassword
                                    ? Icons.remove_red_eye
                                    : Icons.visibility_off,
                              ),
                            ),
                            fillColor: Theme.of(context).colorScheme.onSurfaceVariant,
                            numberOfLines: 1,
                            error:
                                resetPasswordController
                                    .validationMap["newPassword"],
                            isValidation:
                                        resetPasswordController
                                                .validationMap["newPassword"] !=
                                            ""
                                    ? true
                                    : false,
                          ),

                          resetPasswordController
                                  .newPasswordController
                                  .text
                                  .isEmpty
                              ? SizedBox()
                              : CommonStrongPasswordValidation(
                                text: checkPasswordStrength(
                                  resetPasswordController
                                      .newPasswordController
                                      .text,
                                ),
                              ),

                          commonVerticalSpace(0.01),
                          CommonHeadingText(name: "Confirm New Password"),
                          CustomTextField(
                            fillColor: Theme.of(context).colorScheme.onSurfaceVariant,
                            focusNode:
                                resetPasswordController.confirmPasswordFocusNode,
                            cPadding: EdgeInsets.only(left: 10, top: 10),
                            textInputAction: TextInputAction.done,
                            obsecureText:
                                resetPasswordController.visibilityReNewPassword,
                            keyboardType: TextInputType.text,
                            suffixicon: InkWell(
                              onTap: () {
                                resetPasswordController
                                    .setCheckVisibilityPassword(
                                      2,
                                      resetPasswordController
                                          .visibilityReNewPassword,
                                    );
                              },
                              child: Icon(
                                !resetPasswordController.visibilityReNewPassword
                                    ? Icons.remove_red_eye
                                    : Icons.visibility_off,
                              ),
                            ),
                            controller:
                                resetPasswordController.confirmPasswordController,
                            numberOfLines: 1,
                            error:
                                resetPasswordController
                                    .validationMap["confirmPassword"],
                            isValidation:

                                        resetPasswordController
                                                .validationMap["confirmPassword"] !=
                                            ""
                                    ? true
                                    : false,
                          ),
                        ],
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildActionButtons(BuildContext context) {
  return SizedBox(
    width: double.maxFinite,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.5,
          height: AppStyle.heightButton,
          child: Consumer<ResetPasswordController>(
            builder:
                (context, resetPasswordController, child) =>ElevatedButton(
            onPressed: () {
              if (resetPasswordController.isFormValid) {
               resetPasswordController.resetPassword();
              } else {

              }

            },
            child: Text("Save", style: Theme.of(context).elevatedButtonTheme.style?.textStyle?.resolve({}),),
          )),
        ),
        commonVerticalSpace(0.03),
      ],
    ),
  );
}
//
// class OTPDigitTextFieldBox extends StatefulWidget {
//   final bool? first;
//   final bool? last;
//   final Function code;
//   final TextEditingController? fieldcontroller;
//
//   const OTPDigitTextFieldBox({
//     super.key,
//     required this.first,
//     required this.last,
//     required this.code,
//     required this.fieldcontroller,
//   });
//
//   @override
//   State<OTPDigitTextFieldBox> createState() => _OTPDigitTextFieldBoxState();
// }
//
// class _OTPDigitTextFieldBoxState extends State<OTPDigitTextFieldBox> {
//   late FocusNode _focusNode;
//   bool _isFocused = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _focusNode = FocusNode();
//
//     _focusNode.addListener(() {
//       setState(() {
//         _isFocused = _focusNode.hasFocus;
//       });
//     });
//   }
//
//   @override
//   void dispose() {
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedContainer(
//       clipBehavior: Clip.antiAliasWithSaveLayer,
//       duration: Duration(milliseconds: 200),
//       width: 48,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(7),
//         color: Color(0xffBCBCBC),
//         // color: Theme.of(context).colorScheme.primaryContainer,
//         boxShadow:
//             _isFocused
//                 ? [
//                   BoxShadow(
//                     color: Color(0xff000000).withAlpha(80),
//                     blurRadius: 4,
//                     offset: const Offset(0, 4),
//                   ),
//                 ]
//                 : [],
//       ),
//       child: TextFormField(
//         obscureText: true,
//         decoration: InputDecoration(
//           filled: true,
//           //
//
//           ///Theme.of(context).colorScheme.primaryContainer,
//           border: InputBorder.none,
//           disabledBorder: InputBorder.none,
//           enabledBorder: InputBorder.none,
//           focusedBorder: InputBorder.none,
//         ),
//         controller: widget.fieldcontroller,
//         focusNode: _focusNode,
//         textAlign: TextAlign.center,
//
//         keyboardType: TextInputType.number,
//         textInputAction: TextInputAction.done,
//
//         inputFormatters: <TextInputFormatter>[
//           FilteringTextInputFormatter.digitsOnly,
//           LengthLimitingTextInputFormatter(1),
//           FilteringTextInputFormatter.deny(' '),
//         ],
//         onChanged: (value) {
//           if (value.length == 1 && widget.last == false) {
//             widget.code(value);
//             FocusScope.of(context).nextFocus();
//           } else if (value.isEmpty && widget.first == false) {
//             FocusScope.of(context).previousFocus();
//           } else if (value.length == 1 && widget.last == true) {
//             widget.code(value);
//           }
//         },
//       ),
//     );
//   }
// }
