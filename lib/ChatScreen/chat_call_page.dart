import 'package:idx_client_app/Model/call_history_response.dart';
import 'package:idx_client_app/VideoCallScreen/call_helper.dart';

import '../../AppUtils/app_style.dart';
import '../../helper/date_helper.dart';

import '../../ChatScreen/Controller/call_controller.dart';

import '../AppUtils/app_export_file.dart';
import '../CommonWidget/common_svg_picture_widget.dart';
import '../Model/ChatModel/single_chat_profile_response_model.dart';
import '../ShinnerLoader/notification_loading_item.dart';
import '../ShinnerLoader/shimmer_widget.dart';

class ChatCallPage extends StatelessWidget {
  const ChatCallPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // Call your refresh method here, for example:
        await context.read<CallController>().callHistory(false);
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
        child: Consumer<CallController>(
          builder: (context, controller, child) {
            if (controller.loading && !controller.hasMore) {
              return NotificationLoadingItem();
            } else if (controller.chatList.isEmpty) {
              return Center(
                child: AppText(
                  text: "No Record Found",
                  style: AppTextStyle.medium,
                  textSize: 20.0,
                ),
              );
            } else {
              return ListView.separated(
                itemCount:
                    controller.chatList.length + (controller.hasMore ? 1 : 0),

                controller: controller.scrollController,
                itemBuilder: (context, i) {
                  final totalCount =
                      controller.chatList.length + (controller.hasMore ? 1 : 0);
                  if (i >= totalCount) {
                    return const SizedBox.shrink();
                  }
                  if (i == controller.chatList.length && controller.hasMore) {
                    return ListTile(
                      horizontalTitleGap: 0,

                      contentPadding: EdgeInsets.zero,

                      leading: CircleAvatar(
                        radius: 50,
                        child: ShimmerWidget.circular(height: 120, width: 120),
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
                  final participants =
                      controller.chatList[i].participants ?? [];
                  final participantNames =
                      participants.isEmpty
                          ? "No Participants"
                          : participants
                              .map(
                                (e) =>
                                    "${e.firstName ?? ""} ${e.lastName ?? ""}"
                                        .trim(),
                              )
                              .where((name) => name.isNotEmpty)
                              .join(", ");
                  final chat = controller.chatList[i];

                  final DateTime? dateTime =
                      chat.endedAt ?? (chat.startedAt ?? chat.createdAt);

                  final formattedDate =
                      dateTime == null
                          ? "N/A"
                          : DateHelper.getDate24YYYMMDDHMMA(
                            dateTime.toUtc().toLocal(),
                          );
                  return Row(
                    spacing: 15,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.gray600Color.withOpacity(0.12),
                        ),
                        child: Center(
                          child: Transform.scale(
                            scale:
                                controller.chatList[i].callType == "audio"
                                    ? 1.2
                                    : 0.7,
                            child: SvgPicture.asset(
                              controller.chatList[i].callType == "audio"
                                  ? AssetsImage.audioSvg
                                  : AssetsImage.videoSvg,
                              width: 20,
                              height: 20,
                              color: Theme.of(context).iconTheme.color,
                            ),
                          ),
                        ),
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppText(
                                  text:
                                      controller.chatList[i].callType == "audio"
                                          ? "Audio"
                                          : "Video",
                                  style: AppTextStyle.medium,
                                  textSize: 16.0,
                                  color: AppColors.redColor,
                                  lineHeight: 1.5,
                                ),
                                AppText(
                                  text: formattedDate,
                                  style: AppTextStyle.regular,
                                  textSize: 12.0,
                                ),
                              ],
                            ),
                            commonVerticalSpace(0.004),
                            RichText(
                              text: TextSpan(
                                style: Theme.of(context).textTheme.labelMedium,
                                children: [
                                  TextSpan(
                                    text: 'Participants:',
                                    style: TextStyle(fontSize: 16.0),
                                  ),
                                  TextSpan(
                                    text: participantNames,
                                    style: TextStyle(
                                      color:
                                          Theme.of(
                                            context,
                                          ).textTheme.titleMedium!.color,
                                    ),
                                    recognizer:
                                        TapGestureRecognizer()..onTap = () {},
                                  ),
                                ],
                              ),
                            ),
                            commonVerticalSpace(0.004),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                formatDuration(
                                          controller.chatList[i].duration ?? 0,
                                        ) ==
                                        ""
                                    ? controller.chatList[i].status ==
                                            "no_answer"
                                        ? InkWell(
                                          onTap: () {
                                            openCallRoute(
                                              controller.chatList[i],
                                              context,
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.darkBlueColor
                                                  .withAlpha(200),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppStyle.borderRadiusButton,
                                                  ),
                                            ),
                                            child: AppText(
                                              text: "Call again",
                                              style: AppTextStyle.medium,
                                              textSize: 12.0,
                                              color: AppColors.whiteColor,
                                            ),
                                          ),
                                        )
                                        : SizedBox.shrink()
                                    : RichText(
                                      text: TextSpan(
                                        style:
                                            Theme.of(
                                              context,
                                            ).textTheme.labelMedium,
                                        children: [
                                          TextSpan(
                                            text: 'Duration:',
                                            style: TextStyle(fontSize: 14.0),
                                          ),
                                          TextSpan(
                                            text: formatDuration(
                                              controller.chatList[i].duration ??
                                                  0,
                                            ),
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              color:
                                                  Theme.of(context)
                                                      .textTheme
                                                      .titleMedium!
                                                      .color,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                controller.chatList[i].status == ""
                                    ? SizedBox.shrink()
                                    : Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: getColor(
                                          controller.chatList[i].status ?? "",
                                        ).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(
                                          AppStyle.borderRadiusButton,
                                        ),
                                      ),
                                      child: AppText(
                                        text: getStatus(
                                          controller.chatList[i].status ?? "",
                                        ),
                                        color: getColor(
                                          controller.chatList[i].status ?? "",
                                        ),
                                        style: AppTextStyle.medium,
                                        textSize: 12.0,
                                      ),
                                    ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
                separatorBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(left: 15, right: 15),
                    child: Divider(
                      indent: 50,
                      // color: Color(0xffE0E0E0)
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }


  void openCallRoute(CallHistoryModel chatList, BuildContext context) {
    final otherUsers =
    chatList.participants!
        .where((p) => p.userId != PrefUtils().getUserModel()!.profile!.id)
        .toList();
    final List<int> userIds = otherUsers.map((p) => p.userId).toList();
    final otherUser =
    chatList.participants!
        .where((p) => p.userId != PrefUtils().getUserModel()!.profile!.id)
        .toList();
    final names =
    otherUser.map((p) {
      final firstName = p.firstName?.trim() ?? '';
      final lastName = p.lastName?.trim() ?? '';

      if (firstName.isNotEmpty && lastName.isNotEmpty) {
        return '$firstName $lastName';
      } else if (firstName.isNotEmpty) {
        return firstName;
      } else if (lastName.isNotEmpty) {
        return lastName;
      } else {
        return 'User';
      }
    }).toList();

    if (chatList.callType == "audio") {
      chatList.isGroup??false?
      Navigator.pushNamed(
        context,
        participateMemberRoute,
        arguments: {"chatId": chatList.chatId},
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
            chatId: chatList.chatId ?? 0,
            otherUserId: 0,
            otherUserName:
            "${PrefUtils().getUserModel()?.profile?.firstName} ${PrefUtils().getUserModel()?.profile?.lastName} (Conference Call)",

            chatGroupId: chatList.chatGroupId??0,
            groupUserIds: groupUserIds,
            // all members to call
            audioOnly: false,
            otherUserAvatar: '',
          );
        }
      }):
      CallHelper.startCall(
        context: context,
        chatId: chatList.chatId ?? 0,
        otherUserId: otherUsers[0].userId,
        otherUserName: otherUsers[0].firstName ?? "N/A",
        otherUserAvatar: "",
        audioOnly: true,
      );
    } else {


      chatList.isGroup??false?
      Navigator.pushNamed(
        context,
        participateMemberRoute,
        arguments: {"chatId": chatList.chatId},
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
            chatId: chatList.chatId ?? 0,
            otherUserId: 0,
            otherUserName: fullNames.join(","),

            chatGroupId: chatList.chatGroupId??0,
            groupUserIds: groupUserIds,
            // all members to call
            audioOnly: false,
            otherUserAvatar: '',
          );
        }
      }):
      Navigator.pushNamed(
        context,
        participateMemberRoute,
        arguments: {"chatId": chatList.chatId},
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
            chatId: chatList.chatId ?? 0,
            otherUserId: 0,
            otherUserName: fullNames.join(","),

            chatGroupId: chatList.chatGroupId??0,
            groupUserIds: groupUserIds,
            // all members to call
            audioOnly: false,
            otherUserAvatar: '',
          );
        }
      });
    }
  }
}

String getStatus(String status) {
  switch (status) {
    case "ended":
      return "Ended";
    case "missed":
      return "Missed";
    case "declined":
      return "Declined";
    case "no_answer":
      return "No Answer";
    case "ongoing":
      return "Ongoing";
    case "cancelled":
      return "Cancelled";
    default:
      return status;
  }
}

String formatDuration(int seconds) {
  if (seconds <= 0) return '';

  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final remainingSeconds = seconds % 60;

  if (hours > 0) {
    return '${hours}h ${minutes}m';
  } else if (minutes > 0) {
    return '${minutes}m ${remainingSeconds}s';
  } else {
    return '${remainingSeconds}s';
  }
}

Color getColor(String status) {
  switch (status) {
    case "ended":
      return AppColors.gray600Color;
    case "missed":
      return AppColors.redColor;
    case "declined":
      return AppColors.redColor;
    case "no_answer":
      return AppColors.redColor;
    case "ongoing":
      return AppColors.greenColor;
    default:
      return AppColors.gray600Color;
  }
}
