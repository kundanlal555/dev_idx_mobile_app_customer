import 'package:flutter_slidable/flutter_slidable.dart';

import '../../AppUtils/app_export_file.dart';
import '../../AppUtils/app_string.dart';
import '../../CommonWidget/common_slidable_widget.dart';
import '../../Model/more_option_model.dart';
import '../../ShinnerLoader/message_loading_item.dart';
import '../chat_item_page.dart';
import '../chat_profile_detail_page.dart';
import '../group_chat_item.dart';
import '../more_option_page.dart';
import 'Controller/archived_controller.dart';

class ArchivedPage extends StatelessWidget {
  const ArchivedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondaryFixed,
      appBar: customAppBar(title: "Archived"),
      body: Consumer<ArchivedController>(
        builder: (context, controller, child) {
          if (controller.loading) {
            return Padding(
              padding: const EdgeInsets.only(top: 20),
              child: MessageLoadingItem(),
            );
          } else if (controller.archiveList.isEmpty) {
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
                commonVerticalSpace(0.025),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await controller.archivedList(false);
                    },
                    child: SlidableAutoCloseBehavior(
                      closeWhenTapped: true,
                      child: ListView.separated(
                        itemCount: controller.archiveList.length,
                        itemBuilder: (context, i) {
                          return Slidable(
                            key: ValueKey(i),
                            endActionPane: ActionPane(
                              motion: ScrollMotion(),

                              extentRatio: 0.40,
                              children: [
                                CommonSlidableWidget(
                                  name: '',
                                  icon: Icons.delete,
                                  color: Color(0xffFFD7D7),
                                  iconColor: Color(0xffFF3030),
                                  voidCallback: () {
                                    controller.removeChat(
                                      controller.archiveList[i].id!.toString(),

                                      i,
                                    );
                                  },
                                ),
                                CommonSlidableWidget(
                                  name: 'More',
                                  icon: Icons.more_vert,
                                  voidCallback: () {
                                    _showBottomSheet(
                                      click: () {},
                                      context,
                                      widget: MoreOptionPage(
                                        displayName:
                                            controller.archiveList[i].isGroup ==
                                                    true
                                                ? controller
                                                    .archiveList[i]
                                                    .group!
                                                    .name
                                                : PrefUtils()
                                                        .getUserModel()!
                                                        .profile!
                                                        .id ==
                                                    controller
                                                        .archiveList[i]
                                                        .sender!
                                                        .id
                                                ? "${controller.archiveList[i].receiver!.firstName} ${controller.archiveList[i].receiver!.lastName}"
                                                : "${controller.archiveList[i].sender!.firstName} ${controller.archiveList[i].sender!.lastName}",
                                        onclick: (value) {
                                          openNavigation(value, controller, i);
                                        },

                                        chatItemList: [
                                          MoreOptionModel(
                                            imageName: AssetsImage.starSvg,
                                            name: 'star',
                                            type: 'star',
                                          ),
                                          MoreOptionModel(
                                            imageName: AssetsImage.addIconSvg,
                                            name: 'reminder',
                                            type: 'reminder',
                                          ),
                                          MoreOptionModel(
                                            imageName: AssetsImage.archiveSvg,
                                            name: 'archive',
                                            type: 'archive',
                                          ),
                                          MoreOptionModel(
                                            imageName: AssetsImage.blockSvg,
                                            name: 'block',
                                            type: 'block',
                                          ),
                                        ],
                                        userPreferences:
                                            controller
                                                .archiveList[i]
                                                .userPreferences!,
                                        isEditReminder:
                                            controller
                                                .archiveList[i]
                                                .isReminder ??
                                            0,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            child:
                                controller.archiveList[i].isGroup == true
                                    ? GroupChatItem(
                                      isNotification:
                                          controller
                                                      .archiveList[i]
                                                      .isReminder ==
                                                  1
                                              ? true
                                              : false,
                                      count:
                                          controller
                                                  .archiveList[i]
                                                  .messages
                                                  .isEmpty
                                              ? controller
                                                      .archiveList[i]
                                                      .unreadCount ??
                                                  0
                                              : (controller
                                                              .archiveList[i]
                                                              .messages[0]
                                                              .count ??
                                                          0)
                                                      .toInt() +
                                                  (controller
                                                              .archiveList[i]
                                                              .unreadCount ??
                                                          0)
                                                      .toInt(),
                                      messageType:
                                          controller
                                                  .archiveList[i]
                                                  .messages
                                                  .isEmpty
                                              ? ""
                                              : controller
                                                  .archiveList[i]
                                                  .messages[0]
                                                  .messageType,
                                      isBlock:
                                          controller
                                                      .archiveList[i]
                                                      .userPreferences
                                                      ?.isBlocked ==
                                                  true
                                              ? true
                                              : false,
                                      image: "",
                                      isMuted: false,
                                      isPin: false,
                                      isStarred:
                                          controller
                                              .archiveList[i]
                                              .userPreferences
                                              ?.starred ??
                                          false,
                                      lastActivity:
                                          controller
                                              .archiveList[i]
                                              .lastActivity!,
                                      message:
                                          controller
                                                  .archiveList[i]
                                                  .messages
                                                  .isEmpty
                                              ? ""
                                              : controller
                                                      .archiveList[i]
                                                      .messages[0]
                                                      .content ??
                                                  "",
                                      name:
                                          controller
                                              .archiveList[i]
                                              .group
                                              ?.name ??
                                          "",
                                      onProfileCLick: () {
                                        Navigator.pushNamed(
                                          context,
                                          chatProfileRoute,
                                          arguments: {
                                            "chatId":
                                                controller.archiveList[i].id,
                                            "otherUserId":
                                                controller
                                                    .archiveList[i]
                                                    .chatGroupId,
                                            "isMessagePage": true,
                                          },
                                        ).then((value) {
                                          controller.archivedList(false);
                                        });
                                      },
                                      onCLick: () {
                                        Navigator.pushNamed(
                                          context,
                                          conversationRoute,
                                          arguments: {
                                            "chatModel": ChatModel(
                                              id:
                                                  controller
                                                      .archiveList[i]
                                                      .group!
                                                      .id,

                                              firstName:
                                                  controller
                                                      .archiveList[i]
                                                      .group!
                                                      .name,
                                              lastName: "",
                                              email: "",
                                              phone: "",
                                              countryCode: "",
                                              deviceName: "",
                                              deviceType: "",
                                              deviceToken: "",
                                              address: "",

                                              imageFile: ImageFile(
                                                id:
                                                    controller
                                                        .archiveList[i]
                                                        .group!
                                                        .groupIconFile
                                                        ?.id ??
                                                    0,
                                                fileName:
                                                    controller
                                                        .archiveList[i]
                                                        .group!
                                                        .groupIconFile
                                                        ?.fileName ??
                                                    "",
                                                fileUrl:
                                                    controller
                                                        .archiveList[i]
                                                        .group!
                                                        .groupIconFile
                                                        ?.fileUrl ??
                                                    "",
                                              ),
                                            ),
                                            "chatId":
                                                controller.archiveList[i].id,
                                            "chatGroupId":
                                                controller
                                                    .archiveList[i]
                                                    .chatGroupId,
                                            "isOnline": "offline",
                                            "block":
                                                controller
                                                    .archiveList[i]
                                                    .userPreferences!
                                                    .isBlocked ??
                                                false,
                                            "groupImage":
                                                controller
                                                    .archiveList[i]
                                                    .group!
                                                    .groupIconFile
                                                    ?.fileUrl ??
                                                "",
                                            "isGroup":
                                                controller
                                                    .archiveList[i]
                                                    .isGroup,
                                            "isLeft":
                                                controller
                                                    .archiveList[i]
                                                    .isLeftGroup,
                                          },
                                        ).then((value) {
                                          controller.archivedList(false);
                                        });
                                      },
                                    )
                                    : ChatItemPage(
                                      messageType:
                                          controller
                                                  .archiveList[i]
                                                  .messages
                                                  .isEmpty
                                              ? ""
                                              : controller
                                                  .archiveList[i]
                                                  .messages[0]
                                                  .messageType,
                                      isOnline:
                                          PrefUtils()
                                                      .getUserModel()!
                                                      .profile!
                                                      .id ==
                                                  controller
                                                      .archiveList[i]
                                                      .sender!
                                                      .id
                                              ? controller
                                                          .archiveList[i]
                                                          .receiver!
                                                          .presenceStatus ==
                                                      "online"
                                                  ? true
                                                  : false
                                              : controller
                                                      .archiveList[i]
                                                      .sender!
                                                      .presenceStatus ==
                                                  "online"
                                              ? true
                                              : false,
                                      lastName:
                                          PrefUtils()
                                                      .getUserModel()!
                                                      .profile!
                                                      .id ==
                                                  controller
                                                      .archiveList[i]
                                                      .sender!
                                                      .id
                                              ? controller
                                                  .archiveList[i]
                                                  .receiver!
                                                  .lastName
                                              : controller
                                                  .archiveList[i]
                                                  .sender!
                                                  .lastName,
                                      firstName:
                                          PrefUtils()
                                                      .getUserModel()!
                                                      .profile!
                                                      .id ==
                                                  controller
                                                      .archiveList[i]
                                                      .sender!
                                                      .id
                                              ? controller
                                                  .archiveList[i]
                                                  .receiver!
                                                  .firstName
                                              : controller
                                                  .archiveList[i]
                                                  .sender!
                                                  .firstName,
                                      isNotification:
                                          controller
                                                      .archiveList[i]
                                                      .isReminder ==
                                                  1
                                              ? true
                                              : false,
                                      isReminder:
                                          controller
                                                      .archiveList[i]
                                                      .isEditReminder ==
                                                  1
                                              ? true
                                              : false,
                                      count:
                                          controller
                                                  .archiveList[i]
                                                  .messages
                                                  .isEmpty
                                              ? controller
                                                      .archiveList[i]
                                                      .unreadCount ??
                                                  0
                                              : (controller
                                                              .archiveList[i]
                                                              .messages[0]
                                                              .count ??
                                                          0)
                                                      .toInt() +
                                                  (controller
                                                              .archiveList[i]
                                                              .unreadCount ??
                                                          0)
                                                      .toInt(),
                                      isBlock:
                                          controller
                                                      .archiveList[i]
                                                      .userPreferences!
                                                      .isBlocked ==
                                                  true
                                              ? true
                                              : false,
                                      onCLick: () {
                                        Navigator.pushNamed(
                                          context,
                                          conversationRoute,
                                          arguments: {
                                            "chatModel": ChatModel(
                                              id:
                                                  PrefUtils()
                                                              .getUserModel()!
                                                              .profile!
                                                              .id ==
                                                          controller
                                                              .archiveList[i]
                                                              .sender!
                                                              .id
                                                      ? controller
                                                          .archiveList[i]
                                                          .receiver!
                                                          .id
                                                      : controller
                                                          .archiveList[i]
                                                          .sender!
                                                          .id,

                                              firstName:
                                                  PrefUtils()
                                                              .getUserModel()!
                                                              .profile!
                                                              .id ==
                                                          controller
                                                              .archiveList[i]
                                                              .sender!
                                                              .id
                                                      ? controller
                                                          .archiveList[i]
                                                          .receiver!
                                                          .firstName
                                                      : controller
                                                          .archiveList[i]
                                                          .sender!
                                                          .firstName,
                                              lastName:
                                                  PrefUtils()
                                                              .getUserModel()!
                                                              .profile!
                                                              .id ==
                                                          controller
                                                              .archiveList[i]
                                                              .sender!
                                                              .id
                                                      ? controller
                                                          .archiveList[i]
                                                          .receiver!
                                                          .firstName
                                                      : controller
                                                          .archiveList[i]
                                                          .sender!
                                                          .firstName,
                                              email: "",
                                              phone: "",
                                              countryCode: "",
                                              deviceName: "",
                                              deviceType: "",
                                              deviceToken: "",
                                              address: "",

                                              imageFile: null,
                                            ),
                                            "chatId":
                                                controller.archiveList[i].id,
                                            "chatGroupId":
                                                controller
                                                    .archiveList[i]
                                                    .chatGroupId,
                                            "isOnline":
                                                controller
                                                            .archiveList[i]
                                                            .sender!
                                                            .id ==
                                                        PrefUtils()
                                                            .getUserModel()!
                                                            .profile!
                                                            .id
                                                    ? controller
                                                        .archiveList[i]
                                                        .receiver!
                                                        .presenceStatus
                                                    : controller
                                                        .archiveList[i]
                                                        .sender!
                                                        .presenceStatus,

                                            "block":
                                                controller
                                                    .archiveList[i]
                                                    .userPreferences!
                                                    .isBlocked,
                                            "groupImage": "",
                                            "isGroup":
                                                controller
                                                    .archiveList[i]
                                                    .isGroup,
                                            "isLeft":
                                                controller
                                                    .archiveList[i]
                                                    .isLeftGroup,
                                          },
                                        ).then((value) {
                                          controller.archivedList(false);
                                        });
                                      },
                                      onProfileCLick: () {
                                        _showBottomSheet(
                                          click: () {
                                            controller.archivedList(false);
                                          },
                                          context,
                                          widget: Padding(
                                            padding: const EdgeInsets.all(15.0),
                                            child: ChatProfileDetailPage(
                                              chatList:
                                                  controller.archiveList[i],
                                            ),
                                          ),
                                        );
                                      },
                                      name:
                                          PrefUtils()
                                                      .getUserModel()!
                                                      .profile!
                                                      .id ==
                                                  controller
                                                      .archiveList[i]
                                                      .sender!
                                                      .id
                                              ? "${controller.archiveList[i].receiver!.firstName} ${controller.archiveList[i].receiver!.lastName}"
                                              : "${controller.archiveList[i].sender!.firstName} ${controller.archiveList[i].sender!.lastName}",
                                      image:
                                          PrefUtils()
                                                      .getUserModel()!
                                                      .profile!
                                                      .id ==
                                                  controller
                                                      .archiveList[i]
                                                      .sender!
                                                      .id
                                              ? controller
                                                      .archiveList[i]
                                                      .receiver!
                                                      .imageFile
                                                      ?.fileUrl ??
                                                  ""
                                              : controller
                                                      .archiveList[i]
                                                      .sender!
                                                      .imageFile
                                                      ?.fileUrl ??
                                                  "",
                                      lastActivity:
                                          controller
                                              .archiveList[i]
                                              .lastActivity,
                                      isMuted: false,
                                      isPin: false,
                                      isStarred:
                                          controller
                                              .archiveList[i]
                                              .userPreferences
                                              ?.starred ??
                                          false,
                                      message:
                                          controller
                                                  .archiveList[i]
                                                  .messages
                                                  .isEmpty
                                              ? ""
                                              : controller
                                                  .archiveList[i]
                                                  .messages[0]
                                                  .content,
                                    ),
                          );
                        },
                        separatorBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(left: 15, right: 0),
                            child: Divider(
                              indent: 85,

                              //     color:
                              // Color(0xffE0E0E0)
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}

void _showBottomSheet(
  BuildContext context, {
  required widget,
  required VoidCallback click,
}) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return widget;
    },
  ).then((value) {
    click();
  });
}

void openNavigation(type, ArchivedController controller, int i) {
  Navigator.pop(navigatorGlobalKey.currentState!.context);

  switch (type) {
    case 'star':
      controller.archiveList[i].chatGroupId == null
          ? controller.setStarChatEvent(
            controller.archiveList[i].id.toString(),
            i,
          )
          : controller.setStarChatEvent(
            controller.archiveList[i].id.toString(),
            i,
          );

      break;
    case 'reminder':
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        reminderRoutePage,
        arguments: {
          "chatId": controller.archiveList[i].id.toString(),
          "edit":
              controller.archiveList[i].isEditReminder == 1 &&
                      controller.archiveList[i].isReminder == 1
                  ? true
                  : false,
        },
      ).then((value) => controller.setReminderValue(value));
      break;

    case 'pin':
      controller.setPinEvent(
        controller.archiveList[i].userPreferences?.isArchived ?? false,
        controller.archiveList[i].id.toString(),
        i,
      );
      break;
    case 'archive':
      controller.setArchiveEvent(
        controller.archiveList[i].userPreferences?.isArchived ?? false,
        controller.archiveList[i].id.toString(),
        i,
      );
      break;
    case 'block':
      DialogUtils.showMyDialog(
        onCancelTap: () {
          Navigator.pop(navigatorGlobalKey.currentState!.context);
        },
        onDoneTap: () {
          controller.setBlockChat(controller.archiveList[i].id.toString(), i);
        },
        title:
            controller.archiveList[i].isGroup == true
                ? controller.archiveList[i].userPreferences!.isBlocked == true
                    ? unBlockGroupChatTitle
                    : "$blockGroupChatTitle"
                        "'${controller.archiveList[i].group!.name}?'"
                : controller.archiveList[i].userPreferences!.isBlocked == true
                ? unBlockSingleChatSubtitle
                : blockSingleChatTitle,
        subTitle:
            controller.archiveList[i].isGroup == true
                ? blockGroupChatSubtitle
                : controller.archiveList[i].isGroup == true
                ? unBlockSingleChatSubtitle
                : blockSingleChatSubtitle,

        submitButtonName: "Allow",
        cancelButtonName: "Don’t Allow",
      );
      break;
  }
}
