// import '../AppUtils/app_export_file.dart';
//
// import 'package:bottom_sheet/bottom_sheet.dart';
//
// class ViewAttendeeListPage extends StatefulWidget {
//   const ViewAttendeeListPage({super.key});
//
//   @override
//   State<ViewAttendeeListPage> createState() => _ViewAttendeeListPageState();
// }
//
// class _ViewAttendeeListPageState extends State<ViewAttendeeListPage> {
//   @override
//   void initState() {
//     super.initState();
//     // Automatically show the bottom sheet when the page is loaded
//     Future.delayed(Duration.zero, () {
//       _showExpandableBottomSheet();
//     });
//   }
//
//   void _showExpandableBottomSheet() {
//     showCustomFlexibleBottomSheet(
//       title: "Login",
//       context: navigatorGlobalKey.currentState!.context,
//       widget: ViewAttendeePage(),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(body: Column(children: []));
//   }
// }
//
// // Function to show flexible bottom sheet
// void showCustomFlexibleBottomSheet({
//   double minHeight = 0.9,
//   double initHeight = 0.9,
//   double maxHeight = 0.94,
//   required BuildContext context,
//   required String title,
//   required Widget widget,
//   BorderRadius bottomSheetBorderRadius = const BorderRadius.only(
//     topLeft: Radius.circular(10),
//     topRight: Radius.circular(10),
//   ),
//   bool isCollapsible = false,
// }) {
//   showFlexibleBottomSheet(
//     isCollapsible: isCollapsible,
//     minHeight: minHeight,
//     isDismissible: false,
//     initHeight: initHeight,
//     maxHeight: maxHeight,
//     context: context,
//     bottomSheetBorderRadius: bottomSheetBorderRadius,
//     builder: (context, controller, offset) {
//       return Padding(
//         padding: EdgeInsets.only(left: 15, right: 15),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             commonVerticalSpace(0.04),
//             Center(
//               child: AppText(
//                 text: "Search",
//                 textSize: 18.0,
//                 style: AppTextStyle.medium,
//               ),
//             ),
//             commonVerticalSpace(0.02),
//
//             Container(
//               clipBehavior: Clip.antiAliasWithSaveLayer,
//               child: CustomTextField(
//                 decorationBox: InputDecoration(
//                   focusedBorder: InputBorder.none,
//                   prefixIcon: Image.asset(AssetsImage.searchIcon),
//                   border: InputBorder.none,
//                   enabledBorder: InputBorder.none,
//                   hintText: "Search",
//                   fillColor: AppColors.backgroundColor,
//                   filled: true,
//                 ),
//                 preffixicon: Image.asset(AssetsImage.searchIcon),
//               ),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(20),
//               ),
//             ),
//             commonVerticalSpace(0.04),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: 10,
//                 padding: EdgeInsets.zero,
//
//                 itemBuilder: (context, i) {
//                   return Padding(
//                     padding: EdgeInsets.all(8),
//                     child: ListTile(
//                       contentPadding: EdgeInsets.zero,
//                       leading: Container(
//                         width: 45,
//                         height: 45,
//                         clipBehavior: Clip.antiAliasWithSaveLayer,
//                         child: NetworkImageWidget(
//                           imageUrl:
//                               "https://pinnacle.works/wp-content/uploads/2022/06/dummy-image.jpg",
//                           firstName: "firstName",
//                           fit: BoxFit.cover,
//                         ),
//                         decoration: BoxDecoration(shape: BoxShape.circle),
//                       ),
//
//                       title: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           AppText(
//                             text: "Subah Kapoor",
//                             style: AppTextStyle.medium,
//                             textSize: 16.0,
//
//                             lineHeight: 1.5,
//                           ),
//                           commonVerticalSpace(0.004),
//                           AppText(
//                             text: "Sent a message",
//                             style: AppTextStyle.regular,
//                             textSize: 12.0,
//                             color: AppColors.charcoalGrayColor,
//                           ),
//                         ],
//                       ),
//                       trailing: Container(
//                         width: 25,
//                         height: 25,
//                         decoration:
//                             i % 2 == 0
//                                 ? BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: Color(0xff414141),
//                                 )
//                                 : BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   border: Border.all(
//                                     color: Color(0xff414141),
//                                     width: 2.5,
//                                   ),
//                                 ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(2.0),
//                           child:
//                               i % 2 == 0
//                                   ? Icon(
//                                     Icons.check,
//                                     size: 18.0,
//                                     color: Colors.white,
//                                   )
//                                   : SizedBox(),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       );
//     },
//   );
// }
//
// class ViewAttendeePage extends StatelessWidget {
//   const ViewAttendeePage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const Placeholder();
//   }
// }

import '../AppUtils/app_export_file.dart';
import 'Controller/view_attendees_controller.dart';

class ViewAttendeeListPage extends StatelessWidget {
  const ViewAttendeeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(title: "View Attendees"),
      bottomNavigationBar: _buildActionButtons(context),
      body: Consumer<ViewAttendeesController>(
        builder: (context, controller, child) {
          if (controller.loading) {
            return Center(child: CircularProgressIndicator());
          } else {
            return   Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.builder(
                itemCount: controller.attendeeList.length,
                padding: EdgeInsets.zero,

                itemBuilder: (context, i) {
                  final attendee = controller.attendeeList[i];

                  return Padding(
                    padding: EdgeInsets.all(8),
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
                      trailing: GestureDetector(
                        onTap: () {
                          controller.selectAttendee(i);
                        },
                        child: Container(
                          width: 25,
                          height: 25,
                          decoration:
                              controller.attendeesId.contains(
                                  attendee.id
                                  )
                                  ? BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xff414141),
                                  )
                                  : BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Color(0xff414141),
                                      width: 2.5,
                                    ),
                                  ),
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child:
                            controller.attendeesId.contains(
                                attendee.id
                            )
                                    ? Icon(
                                      Icons.check,
                                      size: 18.0,
                                      color: Colors.white,
                                    )
                                    : SizedBox(),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          commonVerticalSpace(0.01),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            height: 45,
            child: Consumer<ViewAttendeesController>(
              builder:
                  (context, controller, child) =>controller.loading?SizedBox(): ElevatedButton(
                    onPressed: () {
                      print(controller.selectAttendeeList[0].id);
                      if (controller.selectAttendeeList.isNotEmpty) {
                        Navigator.pop(context, controller.selectAttendeeList);
                      } else {
                        showValidationDialog("Please select Attendees");
                      }
                    },
                    child: Text(
                      "Submit",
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
