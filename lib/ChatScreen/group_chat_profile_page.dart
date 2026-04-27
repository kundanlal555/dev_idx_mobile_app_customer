import '../../AppUtils/app_string.dart';

import '../AppUtils/app_export_file.dart';
import '../CommonWidget/common_svg_picture_widget.dart';
import '../Model/ChatModel/single_chat_profile_response_model.dart';
import '../VideoCallScreen/call_helper.dart';
import '../helper/avatar_color_generator.dart';
import 'Controller/chat_profile_controller.dart';
import 'group_chat_item.dart';

class GroupChatProfilePage extends StatelessWidget {
  ChatProfileController? controller;

  GroupChatProfilePage({required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,

      children: [
        commonVerticalSpace(0.025),
        Center(
          child: Stack(
            clipBehavior: Clip.antiAlias,
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(3),
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AvatarColorGenerator.getColor(
                      controller!.singleChatProfileResponse!.groupDetails!.name,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: SizedBox(
                      height: 100,
                      width: 100,
                      child: NetworkImageWidget(
                        firstName:
                            controller!
                                .singleChatProfileResponse!
                                .groupDetails!
                                .name,
                        lastName: getChatShort(
                          controller!
                              .singleChatProfileResponse!
                              .groupDetails!
                              .name,
                        ),
                        imageUrl:
                            controller!
                                .singleChatProfileResponse!
                                .groupDetails!
                                .groupIconFile,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        commonVerticalSpace(0.025),

        AppText(
          text: controller!.singleChatProfileResponse!.groupDetails!.name,
          textSize: 17.0,
          style: AppTextStyle.medium,
          textAlign: TextAlign.center,
        ),

        commonVerticalSpace(0.03),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            circleMessage(
              icon: AssetsImage.messageSvg,
              onclick: () {
                // Navigator.pop(context);

                controller!.isMessagePage
                    ? Navigator.pushNamed(
                      context,
                      conversationRoute,

                      arguments: {
                        "chatModel": ChatModel(
                          id:
                              controller!
                                  .singleChatProfileResponse!
                                  .groupDetails!
                                  .id,

                          firstName:
                              controller!
                                  .singleChatProfileResponse!
                                  .groupDetails!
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
                            id: 0,
                            fileName: "",
                            fileUrl:
                                controller!
                                    .singleChatProfileResponse!
                                    .groupDetails
                                    ?.groupIconFile ??
                                "",
                          ),
                        ),
                        "chatId": int.parse(controller!.chatId),
                        "chatGroupId":
                            controller!
                                .singleChatProfileResponse!
                                .groupDetails
                                ?.id,
                        "isOnline": "offline",
                        "block": false,

                        "groupImage":
                            controller!
                                .singleChatProfileResponse!
                                .groupDetails
                                ?.groupIconFile ??
                            "",
                        "isGroup": true,
                        "isLeft": 0,
                      },
                    )
                    : Navigator.pop(context);
              },
            ),
            commonHorizontalSpace(0.04),
            circleMessage(
              icon: AssetsImage.callIconSvg,
              onclick: () {
                Navigator.pushNamed(
                  context,
                  participateMemberRoute,
                  arguments: {"chatId": int.parse(controller!.chatId)},
                ).then((value) {
                  if (value != null && value != false) {
                    final result = value as Map<String, dynamic>;

                    final List<int> groupUserIds = List<int>.from(result["ids"] ?? []);

                    final Map<int, GroupMember> idToMember =
                    Map<int, GroupMember>.fromEntries(
                      (result["member"] as List<GroupMember>).map(
                            (m) => MapEntry(m.id, m),
                      ),
                    );

                    final List<String> fullNames =
                    groupUserIds.map((id) {
                      final m = idToMember[id];
                      return "${m?.firstName ?? ""} ${m?.lastName ?? ""}".trim();
                    }).toList();
                    CallHelper.startCall(
                      context: context,
                      chatId: int.parse(controller!.chatId),
                      otherUserId: 0,
                      otherUserName:
                      fullNames.join(","),
                      chatGroupId:
                      controller!
                          .singleChatProfileResponse!
                          .groupDetails!
                          .id,
                      groupUserIds: groupUserIds,
                      // all members to call
                      audioOnly: true,
                      otherUserAvatar:
                      controller!
                          .singleChatProfileResponse!
                          .groupDetails!
                          .groupIconFile,
                    );
                  }
                });
              },
            ),
            commonHorizontalSpace(0.04),
            circleMessage(
              icon: AssetsImage.videoSvg,
              onclick: () {
                Navigator.pushNamed(
                  context,
                  participateMemberRoute,
                  arguments: {"chatId": int.parse(controller!.chatId)},
                ).then((value) {
                  if (value != null && value != false) {
                    final result = value as Map<String, dynamic>;

                    final List<int> groupUserIds = List<int>.from(result["ids"] ?? []);

                    final Map<int, GroupMember> idToMember =
                    Map<int, GroupMember>.fromEntries(
                      (result["member"] as List<GroupMember>).map(
                            (m) => MapEntry(m.id, m),
                      ),
                    );

                    final List<String> fullNames =
                    groupUserIds.map((id) {
                      final m = idToMember[id];
                      return "${m?.firstName ?? ""} ${m?.lastName ?? ""}".trim();
                    }).toList();
                    CallHelper.startCall(
                      context: context,
                      chatId: int.parse(controller!.chatId),
                      otherUserId: 0,
                      otherUserName:
                      fullNames.join(","),
                      chatGroupId:
                      controller!
                          .singleChatProfileResponse!
                          .groupDetails!
                          .id,
                      groupUserIds: groupUserIds,
                      // all members to call
                      audioOnly: false,
                      otherUserAvatar:
                      controller!
                          .singleChatProfileResponse!
                          .groupDetails!
                          .groupIconFile,
                    );
                  }
                });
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
                    "chatId": controller!.chatId.toString(),
                    "edit": controller!.singleChatProfileResponse!.reminder,
                  },
                ).then((value) {
                  controller!.chatProfileResponse();
                });
              },
            ),
          ],
        ),

        commonVerticalSpace(0.02),
        CommonBoxShadowWidget(
          cMargin: EdgeInsets.only(left: 10, right: 10),
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).colorScheme.primaryContainer,
          child: Column(
            children: [
              infoDisplayColumn(
                icon: Icons.photo_library_outlined,
                label: "Media,Links & Docs",
                onclick: () {
                  Navigator.pushNamed(
                    context,
                    mediaPageRoute,
                    arguments: {"chatId": controller!.chatId.toString()},
                  );
                },
              ),
              Divider(),
              infoDisplayColumn(
                icon: Icons.bookmark_border_outlined,
                label: "Mark Messages",
                onclick: () {
                  Navigator.pushNamed(
                    context,
                    starListRoute,
                    arguments: {
                      "chatId": int.parse(controller!.chatId.toString()),
                      "groupMember": true,
                    },
                  );
                },
              ),
            ],
          ),
        ),
        commonVerticalSpace(0.02),
        CommonBoxShadowWidget(
          cMargin: EdgeInsets.only(left: 10, right: 10),
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).colorScheme.primaryContainer,
          child: Column(
            children: [
              infoRow(
                icon: AssetsImage.muteSvg,
                label: "Mute Notifications",
                value:
                    controller!
                        .singleChatProfileResponse
                        ?.chatUserPreference
                        .isMuted ??
                    false,
                onclick: () {
                  controller!.setMuteChat(controller!.chatId);
                },
                onValue: () {
                  controller!.setMuteChat(controller!.chatId);
                },
              ),
              Divider(),
              infoRow(
                icon: AssetsImage.starSvg,
                label: "Add to favourites",
                value:
                    controller!
                        .singleChatProfileResponse!
                        .chatUserPreference
                        .starred,
                onclick: () {
                  controller!.setFavouriteGroupChat(
                    controller!.chatId,
                    controller!.singleChatProfileResponse?.groupDetails?.id
                            .toString() ??
                        "",
                  );
                },
                onValue: () {
                  controller!.setFavouriteGroupChat(
                    controller!.chatId,
                    controller!.singleChatProfileResponse?.groupDetails?.id
                            .toString() ??
                        "",
                  );
                },
              ),
              Divider(),
              infoRow(
                icon: AssetsImage.timeStampSVG,
                label: "Timestamp",
                value:
                    controller!.singleChatProfileResponse!.isTimestampAllowed,
                onclick: () {
                  controller!.setTimeStampEvent();
                },
                onValue: () {
                  controller!.setTimeStampEvent();
                },
              ),
              // Divider(),
              // infoRow(
              //   icon: Icons.block_flipped,
              //   label: "Block",
              //   onValue: () {
              //     controller!.setBlockChat(controller!.chatId);
              //   },
              //   value:
              //       controller!
              //           .singleChatProfileResponse!
              //           .chatUserPreference
              //           .is_blocked,
              //   onclick: () {
              //     controller!.setBlockChat(controller!.chatId);
              //   },
              // ),
            ],
          ),
        ),
        commonVerticalSpace(0.02),
        CommonBoxShadowWidget(
          cPadding: EdgeInsets.zero,
          cMargin: EdgeInsets.only(left: 10, right: 10, top: 0),
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).colorScheme.primaryContainer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 5, top: 10),
                child: AppText(
                  text:
                      "${controller!.singleChatProfileResponse!.groupMembers!.length} Members ",
                  style: AppTextStyle.medium,
                  textSize: 14.0,

                  lineHeight: 1.5,
                  maxlines: 1,
                ),
              ),

              ListView.separated(
                separatorBuilder: (context, index) {
                  if (index <
                      controller!
                              .singleChatProfileResponse!
                              .groupMembers!
                              .length -
                          1) {
                    return Padding(
                      padding: EdgeInsets.only(left: 15, right: 15),
                      child: Divider(
                        // color: Color(0xffE0E0E0)
                      ),
                    );
                  } else {
                    return SizedBox(height: 15);
                  }
                },
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: NeverScrollableScrollPhysics(),
                itemCount:
                    controller!.singleChatProfileResponse!.groupMembers!.isEmpty
                        ? 0
                        : 5,
                // ✅ Always exactly 5 items
                // Number of items to display in the list.
                // Builds each item in the list dynamically based on the index.
                itemBuilder: (BuildContext context, int index) {
                  if (index <
                      controller!
                          .singleChatProfileResponse!
                          .groupMembers!
                          .length) {
                    return Padding(
                      padding: const EdgeInsets.only(
                        left: 10,
                        right: 10,
                        top: 10,
                      ),
                      child: ListTile(
                        onTap: () {
                          if (PrefUtils().getUserModel()!.profile!.id !=
                              controller!
                                  .singleChatProfileResponse!
                                  .groupMembers![index]
                                  .id) {
                            Navigator.pushNamed(
                              context,
                              conversationRoute,
                              arguments: {
                                "chatModel": ChatModel(
                                  id:
                                      controller!
                                          .singleChatProfileResponse!
                                          .groupMembers![index]
                                          .id,

                                  firstName:
                                      controller!
                                          .singleChatProfileResponse!
                                          .groupMembers![index]
                                          .firstName,
                                  lastName:
                                      controller!
                                          .singleChatProfileResponse!
                                          .groupMembers![index]
                                          .lastName,
                                  email: "",
                                  phone: "",
                                  countryCode: "",
                                  deviceName: "",
                                  deviceType: "",
                                  deviceToken: "",
                                  address: "",

                                  imageFile: ImageFile(
                                    id: 0,
                                    fileName: "",
                                    fileUrl:
                                        controller!
                                            .singleChatProfileResponse!
                                            .groupMembers![index]
                                            .image ??
                                        "",
                                  ),
                                ),
                                "chatId":
                                    controller!
                                        .singleChatProfileResponse!
                                        .groupMembers![index]
                                        .chatId,
                                "chatGroupId": null,
                                "isOnline": false,
                                "block": false,
                                "isGroup": true,
                              },
                            );
                          }
                        },
                        minVerticalPadding: 0,
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 60,
                          height: 60,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AvatarColorGenerator.getColor(
                              controller!
                                  .singleChatProfileResponse!
                                  .groupMembers![index]
                                  .firstName,
                            ),
                          ),
                          child: NetworkImageWidget(
                            textSize: 25.0,
                            imageUrl:
                                controller!
                                    .singleChatProfileResponse!
                                    .groupMembers![index]
                                    .image ??
                                "",
                            firstName:
                                controller!
                                    .singleChatProfileResponse!
                                    .groupMembers![index]
                                    .firstName,
                            lastName:
                                controller!
                                    .singleChatProfileResponse!
                                    .groupMembers![index]
                                    .lastName,
                            fit: BoxFit.cover,
                          ),
                        ),

                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text:
                                  "${controller!.singleChatProfileResponse!.groupMembers![index].firstName} ${controller!.singleChatProfileResponse!.groupMembers![index].lastName}",
                              style: AppTextStyle.medium,
                              textSize: 14.0,

                              lineHeight: 1.5,
                              maxlines: 1,
                            ),
                            controller!
                                        .singleChatProfileResponse!
                                        .groupMembers![index]
                                        .isAdmin ==
                                    0
                                ? PrefUtils().getUserModel()!.profile!.id ==
                                        controller!
                                            .singleChatProfileResponse!
                                            .groupMembers![index]
                                            .id
                                    ? AppText(
                                      text: "You",
                                      style: AppTextStyle.medium,
                                      textSize: 14.0,

                                      lineHeight: 1.5,
                                      maxlines: 1,
                                    )
                                    : SizedBox()
                                : AppText(
                                  text: "Admin",
                                  style: AppTextStyle.title,
                                  textSize: 14.0,
                                  color: AppColors.greenColor,
                                  lineHeight: 1.5,
                                  maxlines: 1,
                                ),
                          ],
                        ),

                        trailing: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(Icons.arrow_forward_ios, size: 18),
                        ),
                      ),
                    );
                  }
                  return null;
                },
              ),

              controller!.singleChatProfileResponse!.groupMembers!.isNotEmpty &&
                      controller!
                              .singleChatProfileResponse!
                              .groupMembers!
                              .length >
                          6
                  ? GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        groupMemberListRoutePage,
                        arguments: {
                          "groupMemberList":
                              controller!
                                  .singleChatProfileResponse!
                                  .groupMembers,
                          "chatId": controller!.chatId,
                          "otherUserId": controller!.otherUserId,
                        },
                      );
                    },
                    child: CommonBoxShadowWidget(
                      cPadding: EdgeInsets.only(
                        left: 15,
                        right: 10,
                        bottom: 10,
                        top: 20,
                      ),
                      cMargin: EdgeInsets.only(left: 10, right: 10, bottom: 10),

                      color:
                          Theme.of(
                            navigatorGlobalKey.currentState!.context,
                          ).colorScheme.primaryContainer,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(text: "See all", maxlines: 1, textSize: 15.0),
                          Icon(
                            Icons.arrow_forward_ios,
                            color:
                                Theme.of(
                                  navigatorGlobalKey.currentState!.context,
                                ).iconTheme.color,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  )
                  : SizedBox(),
            ],
          ),
        ),

        commonVerticalSpace(0.02),

        commonVerticalSpace(0.03),
        GestureDetector(
          onTap: () {
            DialogUtils.showMyDialog(
              onCancelTap: () {
                Navigator.pop(navigatorGlobalKey.currentState!.context);
              },
              onDoneTap: () {
                controller!.leaveGroup(
                  controller!.singleChatProfileResponse?.groupDetails?.id
                          .toString() ??
                      "",
                );
              },
              title: exitGroupChatTitle,
              subTitle: exitGroupChatSubtitle,
              submitButtonName: "Allow",
              cancelButtonName: "Don’t Allow",
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CommonSvgPictureWidget(
                image: AssetsImage.logoutIcon,
                color: AppColors.redColor,
                height: 20,
                width: 20,
              ),

              commonHorizontalSpace(0.02),
              AppText(
                text: "Exit Group",
                style: AppTextStyle.medium,
                textSize: 16.0,
                color: AppColors.redColor,
                lineHeight: 1.5,
              ),
            ],
          ),
        ),
        commonVerticalSpace(0.05),
      ],
    );
  }

  Widget infoRow({
    required String icon,
    required String label,
    required bool value,
    required VoidCallback onclick,
    required VoidCallback onValue,
  }) {
    return InkWell(
      onTap: onclick,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Transform.scale(
                scale: 0.9,
                child: CommonSvgPictureWidget(
                  width: 25,
                  height: 25,
                  image: icon,
                  color:
                      Theme.of(
                        navigatorGlobalKey.currentState!.context,
                      ).iconTheme.color!,
                ),
              ),

              commonHorizontalSpace(0.04),

              AppText(text: label, maxlines: 1, textSize: 15.0),
            ],
          ),
          SizedBox(
            width: 30,
            height: 28,
            child: Transform.scale(
              scale: 0.75,

              child: AnimatedSwitcher(
                duration: Duration(microseconds: 500),
                child: Switch(
                  padding: EdgeInsets.zero,
                  // key: ValueKey<bool>(provider.themeValue),
                  // A key to trigger animation on state change
                  value: value,
                  onChanged: (value) {
                    onValue();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget infoDisplayRow({
    required IconData icon,
    required String label,

    required VoidCallback onclick,
  }) {
    return InkWell(
      onTap: onclick,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: AppText(text: label, textSize: 15.0, lineHeight: 1.5),
          ),
          Icon(
            icon,
            color:
                Theme.of(
                  navigatorGlobalKey.currentState!.context,
                ).iconTheme.color,
          ),
        ],
      ),
    );
  }

  Widget infoDisplayColumn({
    required IconData icon,
    required String label,

    required VoidCallback onclick,
  }) {
    return InkWell(
      onTap: onclick,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).iconTheme.color,
              ),
              SizedBox(width: 8), // Use SizedBox for common spacing
              AppText(text: label, maxlines: 1, textSize: 15.0),
            ],
          ),
          Icon(
            Icons.arrow_forward_ios,
            color:
                Theme.of(
                  navigatorGlobalKey.currentState!.context,
                ).iconTheme.color,
            size: 18,
          ),
        ],
      ),
    );
  }

  Widget circleMessage({required String icon, required VoidCallback onclick}) {
    return GestureDetector(
      onTap: onclick,
      child: CircleAvatar(
        backgroundColor:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).colorScheme.primaryContainer,
        radius: 24,
        child: CommonSvgPictureWidget(
          image: icon,
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).iconTheme.color!,
          height: 25,
          width: 25,
        ),
      ),

      // Container(
      //   width: 50,
      //   height: 45,
      //   clipBehavior: Clip.antiAliasWithSaveLayer,
      //   decoration: BoxDecoration(
      //     shape: BoxShape.circle,
      //     color:
      //         Theme.of(
      //           navigatorGlobalKey.currentState!.context,
      //         ).colorScheme.primaryContainer,
      //
      //     border: Border.all(color: AppColors.gray600Color.withAlpha(100)),
      //   ),
      //   child: CommonSvgPictureWidget(
      //     image: icon,
      //     color: Theme.of(navigatorGlobalKey.currentState!.context).iconTheme.color!,
      //     height: 10,
      //     width: 10,
      //   ),
      // ),
    );
  }
}
