import '../helper/date_helper.dart';

import '../AppUtils/app_export_file.dart';
import 'Controller/craete_apointment_controller.dart';

class CreateAppointmentPage extends StatelessWidget {
  const CreateAppointmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Schedule"),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(left: 20, right: 20),
          child: Consumer<CreateAppointmentController>(
            builder:
                (context, controller, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    commonVerticalSpace(0.04),
                    AppText(
                      text: "Topic",
                      textSize: 14.0,
                      style: AppTextStyle.regular,
                    ),
                    commonVerticalSpace(0.015),

                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: CommonBoxShadowWidget(
                        cMargin: EdgeInsets.zero,
                        cPadding: EdgeInsets.zero,
                        BorderRadiusCircle: 0,
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: ListView.builder(
                          itemCount: createAppointmentTopicHeading.length,
                          padding: EdgeInsets.zero,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (BuildContext context, int index) {
                            return Container(
                              margin: EdgeInsets.only(top: 7, bottom: 7),
                              padding: EdgeInsets.only(
                                left: 12,
                                right: 12,
                                top: 8,
                                bottom: 8,
                              ),

                              alignment: Alignment.center,
                              decoration:
                                  controller.selectTopic == index
                                      ? BoxDecoration(
                                        border: Border.all(
                                          color: Color(0xffC3C3C3),
                                        ),
                                        color: AppColors.charcoalGrayColor
                                            .withAlpha(20),
                                        borderRadius: BorderRadius.circular(25),
                                      )
                                      : BoxDecoration(),
                              child: GestureDetector(
                                onTap: () {
                                  controller.setTopicValue(index);
                                },
                                child: AppText(
                                  text: createAppointmentTopicHeading[index],
                                  style: AppTextStyle.medium,
                                  textSize: 12.0,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    commonVerticalSpace(0.025),
                    AppText(
                      text: "Attendees",
                      textSize: 14.0,
                      style: AppTextStyle.regular,
                    ),

                    commonVerticalSpace(0.015),
                    GestureDetector(
                      onTap: () {
                        print( controller.attendeeList.length);
                        Navigator.pushNamed(
                          context,
                          viewAttendeeListRoute,
                          arguments: {"attendees": controller.attendeeList},
                        ).then((value) {
                          if (value != null) {
                            controller.setAttendeesValue(value);
                          }
                        });
                      },
                      child: CommonBoxShadowWidget(
                        BorderRadiusCircle: 5.0,
                        cMargin: EdgeInsets.zero,

                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SvgPicture.asset(
                                  AssetsImage.addGroupSvg,
                                  height: 20.0,
                                  width: 20.0,
                                  allowDrawingOutsideViewBox: true,
                                  color: Theme.of(context).iconTheme.color,
                                ),
                                commonHorizontalSpace(0.02),
                                AppText(
                                  text: "The spaces",
                                  textSize: 14.0,
                                  style: AppTextStyle.medium,
                                ),
                              ],
                            ),

                            Icon(Icons.arrow_forward_ios, size: 18),
                          ],
                        ),
                      ),
                    ),


                    controller.attendeeList.isEmpty?SizedBox():       commonVerticalSpace(0.025),
                    controller.attendeeList.isEmpty?SizedBox():   CommonBoxShadowWidget(
                        cPadding: EdgeInsets.only(left: 10,right: 10),
                        cMargin: EdgeInsets.zero ,
                        color: Theme.of(context).colorScheme.secondaryContainer, child: ListView.builder(
                      shrinkWrap: true,

                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller.attendeeList.length,
                      padding: EdgeInsets.zero,

                      itemBuilder: (context, i) {


                        return Padding(
                          padding: const EdgeInsets.all(1.0),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              width: 45,
                              height: 45,
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              decoration: BoxDecoration(shape: BoxShape.circle),
                              child: NetworkImageWidget(
                                lastName: "",
                                imageUrl:
                                "https://pinnacle.works/wp-content/uploads/2022/06/dummy-image.jpg",
                                firstName: "firstName",
                                fit: BoxFit.cover,
                              ),
                            ),

                            title: AppText(
                              text: controller.attendeeList[i].name ?? "N/A",
                              style: AppTextStyle.medium,
                              textSize: 16.0,

                              lineHeight: 1.5,
                            ),
                            trailing: IconButton(
                              onPressed: ()
                              {
                                controller.removeAttendee(i);
                              },
                              icon: Icon(Icons.close),
                            )
                          ),
                        );
                      },
                    )),
                    commonVerticalSpace(0.025),
                    CommonBoxShadowWidget(
                      BorderRadiusCircle: 5.0,
                      cMargin: EdgeInsets.zero,

                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(
                            text: "Date",
                            textSize: 14.0,
                            style: AppTextStyle.medium,
                          ),
                          InkWell(
                            splashColor: Colors.transparent, // You can adjust or remove to change effect
                            highlightColor: Colors.transparent, // removes the highlight color on tap
                            onTap: () {
                              controller.calendarHelper.openDatePick(
                                controller.selectDate,
                              );
                            },
                            child: AppText(
                              text:
                                  controller.selectDate == null
                                      ? "Select Date"
                                      : DateHelper.getDateddMMYYYY(
                                        controller.selectDate.toString(),
                                      ),
                              textSize: 14.0,
                              style: AppTextStyle.medium,
                              color: Color(0xffC3C3C3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    commonVerticalSpace(0.025),
                    CommonBoxShadowWidget(
                      BorderRadiusCircle: 5.0,
                      cMargin: EdgeInsets.zero,

                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(
                            text: "Start",
                            textSize: 14.0,
                            style: AppTextStyle.medium,
                          ),
                          InkWell(
                            onTap: () {
                              controller.setValueTimeOfDay(0);
                            },
                            child: AppText(
                              text:
                                  controller.selectStartTime != null
                                      ? DateHelper.formatTimeOfDay(
                                        controller.selectStartTime ??
                                            TimeOfDay(
                                              hour: DateTime.now().hour,
                                              minute: DateTime.now().minute,
                                            ),
                                      )
                                      : "Month Date At Time",
                              textSize: 14.0,
                              style: AppTextStyle.medium,
                              color: Color(0xffC3C3C3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    commonVerticalSpace(0.025),
                    CommonBoxShadowWidget(
                      BorderRadiusCircle: 5.0,
                      cMargin: EdgeInsets.zero,

                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(
                            text: "End",
                            textSize: 14.0,
                            style: AppTextStyle.medium,
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.setValueTimeOfDay(1);
                            },
                            child: AppText(
                              text:
                                  controller.selectEndTime != null
                                      ? DateHelper.formatTimeOfDay(
                                        controller.selectEndTime ??
                                            TimeOfDay(
                                              hour: DateTime.now().hour,
                                              minute: DateTime.now().minute,
                                            ),
                                      )
                                      : "Month Date At Time",
                              textSize: 14.0,
                              style: AppTextStyle.medium,
                              color: Color(0xffC3C3C3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    commonVerticalSpace(0.03),
                    AppText(
                      text: "Meet Type",
                      textSize: 14.0,
                      style: AppTextStyle.regular,
                    ),
                    commonVerticalSpace(0.015),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: CommonBoxShadowWidget(
                        cMargin: EdgeInsets.zero,
                        cPadding: EdgeInsets.zero,
                        BorderRadiusCircle: 0,
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: ListView.builder(
                          itemCount: meetType.length,

                          scrollDirection: Axis.horizontal,
                          itemBuilder: (BuildContext context, int index) {
                            return Container(
                              margin: EdgeInsets.only(
                                top: 7,
                                bottom: 7,
                                right: 10,
                                left: 10,
                              ),
                              padding: EdgeInsets.only(
                                left: 12,
                                right: 12,
                                top: 8,
                                bottom: 8,
                              ),

                              alignment: Alignment.center,
                              decoration:
                                  controller.selectMeetType == index
                                      ? BoxDecoration(
                                        border: Border.all(
                                          color: Color(0xffC3C3C3),
                                        ),
                                        color: AppColors.charcoalGrayColor
                                            .withAlpha(20),
                                        borderRadius: BorderRadius.circular(25),
                                      )
                                      : BoxDecoration(),
                              child: GestureDetector(
                                onTap: () {
                                  controller.setMeetTypeValue(index);
                                },
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      meetType[index][0],
                                      color: Theme.of(context).iconTheme.color,
                                    ),
                                    commonHorizontalSpace(0.02),
                                    AppText(
                                      text: meetType[index][1],
                                      style: AppTextStyle.medium,
                                      textSize: 12.0,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    commonVerticalSpace(0.03),
                    // AppText(
                    //   text: "Reminder",
                    //   textSize: 14.0,
                    //   style: AppTextStyle.regular,
                    // ),
                    // commonVerticalSpace(0.015),
                    // InkWell(
                    //   onTap: () {
                    //     Navigator.pushNamed(context, setReminderRoute);
                    //   },
                    //   child: CommonBoxShadowWidget(
                    //     BorderRadiusCircle: 5.0,
                    //     cMargin: EdgeInsets.zero,
                    //
                    //     color: Theme.of(context).colorScheme.secondaryContainer,
                    //     child: Row(
                    //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //       children: [
                    //         Row(
                    //           children: [
                    //             Image.asset(
                    //               AssetsImage.reminderIcon,
                    //               color: Theme.of(context).iconTheme.color,
                    //             ),
                    //             commonHorizontalSpace(0.03),
                    //             AppText(
                    //               text: "Set Reminder",
                    //               textSize: 14.0,
                    //               style: AppTextStyle.medium,
                    //             ),
                    //           ],
                    //         ),
                    //         Icon(
                    //           Icons.arrow_forward_ios,
                    //           size: 18,
                    //           color: Theme.of(context).iconTheme.color,
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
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
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            height: 54,
            child: Consumer<CreateAppointmentController>(
              builder:
                  (context, controller, child) =>controller.loading?Center(child: CircularProgressIndicator()): ElevatedButton(
                    onPressed: () {
                      if (controller.createAppointmentValidator() == true) {
                        controller.craeteAppointment();
                      } else {
                        showValidationDialog(controller.error);
                      }
                    },
                    child: Text(
                      "Schedule",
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
