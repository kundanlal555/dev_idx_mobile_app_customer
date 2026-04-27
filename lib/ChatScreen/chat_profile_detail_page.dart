import '../../CommonWidget/common_svg_picture_widget.dart';

import '../../Model/ChatModel/chat_member_list_model.dart' hide ImageFile;

import '../AppUtils/app_export_file.dart';
import '../VideoCallScreen/call_helper.dart';
import '../helper/avatar_color_generator.dart';

class ChatProfileDetailPage extends StatelessWidget {
  ChatMemberModel chatList;

  ChatProfileDetailPage({required this.chatList, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(),

            Padding(
              padding: const EdgeInsets.only(left: 50),
              child: AppText(
                text: "User Information",
                style: AppTextStyle.medium,
                textAlign: TextAlign.center,
                textSize: 16.0,
                maxlines: 1,
                lineHeight: 1.5,
              ),
            ),
            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(Icons.close),
            ),
          ],
        ),
        commonVerticalSpace(0.01),
        Container(
          width: 120,
          height: 110,
          clipBehavior: Clip.antiAliasWithSaveLayer,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AvatarColorGenerator.getColor(
              chatList.receiver!.id == PrefUtils().getUserModel()!.profile!.id
                  ? chatList.sender!.firstName
                  : chatList.receiver!.firstName,
            ),
            border: Border.all(
              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).colorScheme.surfaceContainer,
              width: 2.5,
            ),
          ),
          child: NetworkImageWidget(
            lastName:
                chatList.receiver!.id == PrefUtils().getUserModel()!.profile!.id
                    ? chatList.sender!.lastName
                    : chatList.receiver!.lastName,
            imageUrl:
                chatList.receiver!.id == PrefUtils().getUserModel()!.profile!.id
                    ? chatList.sender!.imageFile?.fileUrl ?? ""
                    : chatList.receiver!.imageFile?.fileUrl ?? "",
            firstName:
                chatList.receiver!.id == PrefUtils().getUserModel()!.profile!.id
                    ? chatList.sender!.firstName
                    : chatList.receiver!.firstName,
            fit: BoxFit.cover,
          ),
        ),
        commonVerticalSpace(0.02),
        Center(
          child: AppText(
            text:
                chatList.receiver!.id == PrefUtils().getUserModel()!.profile!.id
                    ? "${chatList.sender!.firstName} ${chatList.sender!.lastName}"
                    : "${chatList.receiver!.firstName} ${chatList.receiver!.lastName}",
            textSize: 18.0,
            style: AppTextStyle.title,
            lineHeight: 1.4,
            textAlign: TextAlign.center,
          ),
        ),
        commonVerticalSpace(0.025),

        SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.of(context).viewInsets.bottom, // Keyboard height
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                circleMessage(
                  icon: AssetsImage.messageSvg,
                  onclick: () {
                    Navigator.pushNamed(
                      context,
                      conversationRoute,

                      arguments: {
                        "chatModel": ChatModel(
                          id:
                              PrefUtils().getUserModel()?.profile?.id ==
                                      chatList.sender?.id
                                  ? chatList.receiver?.id
                                  : chatList.senderId,

                          firstName:
                              PrefUtils().getUserModel()?.profile?.id ==
                                      chatList.sender?.id
                                  ? chatList.receiver?.firstName
                                  : chatList.sender?.firstName,
                          lastName:
                              PrefUtils().getUserModel()?.profile?.id ==
                                      chatList.sender?.id
                                  ? chatList.receiver?.lastName
                                  : chatList.sender?.lastName,
                          email: "",
                          phone: "",
                          countryCode: "",
                          deviceName: "",
                          deviceType: "",
                          deviceToken: "",
                          address: "",

                          imageFile: ImageFile(
                            id: 0,

                            fileName:
                                PrefUtils().getUserModel()?.profile?.id ==
                                        chatList.sender?.id
                                    ? chatList.receiver?.imageFile?.fileName ??
                                        ""
                                    : chatList.sender?.imageFile?.fileName ??
                                        "",
                            fileUrl:
                                PrefUtils().getUserModel()?.profile?.id ==
                                        chatList.sender?.id
                                    ? chatList.receiver?.imageFile?.fileUrl ??
                                        ""
                                    : chatList.sender?.imageFile?.fileUrl ?? "",
                          ),
                        ),
                        "chatId": int.parse(chatList.id.toString()),
                        "chatGroupId": null,
                        "isOnline": "online",

                        "block": chatList.userPreferences?.isBlocked ?? false,
                        "groupImage": "",
                        "isGroup": chatList.isGroup ?? false,
                        "isLeft": 0,
                      },
                    );
                  },
                ),
                commonHorizontalSpace(0.04),
                circleMessage(
                  icon: AssetsImage.callIconSvg,
                  onclick: () {
                    CallHelper.startCall(
                      context: context,
                      chatId: chatList.id ?? 0,
                      otherUserId:
                          (PrefUtils().getUserModel()?.profile?.id ==
                                  chatList.sender?.id
                              ? chatList.receiver?.id
                              : chatList.senderId) ??
                          0,
                      otherUserName:
                          PrefUtils().getUserModel()?.profile?.id ==
                                  chatList.sender?.id
                              ? "${chatList.receiver?.firstName} ${chatList.receiver?.lastName}"
                              : "${chatList.sender?.firstName} ${chatList.sender?.lastName}",
                      audioOnly: true,
                      otherUserAvatar:
                          chatList.receiver!.id ==
                                  PrefUtils().getUserModel()!.profile!.id
                              ? chatList.sender!.imageFile?.fileUrl ?? ""
                              : chatList.receiver!.imageFile?.fileUrl ?? "",
                    );
                  },
                ),

                commonHorizontalSpace(0.04),
                circleMessage(
                  icon: AssetsImage.videoSvg,
                  onclick: () {
                    CallHelper.startCall(
                      context: context,
                      chatId: chatList.id ?? 0,
                      otherUserId:
                          (PrefUtils().getUserModel()?.profile?.id ==
                                  chatList.sender?.id
                              ? chatList.receiver?.id
                              : chatList.senderId) ??
                          0,
                      otherUserName:
                          PrefUtils().getUserModel()?.profile?.id ==
                                  chatList.sender?.id
                              ? "${chatList.receiver?.firstName} ${chatList.receiver?.lastName}"
                              : "${chatList.sender?.firstName} ${chatList.sender?.lastName}",
                      audioOnly: false,
                      otherUserAvatar:
                          chatList.receiver!.id ==
                                  PrefUtils().getUserModel()!.profile!.id
                              ? chatList.sender!.imageFile?.fileUrl ?? ""
                              : chatList.receiver!.imageFile?.fileUrl ?? "",
                    );
                  },
                ),
                commonHorizontalSpace(0.04),
                circleMessage(
                  icon: AssetsImage.AddreminderSVG,
                  onclick: () {
                    Navigator.pushNamed(
                      context,
                      reminderRoutePage,
                      arguments: {
                        "chatId": chatList.id.toString(),
                        "edit":
                        chatList.isEditReminder == 1 &&
                            chatList.isReminder == 1
                            ? true
                            : false,
                      },
                    );
                  },
                ),

                commonHorizontalSpace(0.04),
                circleMessage(
                  icon: AssetsImage.infoSVG,
                  onclick: () {
                    Navigator.pushNamed(
                      context,
                      chatProfileRoute,
                      arguments: {
                        "chatId": chatList.id,
                        "otherUserId":
                            chatList.receiver!.id ==
                                    PrefUtils().getUserModel()!.profile!.id
                                ? chatList.sender!.id
                                : chatList.receiver!.id,
                        "isMessagePage": true,
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Widget circleMessage({required String icon, required VoidCallback onclick}) {
  return GestureDetector(
    onTap: () {
      onclick();
    },
    child: CircleAvatar(
      radius: 25,
      backgroundColor:
          Theme.of(
            navigatorGlobalKey.currentState!.context,
          ).colorScheme.secondaryContainer,
      child: Transform.scale(
        scale: 1.2,
        child: CommonSvgPictureWidget(
          width: 20,
          height: 20,
          image: icon,
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).iconTheme.color!,
        ),
      ),
    ),
  );
}
