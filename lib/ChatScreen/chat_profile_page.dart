import '../../commonWidget/common_svg_picture_widget.dart';

import '../AppUtils/app_export_file.dart';
import '../AppUtils/app_string.dart';
import '../VideoCallScreen/call_helper.dart';
import '../helper/avatar_color_generator.dart';
import 'Controller/chat_profile_controller.dart';
import 'group_chat_item.dart';
import 'group_chat_profile_page.dart';

class ChatProfilePage extends StatelessWidget {
  const ChatProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Handles hardware back button (Flutter 3.12+)
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        // Pass data on back (hardware or app bar)
        Navigator.pop(context, false);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          // 56.0 standard height
          child: Consumer<ChatProfileController>(
            builder: (context, controller, child) {
              if (controller.singleChatProfileModel == null &&
                  controller.singleChatProfileResponse == null) {
                return const SizedBox.shrink();
              }

              if (controller.singleChatProfileResponse?.groupDetails != null) {
                return customAppBar(title: "Group Info");
              }

              return customAppBar(title: "Contact Info");
            },
          ),
        ),

        body: Padding(
          padding: EdgeInsets.only(left: 10, right: 10),
          child: SingleChildScrollView(
            child: Consumer<ChatProfileController>(
              builder:
                  (context, controller, child) =>
                      controller.singleChatProfileModel == null &&
                              controller.singleChatProfileResponse == null
                          ? SizedBox()
                          : controller
                                  .singleChatProfileResponse!
                                  .groupDetails !=
                              null
                          ? GroupChatProfilePage(controller: controller)
                          : Column(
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
                                        color:
                                            Theme.of(
                                              navigatorGlobalKey
                                                  .currentState!
                                                  .context,
                                            ).colorScheme.surfaceContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color:
                                              controller
                                                          .singleChatProfileModel!
                                                          .imageFile !=
                                                      null
                                                  ? null
                                                  : AvatarColorGenerator.getColor(
                                                    controller
                                                        .singleChatProfileModel!
                                                        .firstName,
                                                  ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: ClipOval(
                                          child: SizedBox(
                                            height: 100,
                                            width: 100,
                                            child: NetworkImageWidget(
                                              firstName:
                                                  controller
                                                      .singleChatProfileModel!
                                                      .firstName,
                                              lastName:
                                                  controller
                                                      .singleChatProfileModel!
                                                      .lastName,
                                              imageUrl:
                                                  controller
                                                      .singleChatProfileModel!
                                                      .imageFile
                                                      ?.fileUrl ??
                                                  "",
                                              fit: BoxFit.cover,
                                              textSize: 70.0,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              commonVerticalSpace(0.025),

                              Center(
                                child: AppText(
                                  text:
                                      "${controller.singleChatProfileModel!.firstName} ${controller.singleChatProfileModel!.lastName}",
                                  textSize: 18.0,
                                  style: AppTextStyle.title,
                                  textAlign: TextAlign.center,
                                  lineHeight: 1.2,
                                ),
                              ),

                              commonVerticalSpace(0.03),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  circleMessage(
                                    icon: AssetsImage.messageSvg,
                                    onclick: () {
                                      controller.isMessagePage
                                          ? Navigator.pushNamed(
                                            context,
                                            conversationRoute,

                                            arguments: {
                                              "chatModel": ChatModel(
                                                id:
                                                    controller
                                                        .singleChatProfileResponse!
                                                        .data!
                                                        .id,

                                                firstName:
                                                    controller
                                                        .singleChatProfileResponse!
                                                        .data!
                                                        .firstName,
                                                lastName:
                                                    controller
                                                        .singleChatProfileResponse!
                                                        .data!
                                                        .lastName,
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
                                                          .singleChatProfileResponse!
                                                          .data!
                                                          .imageFile
                                                          ?.id ??
                                                      0,
                                                  fileName:
                                                      controller
                                                          .singleChatProfileResponse!
                                                          .data!
                                                          .imageFile
                                                          ?.fileName ??
                                                      "",
                                                  fileUrl:
                                                      controller
                                                          .singleChatProfileResponse!
                                                          .data!
                                                          .imageFile
                                                          ?.fileUrl ??
                                                      "",
                                                ),
                                              ),
                                              "chatId": int.parse(
                                                controller.chatId,
                                              ),
                                              "chatGroupId": null,
                                              "isOnline": "online",

                                              "block":
                                                  controller
                                                      .singleChatProfileResponse
                                                      ?.chatUserPreference
                                                      .is_blocked ??
                                                  false,
                                              "groupImage": "",
                                              "isGroup": false,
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
                                      CallHelper.startCall(
                                        context: context,
                                        chatId: int.parse(controller.chatId),
                                        otherUserId:
                                            controller
                                                .singleChatProfileResponse!
                                                .data!
                                                .id,
                                        otherUserName:
                                            "${controller.singleChatProfileModel!.firstName} ${controller.singleChatProfileModel!.lastName}",
                                        audioOnly: true,
                                        otherUserAvatar:
                                            controller
                                                .singleChatProfileResponse!
                                                .data!
                                                .imageFile
                                                ?.fileUrl ??
                                            "",
                                      );
                                    },
                                  ),
                                  commonHorizontalSpace(0.04),
                                  circleMessage(
                                    icon: AssetsImage.videoSvg,
                                    onclick: () {
                                      CallHelper.startCall(
                                        context: context,
                                        chatId: int.parse(controller.chatId),
                                        otherUserId:
                                        controller
                                            .singleChatProfileResponse!
                                            .data!
                                            .id,
                                        otherUserName:
                                        "${controller.singleChatProfileModel!.firstName} ${controller.singleChatProfileModel!.lastName}",
                                        audioOnly: false,
                                        otherUserAvatar:
                                        controller
                                            .singleChatProfileResponse!
                                            .data!
                                            .imageFile
                                            ?.fileUrl ??
                                            "",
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
                                          "chatId":
                                              controller.chatId.toString(),
                                          "edit":
                                              controller
                                                  .singleChatProfileResponse!
                                                  .reminder,
                                        },
                                      ).then((Value) {
                                        controller.chatProfileResponse();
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
                                    infoDisplayRow(
                                      icon: AssetsImage.copyMessageSVG,
                                      label:
                                          "${controller.singleChatProfileModel!.firstName} ${controller.singleChatProfileModel!.lastName}",

                                      onclick: () async {
                                        copyToClipboard(
                                          context: context,
                                          text:
                                              "${controller.singleChatProfileModel!.firstName} ${controller.singleChatProfileModel!.lastName}",
                                          message: 'Name copied!',
                                        );
                                      },
                                    ),

                                    controller.singleChatProfileModel?.phone ==
                                            null
                                        ? SizedBox()
                                        : Divider(),
                                    controller.singleChatProfileModel?.phone ==
                                            null
                                        ? SizedBox()
                                        : infoDisplayRow(
                                          icon: AssetsImage.copyMessageSVG,
                                          label:
                                              "${controller.singleChatProfileModel?.countryCode ?? "N/A"} ${controller.singleChatProfileModel?.phone ?? ""}",

                                          onclick: () async {
                                            copyToClipboard(
                                              context: context,
                                              text:
                                                  "${controller.singleChatProfileModel?.countryCode ?? "N/A"} ${controller.singleChatProfileModel?.phone ?? ""}",
                                              message: 'Phone Number copied!',
                                            );
                                          },
                                        ),
                                    controller
                                                    .singleChatProfileModel!
                                                    .address ==
                                                null ||
                                            controller
                                                    .singleChatProfileModel!
                                                    .address ==
                                                ""
                                        ? SizedBox()
                                        : Divider(),
                                    controller
                                                    .singleChatProfileModel!
                                                    .address ==
                                                null ||
                                            controller
                                                    .singleChatProfileModel!
                                                    .address ==
                                                ""
                                        ? SizedBox()
                                        : infoDisplayRow(
                                          icon: AssetsImage.copyMessageSVG,
                                          label:
                                              "${controller.singleChatProfileModel!.address}",

                                          onclick: () async {
                                            copyToClipboard(
                                              context: context,
                                              text:
                                                  "${controller.singleChatProfileModel!.firstName} ${controller.singleChatProfileModel!.lastName}",
                                              message: 'Address copied!',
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
                                    infoDisplayColumn(
                                      icon: Icons.photo_library_outlined,
                                      label: "Media,Links & Docs",
                                      onclick: () {
                                        Navigator.pushNamed(
                                          context,
                                          mediaPageRoute,
                                          arguments: {
                                            "chatId": controller.chatId,
                                          },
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
                                            "chatId": int.parse(
                                              controller.chatId.toString(),
                                            ),
                                            "groupMember": false,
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
                                          controller
                                              .singleChatProfileResponse!
                                              .chatUserPreference
                                              .isMuted,
                                      onclick: () {},
                                      onValue: () {
                                        controller.setMuteChat(
                                          controller.chatId,
                                        );
                                      },
                                    ),
                                    Divider(),
                                    infoRow(
                                      icon: AssetsImage.starSvg,
                                      label: "Add to favourites",
                                      value:
                                          controller
                                              .singleChatProfileResponse!
                                              .chatUserPreference
                                              .starred,
                                      onclick: () {},
                                      onValue: () {
                                        controller.setFavouriteChat(
                                          controller.chatId,
                                        );
                                      },
                                    ),
                                    Divider(),
                                    infoRow(
                                      icon: AssetsImage.timeStampSVG,
                                      label: "Timestamp",
                                      value:
                                          controller
                                              .singleChatProfileResponse!
                                              .isTimestampAllowed,
                                      onclick: () {},
                                      onValue: () {
                                        controller.setTimeStampEvent();
                                      },
                                    ),
                                    Divider(),
                                    infoRow(
                                      icon: AssetsImage.blockSvg,
                                      label: "Block",
                                      onValue: () {
                                        DialogUtils.showMyDialog(
                                          onCancelTap: () {
                                            Navigator.pop(
                                              navigatorGlobalKey
                                                  .currentState!
                                                  .context,
                                            );
                                          },
                                          onDoneTap: () {
                                            controller.setBlockChat(
                                              controller.chatId,
                                            );
                                          },
                                          title:
                                              controller
                                                          .singleChatProfileResponse!
                                                          .groupDetails !=
                                                      null
                                                  ? controller
                                                              .singleChatProfileResponse!
                                                              .chatUserPreference
                                                              .is_blocked ==
                                                          true
                                                      ? unBlockGroupChatTitle
                                                      : "$blockGroupChatTitle"
                                                          "'${controller.singleChatProfileResponse!.groupDetails!.name}?'"
                                                  : controller
                                                          .singleChatProfileResponse!
                                                          .chatUserPreference
                                                          .is_blocked ==
                                                      true
                                                  ? unBlockSingleChatTitle
                                                  : blockSingleChatTitle,
                                          subTitle:
                                              controller
                                                          .singleChatProfileResponse!
                                                          .groupDetails !=
                                                      null
                                                  ? blockGroupChatSubtitle
                                                  :
                                              controller
                                                  .singleChatProfileResponse!
                                                  .chatUserPreference
                                                  .is_blocked  == true?unBlockSingleChatSubtitle:
                                              blockSingleChatSubtitle,

                                          submitButtonName: "Allow",
                                          cancelButtonName: "Don’t Allow",
                                        );
                                      },
                                      value:
                                          controller
                                              .singleChatProfileResponse!
                                              .chatUserPreference
                                              .is_blocked,
                                      onclick: () {
                                        DialogUtils.showMyDialog(
                                          onCancelTap: () {
                                            Navigator.pop(
                                              navigatorGlobalKey
                                                  .currentState!
                                                  .context,
                                            );
                                          },
                                          onDoneTap: () {
                                            controller.setBlockChat(
                                              controller.chatId,
                                            );
                                          },
                                          title:
                                              controller
                                                          .singleChatProfileResponse!
                                                          .groupDetails !=
                                                      null
                                                  ? controller
                                                              .singleChatProfileResponse!
                                                              .chatUserPreference
                                                              .is_blocked ==
                                                          true
                                                      ? unBlockGroupChatTitle
                                                      : "$blockGroupChatTitle"
                                                          "'${controller.singleChatProfileResponse!.groupDetails!.name}?'"
                                                  : controller
                                                          .singleChatProfileResponse!
                                                          .chatUserPreference
                                                          .is_blocked ==
                                                      true
                                                  ? unBlockSingleChatTitle
                                                  : blockSingleChatTitle,
                                          subTitle:
                                              controller
                                                          .singleChatProfileResponse!
                                                          .groupDetails !=
                                                      null
                                                  ? blockGroupChatSubtitle
                                                  :

                                              controller
                                                  .singleChatProfileResponse!
                                                  .chatUserPreference
                                                  .is_blocked  == true?unBlockSingleChatSubtitle:
                                              blockSingleChatSubtitle,


                                          submitButtonName: "Allow",
                                          cancelButtonName: "Don’t Allow",
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              commonVerticalSpace(0.02),

                              CommonBoxShadowWidget(
                                cPadding: EdgeInsets.only(
                                  left: 10,
                                  right: 10,
                                  top: 0,
                                ),
                                cMargin: EdgeInsets.zero,
                                color:
                                    Theme.of(
                                      navigatorGlobalKey.currentState!.context,
                                    ).colorScheme.primaryContainer,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CommonBoxShadowWidget(
                                      cMargin: EdgeInsets.zero,

                                      color:
                                          Theme.of(
                                            navigatorGlobalKey
                                                .currentState!
                                                .context,
                                          ).colorScheme.primaryContainer,
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: AppText(
                                          text:
                                              "Common in ${controller.singleChatProfileResponse!.groups.length} groups ",
                                          style: AppTextStyle.medium,
                                          textSize: 14.0,

                                          lineHeight: 1.5,
                                          maxlines: 1,
                                        ),
                                      ),
                                    ),

                                    ListView.separated(
                                      separatorBuilder: (context, index) {
                                        if (index <
                                            controller
                                                    .singleChatProfileResponse!
                                                    .groups
                                                    .length -
                                                1) {
                                          return Padding(
                                            padding: EdgeInsets.only(
                                              left: 15,
                                              right: 15,
                                            ),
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
                                          controller
                                                  .singleChatProfileResponse!
                                                  .groups
                                                  .isEmpty
                                              ? 0
                                              : 5,
                                      // ✅ Always exactly 5 items
                                      // Number of items to display in the list.
                                      // Builds each item in the list dynamically based on the index.
                                      itemBuilder: (
                                        BuildContext context,
                                        int index,
                                      ) {
                                        if (index <
                                            controller
                                                .singleChatProfileResponse!
                                                .groups
                                                .length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              top: 10,
                                            ),
                                            child: ListTile(
                                              onTap: () {
                                                Navigator.pushNamed(
                                                  context,
                                                  conversationRoute,
                                                  arguments: {
                                                    "chatModel": ChatModel(
                                                      id:
                                                          controller
                                                              .singleChatProfileResponse!
                                                              .groups[index]
                                                              .id,

                                                      firstName:
                                                          controller
                                                              .singleChatProfileResponse!
                                                              .groups[index]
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
                                                        fileName:
                                                            controller
                                                                .singleChatProfileResponse!
                                                                .groups[index]
                                                                .groupIconFile
                                                                ?.fileName ??
                                                            "",
                                                        fileUrl:
                                                            controller
                                                                .singleChatProfileResponse!
                                                                .groups[index]
                                                                .groupIconFile
                                                                ?.fileUrl ??
                                                            "",
                                                      ),
                                                    ),
                                                    "chatId":
                                                        controller
                                                            .singleChatProfileResponse!
                                                            .groups[index]
                                                            .chat!
                                                            .id,
                                                    "chatGroupId":
                                                        controller
                                                            .singleChatProfileResponse!
                                                            .groups[index]
                                                            .chat!
                                                            .id,
                                                    "isOnline": false,
                                                    "block": false,
                                                    "isGroup": false,
                                                  },
                                                );
                                              },
                                              minVerticalPadding: 0,
                                              contentPadding: EdgeInsets.zero,
                                              leading: InkWell(
                                                onTap: () {
                                                  controller.isMessagePage
                                                      ? Navigator.pushNamed(
                                                        context,
                                                        chatProfileRoute,
                                                        arguments: {
                                                          "chatId":
                                                              controller
                                                                  .singleChatProfileResponse!
                                                                  .groups[index]
                                                                  .chat!
                                                                  .id
                                                                  .toString(),
                                                          "otherUserId":
                                                              controller
                                                                  .singleChatProfileResponse!
                                                                  .groups[index]
                                                                  .id
                                                                  .toString(),
                                                          "isMessagePage": true,
                                                        },
                                                      )
                                                      : Navigator.pop(context);
                                                },
                                                child: Container(
                                                  width: 60,
                                                  height: 60,
                                                  clipBehavior: Clip.antiAlias,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: AvatarColorGenerator.getColor(
                                                      controller
                                                          .singleChatProfileResponse!
                                                          .groups[index]
                                                          .name,
                                                    ),
                                                  ),
                                                  child: NetworkImageWidget(
                                                    textSize: 24.0,

                                                    imageUrl:
                                                        controller
                                                            .singleChatProfileResponse!
                                                            .groups[index]
                                                            .groupIconFile
                                                            ?.fileUrl ??
                                                        "",
                                                    firstName:
                                                        controller
                                                            .singleChatProfileResponse!
                                                            .groups[index]
                                                            .name,
                                                    lastName: getChatShort(
                                                      controller
                                                          .singleChatProfileResponse!
                                                          .groups[index]
                                                          .name,
                                                    ),
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),

                                              title: AppText(
                                                text:
                                                    "${controller.singleChatProfileResponse!.groups[index].name} ",
                                                style: AppTextStyle.medium,
                                                textSize: 14.0,

                                                lineHeight: 1.5,
                                                maxlines: 1,
                                              ),
                                              trailing: Padding(
                                                padding: const EdgeInsets.all(
                                                  8.0,
                                                ),
                                                child: Icon(
                                                  Icons.arrow_forward_ios,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                        return null;
                                      },
                                    ),

                                    controller
                                                .singleChatProfileResponse!
                                                .groups
                                                .isNotEmpty &&
                                            controller
                                                    .singleChatProfileResponse!
                                                    .groups
                                                    .length >
                                                6
                                        ? GestureDetector(
                                          onTap: () {
                                            Navigator.pushNamed(
                                              context,
                                              groupNameListRoute,
                                              arguments: {
                                                "groupMemberList":
                                                    controller
                                                        .singleChatProfileResponse!
                                                        .groups,
                                                "chatId": "",
                                                "otherUserId": "",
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
                                            cMargin: EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              bottom: 10,
                                            ),

                                            color:
                                                Theme.of(
                                                  navigatorGlobalKey
                                                      .currentState!
                                                      .context,
                                                ).colorScheme.primaryContainer,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                AppText(
                                                  text: "See all",
                                                  maxlines: 1,
                                                  textSize: 15.0,
                                                ),
                                                Icon(
                                                  Icons.arrow_forward_ios,
                                                  color:
                                                      Theme.of(
                                                        navigatorGlobalKey
                                                            .currentState!
                                                            .context,
                                                      ).iconTheme.color,
                                                  size: 18,
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                        : SizedBox.shrink(),
                                  ],
                                ),
                              ),

                              commonVerticalSpace(0.02),
                            ],
                          ),
            ),
          ),
        ),
      ),
    );
  }

  InkWell displayContainer(String image, String label, VoidCallback onclick) {
    return InkWell(
      onTap: onclick,
      child: Container(
        width: 80,

        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).colorScheme.primaryContainer,
          border: Border.all(color: Color(0xff414141).withAlpha(100)),

          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              image,
              width: 20,
              height: 20,
              fit: BoxFit.contain,
              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).iconTheme.color,
            ),
            commonVerticalSpace(0.009),
            AppText(text: label, textSize: 15.0),
          ],
        ),
      ),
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
    required String icon,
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
        radius: 25,
        backgroundColor:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).colorScheme.primaryContainer,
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
}
