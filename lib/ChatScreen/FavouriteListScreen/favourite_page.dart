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

class FavouritePage extends StatefulWidget {
  const FavouritePage({super.key});

  @override
  State<FavouritePage> createState() => _FavouritePageState();
}

class _FavouritePageState extends State<FavouritePage> {
  ChatMessageController? _chatMessageController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _chatMessageController = context.read<ChatMessageController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chatMessageController!.reset();
      _chatMessageController!.intCall("starred");
    });
  }

  @override
  Widget build(BuildContext context) {
    return  RefreshIndicator(
      onRefresh: () async {
        // Call your refresh method here, for example:
        await context.read<ChatMessageController>().chat(false);
      },
      child: Consumer<ChatMessageController>(
        builder: (context, controller, child) {
          if (controller.loading) {
            return MessageLoadingItem();
          } else if (controller.chatList.isEmpty) {
            return Center(
              child: AppText(
                text: "No Record Found",
                style: AppTextStyle.medium,
                textSize: 20.0,
              ),
            );
          } else {
            return SlidableAutoCloseBehavior(
              closeWhenTapped: true,
              child: ListView.separated(
                itemCount: controller.chatList.length,

                itemBuilder: (context, i) {
                  return Slidable(
                    endActionPane: ActionPane(
                      motion: ScrollMotion(),
                      extentRatio: 0.45,
                      children: [
                        CommonSlidableWidget(
                          name: '',
                          icon:
                              controller.chatList[i].userPreferences!.isMuted ==
                                      true
                                  ? Icons.volume_off_sharp
                                  : Icons.volume_up,
                          voidCallback: () {
                            controller.setMuteEvent(
                              controller.chatList[i].userPreferences!.isMuted,
                              controller.chatList[i].id.toString(),
                              i,
                            );
                          },
                          color: Color(0xffDFECFF),
                          iconColor: Color(0xff0059FF),
                        ),
                        CommonSlidableWidget(
                          name: '',
                          icon: Icons.delete,
                          color: Color(0xffFFD7D7),
                          iconColor: Color(0xffFF3030),
                          voidCallback: () {
                            controller.removeChat(
                              controller.chatList[i].id.toString(),

                              i,
                            );
                          },
                        ),
                        CommonSlidableWidget(
                          name: 'More',
                          icon: Icons.more_vert,
                          voidCallback: () {
                            _showBottomSheet(
                              context,
                              widget: MoreOptionPage(
                                displayName:
                                    controller.chatList[i].isGroup == true
                                        ? controller.chatList[i].group!.name
                                        : PrefUtils()
                                                .getUserModel()!
                                                .profile!
                                                .id ==
                                            controller.chatList[i].sender!.id
                                        ? "${controller.chatList[i].receiver!.firstName} ${controller.chatList[i].receiver!.lastName}"
                                        : "${controller.chatList[i].sender!.firstName} ${controller.chatList[i].sender!.lastName}",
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
                                    imageName: AssetsImage.pinSvg,
                                    name: 'pin',
                                    type: 'pin',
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
                                    controller.chatList[i].userPreferences!,
                                isEditReminder:
                                    controller.chatList[i].isReminder ?? 0,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    child:
                        controller.chatList[i].isGroup == true
                            ? GroupChatItem(
                              isNotification:
                                  controller.chatList[i].isReminder == 1
                                      ? true
                                      : false,
                              count: controller.chatList[i].unreadCount ?? 0,
                              messageType:
                                  controller.chatList[i].messages.isEmpty
                                      ? ""
                                      : controller
                                          .chatList[i]
                                          .messages[0]
                                          .messageType,
                              isBlock:
                                  controller
                                              .chatList[i]
                                              .userPreferences
                                              ?.isBlocked ==
                                          true
                                      ? true
                                      : false,
                              image: "",
                              isMuted:
                                  controller
                                      .chatList[i]
                                      .userPreferences
                                      ?.isMuted ??
                                  false,
                              isPin:
                                  controller
                                      .chatList[i]
                                      .userPreferences
                                      ?.pinned ??
                                  false,
                              isStarred:
                                  controller
                                      .chatList[i]
                                      .userPreferences
                                      ?.starred ??
                                  false,
                              lastActivity: controller.chatList[i].lastActivity!,
                              message:
                                  controller.chatList[i].messages.isEmpty
                                      ? ""
                                      : controller
                                              .chatList[i]
                                              .messages[0]
                                              .content ??
                                          "",
                              name: controller.chatList[i].group?.name ?? "",
                              onProfileCLick: () {
                                Navigator.pushNamed(
                                  context,
                                  chatProfileRoute,
                                  arguments: {
                                    "chatId": controller.chatList[i].id,
                                    "otherUserId":
                                        controller.chatList[i].chatGroupId,
                                    "isMessagePage":true,
                                  },
                                );
                              },
                              onCLick: () {
                                Navigator.pushNamed(
                                  context,
                                  conversationRoute,
                                  arguments: {
                                    "chatModel": ChatModel(
                                      id: controller.chatList[i].group!.id,

                                      firstName:
                                          controller.chatList[i].group!.name,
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
                                                .chatList[i]
                                                .group!
                                                .groupIconFile
                                                ?.id ??
                                            0,
                                        fileName:
                                            controller
                                                .chatList[i]
                                                .group!
                                                .groupIconFile
                                                ?.fileName ??
                                            "",
                                        fileUrl:
                                            controller
                                                .chatList[i]
                                                .group!
                                                .groupIconFile
                                                ?.fileUrl ??
                                            "",
                                      ),
                                    ),
                                    "chatId": controller.chatList[i].id,
                                    "chatGroupId":
                                        controller.chatList[i].chatGroupId,
                                    "isOnline": "offline",
                                    "block":
                                        controller
                                            .chatList[i]
                                            .userPreferences!
                                            .isBlocked ??
                                        false,

                                    "groupImage":
                                        controller
                                            .chatList[i]
                                            .group!
                                            .groupIconFile
                                            ?.fileUrl ??
                                        "",
                                    "isGroup": controller.chatList[i].isGroup,
                                    "isLeft":  controller.chatList[i].isLeftGroup,
                                  },
                                ).then((Value) {
                                  if (Value == true) {
                                    controller.chat(false);
                                  }
                                });
                              },
                            )
                            : ChatItemPage(
                              messageType:
                                  controller.chatList[i].messages.isEmpty
                                      ? ""
                                      : controller
                                          .chatList[i]
                                          .messages[0]
                                          .messageType,
                              isOnline:
                                  PrefUtils().getUserModel()!.profile!.id ==
                                          controller.chatList[i].sender!.id
                                      ? controller
                                                  .chatList[i]
                                                  .receiver!
                                                  .presenceStatus ==
                                              "online"
                                          ? true
                                          : false
                                      : controller
                                              .chatList[i]
                                              .sender!
                                              .presenceStatus ==
                                          "online"
                                      ? true
                                      : false,
                              lastName:
                                  PrefUtils().getUserModel()!.profile!.id ==
                                          controller.chatList[i].sender!.id
                                      ? controller.chatList[i].receiver!.lastName
                                      : controller.chatList[i].sender!.lastName,
                              firstName:
                                  PrefUtils().getUserModel()!.profile!.id ==
                                          controller.chatList[i].sender!.id
                                      ? controller.chatList[i].receiver!.firstName
                                      : controller.chatList[i].sender!.firstName,
                              isNotification:
                                  controller.chatList[i].isReminder == 1
                                      ? true
                                      : false,
                              isReminder:
                                  controller.chatList[i].isEditReminder == 1
                                      ? true
                                      : false,
                              count:
                                  controller.chatList[i].messages.isEmpty
                                      ? controller.chatList[i].unreadCount ?? 0
                                      : (controller
                                                      .chatList[i]
                                                      .messages[0]
                                                      .count ??
                                                  0)
                                              .toInt() +
                                          (controller.chatList[i].unreadCount ??
                                                  0)
                                              .toInt(),

                              isBlock:
                                  controller
                                              .chatList[i]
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
                                                      .chatList[i]
                                                      .sender!
                                                      .id
                                              ? controller
                                                  .chatList[i]
                                                  .receiver!
                                                  .id
                                              : controller.chatList[i].sender!.id,

                                      firstName:
                                          PrefUtils()
                                                      .getUserModel()!
                                                      .profile!
                                                      .id ==
                                                  controller
                                                      .chatList[i]
                                                      .sender!
                                                      .id
                                              ? controller
                                                  .chatList[i]
                                                  .receiver!
                                                  .firstName
                                              : controller
                                                  .chatList[i]
                                                  .sender!
                                                  .firstName,
                                      lastName:
                                          PrefUtils()
                                                      .getUserModel()!
                                                      .profile!
                                                      .id ==
                                                  controller
                                                      .chatList[i]
                                                      .sender!
                                                      .id
                                              ? controller
                                                  .chatList[i]
                                                  .receiver!
                                                  .lastName
                                              : controller
                                                  .chatList[i]
                                                  .sender!
                                                  .lastName,
                                      email: "",
                                      phone: "",
                                      countryCode: "",
                                      deviceName: "",
                                      deviceType: "",
                                      deviceToken: "",
                                      address: "",

                                      imageFile:
                                          PrefUtils()
                                                      .getUserModel()!
                                                      .profile!
                                                      .id ==
                                                  controller
                                                      .chatList[i]
                                                      .sender!
                                                      .id
                                              ? ImageFile(
                                                id:
                                                    controller
                                                        .chatList[i]
                                                        .receiver!
                                                        .imageFile
                                                        ?.id ??
                                                    0,
                                                fileName:
                                                    controller
                                                        .chatList[i]
                                                        .receiver!
                                                        .imageFile
                                                        ?.fileUrl ??
                                                    "",
                                                fileUrl:
                                                    controller
                                                        .chatList[i]
                                                        .receiver!
                                                        .imageFile
                                                        ?.fileUrl ??
                                                    "",
                                              )
                                              : ImageFile(
                                                id:
                                                    controller
                                                        .chatList[i]
                                                        .sender!
                                                        .imageFile
                                                        ?.id ??
                                                    0,
                                                fileName:
                                                    controller
                                                        .chatList[i]
                                                        .sender!
                                                        .imageFile
                                                        ?.fileUrl ??
                                                    "",
                                                fileUrl:
                                                    controller
                                                        .chatList[i]
                                                        .sender!
                                                        .imageFile
                                                        ?.fileUrl ??
                                                    "",
                                              ),
                                    ),
                                    "chatId": controller.chatList[i].id,
                                    "chatGroupId":
                                        controller.chatList[i].chatGroupId,
                                    "isOnline":
                                        controller.chatList[i].sender!.id ==
                                                PrefUtils()
                                                    .getUserModel()!
                                                    .profile!
                                                    .id
                                            ? controller
                                                .chatList[i]
                                                .receiver!
                                                .presenceStatus
                                            : controller
                                                .chatList[i]
                                                .sender!
                                                .presenceStatus,

                                    "block":
                                        controller
                                            .chatList[i]
                                            .userPreferences
                                            ?.isBlocked ??
                                        false,
                                    "groupImage": "",
                                    "isGroup": controller.chatList[i].isGroup,
                                    "isLeft":  controller.chatList[i].isLeftGroup,
                                  },
                                ).then((Value) {
                                  if (Value == true) {
                                    controller.chat(false);
                                  }
                                });
                              },
                              onProfileCLick: () {
                                _showBottomSheet(
                                  context,
                                  widget: Padding(
                                    padding: const EdgeInsets.all(15.0),
                                    child: ChatProfileDetailPage(
                                      chatList: controller.chatList[i],
                                    ),
                                  ),
                                );
                              },
                              name:
                                  PrefUtils().getUserModel()!.profile!.id ==
                                          controller.chatList[i].sender!.id
                                      ? "${controller.chatList[i].receiver!.firstName} ${controller.chatList[i].receiver!.lastName}"
                                      : "${controller.chatList[i].sender!.firstName} ${controller.chatList[i].sender!.lastName}",
                              image:
                                  PrefUtils().getUserModel()!.profile!.id ==
                                          controller.chatList[i].sender!.id
                                      ? controller
                                              .chatList[i]
                                              .receiver!
                                              .imageFile
                                              ?.fileUrl ??
                                          ""
                                      : controller
                                              .chatList[i]
                                              .sender!
                                              .imageFile
                                              ?.fileUrl ??
                                          "",
                              lastActivity: controller.chatList[i].lastActivity,
                              isMuted:
                                  controller
                                      .chatList[i]
                                      .userPreferences
                                      ?.isMuted ??
                                  false,
                              isPin:
                                  controller
                                      .chatList[i]
                                      .userPreferences
                                      ?.pinned ??
                                  false,
                              isStarred:
                                  controller
                                      .chatList[i]
                                      .userPreferences
                                      ?.starred ??
                                  false,
                              message:
                                  controller.chatList[i].messages.isEmpty
                                      ? ""
                                      : controller
                                          .chatList[i]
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
            );
          }
        },
      ),
    );
  }

  void openNavigation(type, ChatMessageController controller, int i) {
    Navigator.pop(context);

    switch (type) {
      case 'star':
        controller.chatList[i].chatGroupId == null
            ? controller.setStarChatEvent(
              controller.chatList[i].id.toString(),
              i,
              true,
            )
            : controller.setStarGroupChatEvent(
              controller.chatList[i].id.toString(),
              i,
              true,
            );
        break;
      case 'reminder':
        Navigator.pushNamed(
          context,
          reminderRoutePage,
          arguments: {
            "chatId": controller.chatList[i].id.toString(),
            "edit":
                controller.chatList[i].isEditReminder == 1 &&
                        controller.chatList[i].isReminder == 1
                    ? true
                    : false,
          },
        ).then((value) => controller.setReminderValue(value));
        break;
      case 'pin':
        controller.setPinEvent(
          controller.chatList[i].userPreferences?.isArchived ?? false,
          controller.chatList[i].id.toString(),
          i,
        );
        break;
      case 'archive':
        controller.setArchiveEvent(
          controller.chatList[i].userPreferences?.isArchived ?? false,
          controller.chatList[i].id.toString(),
          i,
        );
        break;
      case 'block':
        DialogUtils.showMyDialog(
          onCancelTap: () {
            Navigator.pop(navigatorGlobalKey.currentState!.context);
          },
          onDoneTap: () {
            controller.setBlockChat(controller.chatList[i].id.toString(), i);
          },
          title:
              controller.chatList[i].isGroup == true
                  ? controller.chatList[i].userPreferences!.isBlocked == true
                      ? unBlockGroupChatTitle
                      : "$blockGroupChatTitle"
                          "'${controller.chatList[i].group!.name}?'"
                  : controller.chatList[i].userPreferences!.isBlocked == true
                  ? unBlockSingleChatTitle
                  : blockSingleChatTitle,
          subTitle:
              controller.chatList[i].isGroup == true
                  ? blockGroupChatSubtitle
                  :
              controller.chatList[i].userPreferences!.isBlocked == true?unBlockSingleChatSubtitle:
              blockSingleChatSubtitle,

          submitButtonName: "Allow",
          cancelButtonName: "Don’t Allow",
        );
        break;
    }
  }
}

void _showBottomSheet(BuildContext context, {required widget}) {
  showModalBottomSheet(
    context: context,

    builder: (BuildContext context) {
      return widget;
    },
  );
}
