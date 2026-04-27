import '../../ShinnerLoader/notification_loading_item.dart';

import '../AppUtils/app_export_file.dart';
import '../ShinnerLoader/shimmer_widget.dart';
import 'Controller/notification_controller.dart';

class NotificationListPage extends StatelessWidget {
  const NotificationListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // Call your refresh method here, for example:
        await context.read<NotificationListController>().getNotificationList(
          refresh: true,
        );
      },

      child: Consumer<NotificationListController>(
        builder: (context, controller, child) {
          if (controller.loading) {
            return NotificationLoadingItem();
          } else if (controller.notificationList.isEmpty) {
            return Center(
              child: AppText(
                text: "No Record Found",
                style: AppTextStyle.medium,
                textSize: 20.0,
              ),
            );
          } else {
            return Column(
              children: [
                GestureDetector(
                  onTap: () {
                    controller.notificationRead();
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(
                      right: 25,
                      top: 5,
                      bottom: 5,
                    ),
                    child: Align(
                      alignment: Alignment.topRight,
                      child: AppText(text: "Mark read", textSize: 18.0),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount:
                        controller.notificationList.length +
                        (controller.hasMore ? 1 : 0),

                    // +1 for loader
                    controller: controller.scrollController,
                    itemBuilder: (context, i) {
                      final totalCount =
                          controller.notificationList.length +
                          (controller.hasMore ? 1 : 0);
                      if (i >= totalCount) {
                        return const SizedBox.shrink();
                      }
                      if (i == controller.notificationList.length &&
                          controller.hasMore) {
                        return ListTile(
                          horizontalTitleGap: 0,

                          contentPadding: EdgeInsets.zero,

                          leading: CircleAvatar(
                            radius: 50,
                            child: ShimmerWidget.circular(
                              height: 120,
                              width: 120,
                            ),
                          ),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,

                            children: [
                              ShimmerWidget.rectangular(
                                height: 20,
                                width: MediaQuery.of(context).size.width / 1.6,
                              ),
                              commonVerticalSpace(0.007),
                              ShimmerWidget.rectangular(
                                height: 20,
                                width: MediaQuery.of(context).size.width / 1.6,
                              ),
                            ],
                          ),
                        );
                      }
                      return Stack(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(10),
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                    Theme.of(
                                      context,
                                    ).colorScheme.onPrimaryContainer,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow:
                                    Theme.of(context).scaffoldBackgroundColor ==
                                            AppColors.blackColor
                                        ? []
                                        : [
                                          BoxShadow(
                                            blurRadius: 5,
                                            offset: Offset(0, 4),
                                            color: AppColors.backgroundColor,
                                          ),
                                          BoxShadow(
                                            blurRadius: 5,
                                            offset: Offset(0, -4),
                                            color: AppColors.backgroundColor
                                                .withAlpha(100),
                                          ),
                                        ],
                              ),
                              child: ListTile(
                                onTap: () {
                                  if (!controller.notificationList[i].isRead) {
                                    controller.notificationIndividualRead(i);
                                  }
                                  controller.openNavigator(
                                    controller.notificationList[i],
                                    controller.notificationList[i].senderId ??
                                        0,
                                  );
                                },
                                horizontalTitleGap: 0,
                                dense: true,
                                visualDensity:
                                    VisualDensity.adaptivePlatformDensity,
                                contentPadding: EdgeInsets.only(
                                  left: 15,
                                  right: 10,
                                  bottom: 10,
                                  top: 10,
                                ),
                                leading: Container(
                                  width: 75,
                                  height: 75,
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.hardEdge,

                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        Theme.of(
                                          navigatorGlobalKey
                                              .currentState!
                                              .context,
                                        ).colorScheme.secondaryContainer,
                                  ),
                                  child: getIcon(
                                    controller.notificationList[i].templateCode,
                                  ),
                                ),

                                title: AppText(
                                  text: controller.notificationList[i].title,
                                  textSize: 15.0,
                                  style: AppTextStyle.medium,
                                  lineHeight: 1.4,
                                  color:
                                      Theme.of(
                                        context,
                                      ).textTheme.titleLarge!.color,
                                ),

                                trailing: Padding(
                                  padding: const EdgeInsets.only(
                                    right: 10,
                                    left: 10,
                                  ),
                                  child: AppText(
                                    text: formatDateSmart(
                                      controller.notificationList[i].createdAt,
                                    ),
                                    style: AppTextStyle.regular,
                                    color:
                                        Theme.of(
                                          context,
                                        ).textTheme.bodySmall!.color,
                                    textSize: 12.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          controller.notificationList[i].isRead == true
                              ? SizedBox()
                              : Positioned(
                                left: 10,
                                top: 8,
                                child: Container(
                                  width: 10,
                                  height: 70,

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
                  ),
                ),
              ],
            );
          }
        },

        //     Column(
        //   children: [
        //     GestureDetector(
        //       onTap: ()
        //       {
        //         controller.notificationRead();
        //       },
        //       child: Padding(
        //         padding: const EdgeInsets.only(right: 25,top: 5,bottom: 5),
        //         child: Align(
        //           alignment: Alignment.topRight,
        //           child: AppText(text: "Mark read",
        //
        //             textSize: 18.0,
        //           ),
        //         ),
        //       ),
        //     ),
        //
        //     controller.isLoadingMore?  Expanded(child: NotificationLoadingItem()):     controller.notificationList.isEmpty?Column(
        //       children: [
        //         commonVerticalSpace(0.3),
        //         AppText(text: "No Record Found",
        //           style: AppTextStyle.medium,
        //           textSize: 20.0,),
        //       ],
        //     ):
        //     Expanded(
        //       child:
        //
        //       ListView.builder(
        //         controller: controller.scrollController,
        //         padding: EdgeInsets.zero,
        //         itemCount:
        //         controller.notificationList.length +
        //             (controller.hasMore ? 1 : 0),
        //
        //         itemBuilder: (context, i) {
        //           final totalCount =
        //               controller.notificationList.length +
        //                   (controller.hasMore ? 1 : 0);
        //           if (i >= totalCount) {
        //             return const SizedBox.shrink();
        //           }
        //           if (i == controller.notificationList.length &&
        //               controller.hasMore) {
        //
        //             return ListTile(
        //               horizontalTitleGap: 0,
        //
        //               contentPadding: EdgeInsets.zero,
        //
        //               leading: CircleAvatar(
        //                 radius: 50,
        //                 child: ShimmerWidget.circular(height: 120, width: 120),
        //               ),
        //               title:  ShimmerWidget.rectangular(
        //                 height: 25,
        //                 width: 100,
        //               ),
        //               trailing: Padding(
        //                 padding: EdgeInsets.only(left: 15, right: 15),
        //                 child: SizedBox(
        //                   width: 50,
        //                   child: ShimmerWidget.rectangular(height: 25, width: 50),
        //                 ),
        //               ),
        //             );
        //           }
        //
        //           return Stack(
        //             children: [
        //               Padding(
        //                 padding: EdgeInsets.all(10),
        //                 child: Container(
        //                   decoration: BoxDecoration(
        //                     color: Theme.of(context).colorScheme.onPrimaryContainer,
        //                     borderRadius: BorderRadius.circular(10),
        //                     boxShadow:
        //                         Theme.of(context).scaffoldBackgroundColor ==
        //                                 AppColors.blackColor
        //                             ? []
        //                             : [
        //                               BoxShadow(
        //                                 blurRadius: 5,
        //                                 offset: Offset(0, 4),
        //                                 color: AppColors.backgroundColor,
        //                               ),
        //                               BoxShadow(
        //                                 blurRadius: 5,
        //                                 offset: Offset(0, -4),
        //                                 color: AppColors.backgroundColor.withAlpha(
        //                                   100,
        //                                 ),
        //                               ),
        //                             ],
        //                   ),
        //                   child: ListTile(
        //                     onTap: () {
        //                       if (!controller.notificationList[i].isRead) {
        //                         controller.notificationIndividualRead(i);
        //                       }
        //                       controller.openNavigator(controller.notificationList[i],controller.notificationList[i].senderId??0);
        //
        //                     },
        //                     horizontalTitleGap: 0,
        //                     dense: true,
        //                     visualDensity: VisualDensity.adaptivePlatformDensity,
        //                     contentPadding: EdgeInsets.only(
        //                       left: 15,
        //                       right: 10,
        //                       bottom: 10,
        //                       top: 10
        //                     ),
        //                     leading: Container(
        //                       width: 75,
        //                       height: 75,
        //                       alignment: Alignment.center,
        //                       clipBehavior: Clip.hardEdge,
        //
        //                       decoration: BoxDecoration(
        //                         shape: BoxShape.circle,
        //                         color:
        //                             Theme.of(
        //                               navigatorGlobalKey.currentState!.context,
        //                             ).colorScheme.secondaryContainer,
        //                       ),
        //                       child: getIcon(
        //                         controller.notificationList[i].templateCode,
        //                       ),
        //                     ),
        //
        //                     title: AppText(
        //                       text: controller.notificationList[i].title,
        //                       textSize: 15.0,
        //                       style: AppTextStyle.medium,
        //                       lineHeight: 1.4,
        //                       color: Theme.of(context).textTheme.titleLarge!.color,
        //                     ),
        //
        //                     trailing: Padding(
        //                       padding: const EdgeInsets.only(right: 10,left: 10),
        //                       child: AppText(
        //                         text: formatDateSmart(
        //                           controller.notificationList[i].createdAt,
        //                         ),
        //                         style: AppTextStyle.regular,
        //                         color: Theme.of(context).textTheme.bodySmall!.color,
        //                         textSize: 12.0,
        //                       ),
        //                     ),
        //                   ),
        //                 ),
        //               ),
        //               controller.notificationList[i].isRead==true
        //                   ? SizedBox()
        //                   : Positioned(
        //                     left: 10,
        //                     top: 8,
        //                     child: Container(
        //                       width: 10,
        //                       height: 70,
        //
        //                       decoration: BoxDecoration(
        //                         color: AppColors.redColor,
        //                         borderRadius: BorderRadius.only(
        //                           topLeft: Radius.circular(10),
        //                           bottomLeft: Radius.circular(10),
        //                         ),
        //                       ),
        //                     ),
        //                   ),
        //             ],
        //           );
        //         },
        //       ),
        //     ),
        //   ],
        // ),
      ),
    );
  }
}

SvgPicture getIcon(String type) {
  if (type == "CHAT_MESSAGE") {
    return SvgPicture.asset(
      AssetsImage.messageSvg,
      width: 25,
      height: 25,
      color: Theme.of(navigatorGlobalKey.currentState!.context).iconTheme.color,
    );
  } else if (type == "GROUP_MEMBER_REMOVED") {
    return SvgPicture.asset(
      AssetsImage.infoSVG,
      width: 25,
      height: 25,
      color: Theme.of(navigatorGlobalKey.currentState!.context).iconTheme.color,
    );
  } else {
    return SvgPicture.asset(
      AssetsImage.messageSvg,
      width: 25,
      height: 25,
      color: Theme.of(navigatorGlobalKey.currentState!.context).iconTheme.color,
    );
  }
}
