// import 'package:flutter/cupertino.dart';
// import '../../ReminderScreen/Controller/set_reminder_controller.dart';
// import '../../helper/date_helper.dart';
//
// import '../AppUtils/app_export_file.dart';
// import 'Controller/set_reminder_controller.dart';
//
// class SetReminderPage extends StatelessWidget {
//   const SetReminderPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       bottomNavigationBar: _buildActionButtons(context),
//       appBar: PreferredSize(
//         preferredSize: Size.fromHeight(kToolbarHeight),
//         child: Consumer<SetReminderController>(
//           builder:
//               (context, controller, child) => customAppBar(
//                 title: controller.edit ? "Edit Reminder" : "Set Reminder",
//               ),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Consumer<SetReminderController>(
//           builder:
//               (context, controller, child) => IgnorePointer(
//                 ignoring: controller.editButton,
//                 child: Column(
//                   children: [
//                     commonVerticalSpace(0.05),
//
//                     CustomTextField(
//                       controller: controller.titleController,
//                       numberOfLines: 1,
//                       autofocus:  controller.editButton ?true:false,
//                       textInputAction: TextInputAction.next,
//                       hintText: "Title",
//                       cPadding: EdgeInsets.only(left: 10, top: 10),
//                       keyboardType: TextInputType.text,
//                         isValidation:
//                         controller.isNoteFocused == false &&
//                             controller.validationMap["title"] != ""
//                             ? true
//                             : false,
//                         error: controller.validationMap["title"]
//                     ),
//                     commonVerticalSpace(0.03),
//                     TextField(
//                       controller: controller.noteController,
//                       keyboardType: TextInputType.multiline,
//                       textCapitalization: TextCapitalization.sentences,
//                       minLines: 6,
//                       maxLines: 10,
//                       decoration: InputDecoration(
//                         suffixIconColor: AppColors.grayLightTextColor,
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(5),
//                           borderSide: BorderSide(
//                             color: AppColors.outLineGrayColor400,
//                             //AppColors.outLineGrayColor400,
//                             width: 2.0,
//                           ),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(5),
//                           borderSide: BorderSide(
//                             color: AppColors.outLineGrayColor400,
//                             width: 1.0,
//                           ),
//                         ),
//                         hintStyle: TextStyle(
//                           color: Color(0xffAFAFAF),
//                           fontSize: 15.0,
//                           fontFamily: fontfamily,
//                           height: 1.4,
//                         ),
//                         // disabledBorder: InputBorder.none,
//                         hintText: "Note",
//
//                         // hintStyle: TextStyle(
//                         //   fontWeight: hintFontWeight,
//                         //   fontSize: hintTextSize ?? 15.0,
//                         //   fontFamily: fontfamily,
//                         //   color: AppColors.lightGray,
//                         //   // Theme.of(context).inputDecorationTheme.hintStyle!.color!.withAlpha(150),
//                         //   fontStyle: FontStyle.normal,
//                         // ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 10,
//                         ),
//                       ),
//                       onChanged: (value) {},
//                     ),
//
//                     commonVerticalSpace(0.03),
//                     ListView.builder(
//                       itemCount: customReinder.length,
//                       shrinkWrap: true,
//                       physics: NeverScrollableScrollPhysics(),
//                       padding: EdgeInsets.zero,
//                       itemBuilder: (context, i) {
//                         return Padding(
//                           padding: EdgeInsets.all(10),
//                           child: GestureDetector(
//                             onTap: () {
//                               controller.setValueReminder(i);
//                             },
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 AppText(
//                                   text: customReinder[i][0],
//                                   style: AppTextStyle.regular,
//                                   textSize: 16.0,
//                                   lineHeight: 1.5,
//                                 ),
//
//                                 circleCheck(customReinder[i][2]),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//
//                     commonVerticalSpace(0.02),
//                     customReinder[4][2] == true
//                         ? InkWell(
//                           onTap: () {
//                             controller
//                                 .showCommonDatePickerDialog(
//                                   initialDateTime: controller.startDateMonth,
//                                 )
//                                 .then((value) {
//                                   if (value != null) {
//                                     controller.setDateValue(value);
//                                   }
//                                 });
//                           },
//                           child: CommonBoxShadowWidget(
//                             cMargin: EdgeInsets.zero,
//                             cPadding: EdgeInsets.all(12),
//                             BorderRadiusCircle: 10,
//                             color: Theme.of(context).colorScheme.surface,
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 AppText(
//                                   text: "Date",
//                                   textSize: 15.0,
//                                   style: AppTextStyle.medium,
//                                 ),
//                                 AppText(
//                                   text:
//                                       controller.startDateMonth == null
//                                           ? "Month"
//                                           : DateHelper.getDateDDMMYYYY(
//                                             controller.startDateMonth
//                                                 .toString(),
//                                           ),
//                                   textSize: 15.0,
//                                   style: AppTextStyle.medium,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         )
//                         : SizedBox(),
//                     customReinder[4][2] == true
//                         ? commonVerticalSpace(0.015)
//                         : SizedBox.shrink(),
//                     customReinder[4][2] == true
//                         ? InkWell(
//                           onTap: () {
//                             controller
//                                 .showCommonTimePickerDialog(
//                                   initialDateTime: controller.time,
//                                 )
//                                 .then((value) {
//                                   if (value != null) {
//                                     controller.setTimeValue(value);
//                                   }
//                                 });
//                           },
//                           child: CommonBoxShadowWidget(
//                             cMargin: EdgeInsets.zero,
//                             cPadding: EdgeInsets.all(12),
//                             BorderRadiusCircle: 10,
//                             color: Theme.of(context).colorScheme.surface,
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 AppText(
//                                   text: "Time",
//                                   textSize: 15.0,
//                                   style: AppTextStyle.medium,
//                                 ),
//                                 AppText(
//                                   text:
//                                       controller.time == null
//                                           ? "Time"
//                                           : DateHelper.getTimeHHMMA(
//                                             controller.time ?? DateTime.now(),
//                                           ),
//                                   textSize: 15.0,
//                                   style: AppTextStyle.medium,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         )
//                         : SizedBox.shrink(),
//                   ],
//                 ),
//               ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildActionButtons(BuildContext context) {
//     return SizedBox(
//       width: double.maxFinite,
//       child: Consumer<SetReminderController>(
//         builder:
//             (context, controller, child) => Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 SizedBox(
//                   width: MediaQuery.of(context).size.width * 0.5,
//                   height: 54,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       controller.editButton);
//                       if (controller.editButton) {
//                         controller.setEnableEdit();
//                       } else {
//                         if (controller.validationError()) {
//                           controller.setReminderCall();
//                         }
//                       }
//                     },
//                     child: Text(
//                       controller.edit
//                           ? controller.editButton
//                               ? "Edit"
//                               : "Update"
//                           : "Submit",
//                       style: Theme.of(
//                         context,
//                       ).elevatedButtonTheme.style?.textStyle?.resolve({}),
//                     ),
//                   ),
//                 ),
//                 commonVerticalSpace(0.03),
//               ],
//             ),
//       ),
//     );
//   }
// }
import '../../ReminderScreen/Controller/set_reminder_controller.dart';
import '../../helper/date_helper.dart';
import '../AppUtils/app_export_file.dart';

class SetReminderPage extends StatelessWidget {
  const SetReminderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildActionButtons(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: Size.fromHeight(kToolbarHeight),
      child: Consumer<SetReminderController>(
        builder:
            (context, controller, child) => customAppBarBoxDecoration(
              appBarChild: AppBar(
                elevation: 0,
                title: AppText(
                  text: controller.edit ? "Edit Reminder" : "Set Reminder",
                  style: AppTextStyle.medium,

                  textSize: 18.0,
                  color:
                      Theme.of(
                        navigatorGlobalKey.currentState!.context,
                      ).appBarTheme.titleTextStyle!.color,
                ),

                actions: [
                  controller.edit || controller.editButton
                      ? Padding(
                        padding: const EdgeInsets.only(right: 15, bottom: 5),
                        child: TextButton(
                          onPressed: () {
                            controller.completeReminderDetails();
                          },
                          child: AppText(
                            text: "Done",
                            style: AppTextStyle.medium,

                            textSize: 16.0,
                            color:
                                Theme.of(
                                  navigatorGlobalKey.currentState!.context,
                                ).appBarTheme.titleTextStyle!.color,
                          ),
                        ),
                      )
                      : SizedBox(),
                ],
              ),
            ),
      ),
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Consumer<SetReminderController>(
        builder:
            (context, controller, child) => SingleChildScrollView(
              child: IgnorePointer(
                ignoring: controller.editButton, // Fixed: use private field
                child: ListView(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.02),

                    _buildTitleField(controller),
                    controller.titleError == null
                        ? SizedBox(height: 15)
                        : SizedBox(height: 12),
                    _buildNoteField(controller),
                    SizedBox(height: 16),

                    _buildPresetSelector(controller),
                    SizedBox(height: 10),

                    if (controller.isCustomSelected) ...[
                      _buildDatePicker(controller),
                      SizedBox(height: 8),
                      _buildTimePicker(controller),
                    ],
                    controller.validationErrors["datetime"] == null
                        ? SizedBox()
                        : Padding(
                          padding: const EdgeInsets.only(left: 5, top: 10),
                          child: AppText(
                            text:
                                controller.validationErrors["datetime"]
                                    .toString(),
                            color: AppColors.redColor,
                            textSize: 15.0,
                          ),
                        ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildTitleField(SetReminderController controller) {
    return CustomTextField(
      controller: controller.titleController,
      numberOfLines: 1,
      autofocus: controller.editButton == true ? true : null,
      textInputAction: TextInputAction.next,
      hintText: "Title",
      inputFormatters: [LengthLimitingTextInputFormatter(60)],
      cPadding: const EdgeInsets.only(left: 10, top: 10),
      keyboardType: TextInputType.text,
      isValidation: controller.titleError != null,
      fillColor:
          Theme.of(
            navigatorGlobalKey.currentState!.context,
          ).colorScheme.onSurfaceVariant,
      onChanged: (_) => controller.validateTitle(),
      error: controller.titleError,
    );
  }

  Widget _buildNoteField(SetReminderController controller) {
    return TextField(
      controller: controller.noteController,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      minLines: 6,
      inputFormatters: [LengthLimitingTextInputFormatter(2500)],
      maxLines: 10,
      style: TextStyle(
        letterSpacing: 1,

        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).textTheme.titleMedium!.color,
        // color: AppColors.pureBlackColor,
      ),
      // onChanged: (_) => controller.validateNote(),

      // Real-time validation
      decoration: InputDecoration(
        suffixIconColor: AppColors.grayLightTextColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(
            color:
                controller.noteController.text.isNotEmpty
                    ? AppColors.darkGreen
                    : AppColors.transparentColor,
            width: 2.0,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: AppColors.transparentColor, width: 1.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(
            color:
                // controller.noteError != ""
                //     ? Colors.red
                //     :
                AppColors.transparentColor,
            width: 2.0,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(
            color:
                // controller.noteError != ""
                //     ? Colors.red
                //     :
                AppColors.transparentColor,
            width: 2.0,
          ),
        ),
        fillColor:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).colorScheme.onSurfaceVariant,
        filled: true,
        hintText: "Note",
        hintStyle: const TextStyle(
          color: Color(0xffAFAFAF),
          fontSize: 15.0,
          height: 1.4,
        ),
        errorStyle: TextStyle(
          fontFamily: fontfamily,
          fontStyle: FontStyle.normal,

          fontSize: 14.0,
          color: AppColors.redColor,
          height: 1.4,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),

        // errorText: controller.noteError,
      ),
      onTapOutside: (PointerDownEvent event) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
  }

  Widget _buildPresetSelector(SetReminderController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: "Reminder Type",
          textSize: 16.0,
          style: AppTextStyle.medium,
        ),
        commonVerticalSpace(0.01),
        ListView.separated(
          itemCount: customReinder.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) => _buildPresetItem(controller, i),
        ),
      ],
    );
  }

  Widget _buildPresetItem(SetReminderController controller, int index) {
    final isSelected = controller.selectedPresetIndex == index;
    return GestureDetector(
      onTap: () => controller.selectPreset(index),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(text: customReinder[index][0], lineHeight: 1.5),
            circleCheck(isSelected),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker(SetReminderController controller) {
    return InkWell(
      onTap:
          () => controller
              .showCommonDatePickerDialog(initialDateTime: controller.startDate)
              .then((value) {
                if (value != null) {
                  controller.setDateValue(value);
                }
              }),
      // Use optimized picker
      borderRadius: BorderRadius.circular(10),
      child: CommonBoxShadowWidget(
        cMargin: EdgeInsets.zero,
        cPadding: const EdgeInsets.all(12),
        BorderRadiusCircle: 10,
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).colorScheme.surface,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const AppText(
              text: "Date",
              textSize: 15.0,
              style: AppTextStyle.medium,
            ),
            AppText(
              text:
                  controller.startDate == null
                      ? "Select Date"
                      : DateHelper.getDateDDMMYYYY(
                        controller.startDate!.toString(),
                      ),
              textSize: 15.0,
              style: AppTextStyle.medium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker(SetReminderController controller) {
    return InkWell(
      onTap:
          () => controller
              .showCommonTimePickerDialog(
                initialDateTime: controller.selectedTime,
              )
              .then((value) {
                if (value != null) {
                  controller.setTimeValue(value);
                }
              }),
      borderRadius: BorderRadius.circular(10),
      child: CommonBoxShadowWidget(
        cMargin: EdgeInsets.zero,
        cPadding: const EdgeInsets.all(12),
        BorderRadiusCircle: 10,
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).colorScheme.surface,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const AppText(
              text: "Time",
              textSize: 15.0,
              style: AppTextStyle.medium,
            ),
            AppText(
              text:
                  controller.selectedTime == null
                      ? "Select Time"
                      : DateHelper.getTimeHHMMA(controller.selectedTime!),
              textSize: 15.0,
              style: AppTextStyle.medium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Consumer<SetReminderController>(
      builder: (context, controller, _) {
        VoidCallback onPressed;
        if (controller.isFormValid && !controller.editButton) {
          onPressed = () {
            controller.submitReminder();
          };
        } else if (controller.editButton) {
          onPressed = () {
            controller.toggleEditMode();
          };
        } else {
          onPressed = () {
            controller.validateForm();
          };
        }

        Widget buildButton() {
          return SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                controller.edit
                    ? (controller.editButton ? 'Edit' : 'Update')
                    : 'Submit',
                style: Theme.of(
                  context,
                ).elevatedButtonTheme.style?.textStyle?.resolve({}),
              ),
            ),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildButton(),

                controller.edit || controller.editButton
                    ? TextButton(
                      onPressed: () {
                        DialogUtils.showMyDialog(
                          onCancelTap: () {
                            Navigator.pop(
                              navigatorGlobalKey.currentState!.context,
                            );
                          },
                          onDoneTap: () {
                            controller.deleteReminderDetails();
                          },
                          title: "Are you sure you want to Delete Reminder ?",
                          subTitle:
                              "Once you Delete the reminder you won’t be able to access that.",
                          submitButtonName: "Allow",
                          cancelButtonName: "Don’t Allow",
                        );
                      },
                      child: AppText(
                        text: "Delete",
                        color: AppColors.redColor,
                        style: AppTextStyle.medium,
                      ),
                    )
                    : SizedBox(),
              ],
            ),
          ),
        );
      },
    );
  }
}
