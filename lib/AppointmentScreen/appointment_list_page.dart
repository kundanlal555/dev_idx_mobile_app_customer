import '../../helper/date_helper.dart';

import '../AppUtils/app_export_file.dart';
import 'Controller/appointment_List_controller.dart';

class AppointmentListPage extends StatelessWidget {
  const AppointmentListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppointmentListController>(
      builder: (context, controller, child)=>


      ListView.builder(
      itemCount: controller.callRequestList.length,

      itemBuilder: (context, i) {
        return Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(10),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow:Theme.of(context).scaffoldBackgroundColor==AppColors.blackColor?[]:
                  [
                    BoxShadow(
                      blurRadius: 5,
                      offset: Offset(0, 4),
                      color: AppColors.backgroundColor,
                    ),
                    BoxShadow(
                      blurRadius: 5,
                      offset: Offset(0, -4),
                      color: AppColors.backgroundColor.withAlpha(100),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 8,
                          bottom: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppText(
                                  text: "${controller.callRequestList[i].agent.firstName} ${controller.callRequestList[i].agent.lastName}",
                                  textSize: 16.0,
                                  style: AppTextStyle.medium,
                                  lineHeight: 1.8,
                                  color: Theme.of(context).textTheme.titleLarge!.color,
                                ),
                                Container(
                                  padding: EdgeInsets.only(left: 10, right: 10,
                                  bottom: 5,top: 5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: Theme.of(context).colorScheme.secondaryContainer,
                                  ),
                                  child: AppText(
                                    text: controller.callRequestList[i].startTime==null?"N/A":

                                    getTimeLeftDisplay(controller.callRequestList[i].startTime!.toLocal()),
                                    textSize: 11.0,
                                    style: AppTextStyle.regular,
                                    lineHeight: 1.8,

                                  ),
                                ),
                              ],
                            ),

                            AppText(
                              text:controller.callRequestList[i].appointmentAt==null?"N/A":

                              DateHelper.getDateEEEMMD(controller.callRequestList[i].appointmentAt!.toLocal().toString()),
                              textSize: 12.0,
                              style: AppTextStyle.regular,
                              color: Theme.of(context).textTheme.titleLarge!.color,
                              lineHeight: 1.5,
                            ),
                            commonVerticalSpace(0.002),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    text:  getMeetType(controller.callRequestList[i].contactMethod) ,
                                    style: TextStyle(
                                      color:Theme.of(context).textTheme.bodyMedium!.color,
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.w400,
                                      fontFamily: fontfamily,

                                    ),
                                    children: <TextSpan>[
                                      TextSpan(
                                        text: ' | ',

                                        style: TextStyle(
                                          color:Theme.of(context).textTheme.bodyMedium!.color,
                                          fontSize: 14.0,
                                          fontWeight: FontWeight.w400,
                                          fontFamily: fontfamily,
                                        ),
                                      ),
                                      TextSpan(
                                        text: controller.callRequestList[i].intent,

                                        style: TextStyle(
                                          color:Theme.of(context).textTheme.bodyMedium!.color,
                                          fontSize: 14.0,
                                          fontWeight: FontWeight.w400,
                                          fontFamily: fontfamily,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                AppText(
                                  text: controller.callRequestList[i].displayTime==null?"N/A":

                                  "${controller.callRequestList[i].displayTime}",
                                  textSize: 12.0,
                                  style: AppTextStyle.regular,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 10,
              top: 8,
              child: Container(
                width: 10,
                height: 86,

                decoration: BoxDecoration(
                  color: AppColors.redColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    bottomLeft: Radius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ));
  }
}

/// Apointment
///
/// message
/// ListView.separated(
//       itemCount: chatSettingIcon.length,
//
//       itemBuilder: (context, index) {
//         return ListTile(
//           minVerticalPadding: 0,
//           leading: Container(
//             width: 45,
//             height: 45,
//             clipBehavior: Clip.antiAliasWithSaveLayer,
//             child: NetworkImageWidget(
//               imageUrl:
//                   "https://pinnacle.works/wp-content/uploads/2022/06/dummy-image.jpg",
//               firstName: "firstName",
//               fit: BoxFit.cover,
//             ),
//             decoration: BoxDecoration(shape: BoxShape.circle),
//           ),
//
//           title: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   AppText(
//                     text: "Subah Kapoor",
//                     style: AppTextStyle.medium,
//                     textSize: 16.0,
//
//                     lineHeight: 1.5,
//                   ),
//                   AppText(
//                     text: "10:12 am",
//                     style: AppTextStyle.regular,
//                     textSize: 12.0,
//                   ),
//                 ],
//               ),
//               commonVerticalSpace(0.004),
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//
//                 children: [
//                   AppText(
//                     text: "We are searching a home",
//                     style: AppTextStyle.regular,
//                     textSize: 12.0,
//                     color: AppColors.charcoalGrayColor,
//                   ),
//                   Padding(
//                     padding: EdgeInsets.only(right: 10),
//                     child: CircleAvatar(
//                       radius: 10,
//                       child: AppText(
//                         text: "2",
//                         style: AppTextStyle.regular,
//                         textSize: 12.0,
//                         color: AppColors.charcoalGrayColor,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         );
//       },
//       separatorBuilder: (context, index) {
//         return Padding(
//           padding: EdgeInsets.only(left: 15, right: 15),
//           child: Divider(color: Color(0xffE0E0E0)),
//         );
//       },
//     );
