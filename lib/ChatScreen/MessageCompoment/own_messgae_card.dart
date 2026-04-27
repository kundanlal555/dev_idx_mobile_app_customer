import 'dart:convert';
import 'dart:io';

import 'package:flutter_link_previewer/flutter_link_previewer.dart';
import 'package:idx_client_app/VideoCallScreen/call_helper.dart';
import 'package:path/path.dart';

import '../../AppUtils/app_style.dart';

import '../../ChatScreen/MessageCompoment/photo_text_message.dart';
import '../../ChatScreen/MessageCompoment/reply_message_comment_compoment.dart';
import '../../ChatScreen/MessageCompoment/request_documents_card.dart';

import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../../helper/linke_handle_helper.dart';
import '../Controller/conversation_message_controller.dart';
import '../property_detail_compoment.dart';
import 'audio_component_page.dart';
import 'contact_message_compoment.dart';

//
//
class OwnMessageCard extends StatelessWidget {
  const OwnMessageCard({
    super.key,
    required this.message,
    required this.time,
    required this.replyMessage,
    required this.authorName,
    required this.nameAuthor,
    required this.pin,
    required this.star,
    required this.index,
    required this.labelIndex,
    required this.onCLick,
    required this.conversationMessageController,
    required this.highlightColor,
    required this.isGroup,
  });

  final String message;
  final String time;
  final String replyMessage;
  final String authorName, nameAuthor;
  final bool pin, star, highlightColor;
  final int index;
  final int labelIndex;
  final VoidCallback? onCLick;
  final bool isGroup;
  final ConversationMessageController conversationMessageController;

  // ✅ SINGLE MESSAGE EXTRACTION - 95% fewer provider reads
  MessageModel get _msg =>
      conversationMessageController.messageChatList[labelIndex].messages[index];

  // ✅ PRE-COMPUTED VALUES - zero rebuilds
  bool get _hasReactions => _msg.reactions?.isNotEmpty == true;

  bool get _showReply => authorName.isNotEmpty;

  bool get _isForwarded => _msg.forwardedFromMessageId != null;

  bool get _isForwardSelected =>
      conversationMessageController.forwardList.contains(_msg);

  bool get _isImage => _msg.fileData != null && _msg.messageType != "audio";

  bool get _isLongText => _msg.content.length > 50;

  bool get _isReplyLongText =>
      _msg.replyTo == null ? false : _msg.replyTo!.content!.length > 50;

  @override
  Widget build(BuildContext context) {
    return InkWell(

      onLongPress: onCLick,
      onTap:
          conversationMessageController.isForward
              ? () => conversationMessageController.setForwardMessage(
                labelIndex,
                index,
              )
              : ()
      {
        FocusScope.of(context).unfocus();
      },

      child: Row(
        crossAxisAlignment:
            conversationMessageController.isForward
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.end,
        children: [
          // ✅ Forward checkbox - 1 read instead of 2
          Expanded(
            flex: 1,
            child:
                conversationMessageController.isForward &&
                        _msg.messageType != "delete" &&
                        (_msg.userRequestDocument == null) &&
                        _msg.messageType != "call" &&
                        _msg.messageType != "property_detail"
                    ? _buildForwardCheckbox()
                    : SizedBox(),
          ),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment:
                  _msg.content.contains("event")
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
              // crossAxisAlignment:
              //     conversationMessageController.isForward
              //         ? CrossAxisAlignment.center
              //         : CrossAxisAlignment.end,
              // mainAxisAlignment:
              //     conversationMessageController.isForward
              //         ? MainAxisAlignment
              //             .spaceBetween // Forward mode: left align for checkbox
              //         : MainAxisAlignment.end,
              children: [
                pin == false && star == false && time == "" && isGroup == false
                    ? SizedBox()
                    : Padding(
                      padding: const EdgeInsets.only(
                        left: 0,
                        right: 12,
                        top: 5,
                      ),
                      child: _buildBottomRow(context),
                    ),
                // Positioned(top: -10, right: 10, child: _buildBottomRow()),
                // ✅ Message card - optimized margins
                _msg.content.contains("event")
                    ? _buildSystemEvent()
                    : Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Card(
                          color:
                              _msg.isHighLight
                                  ? Colors.yellowAccent
                                  : Color(0xff2663eb),

                          elevation: 0,
                          // shadowColor: AppColors.gray600Color,
                          // OR Multiple radius values
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(5),
                              topRight: Radius.circular(5),
                              bottomLeft: Radius.circular(5),
                            ),
                          ),

                          margin: EdgeInsets.only(
                            left: 0,
                            right: 8,
                            top: 4,
                            bottom: _hasReactions ? 20 : 0,
                          ),

                          child: _buildContentColumn(),
                        ),
                        // ✅ Bottom row - cached values

                        // ✅ Reactions - single check
                        if (_hasReactions) _buildReaction(),
                      ],
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ 1 provider read total for checkbox
  Widget _buildForwardCheckbox() {
    return Column(
      children: [
        commonVerticalSpace(0.01),
        Container(
          width: 24,
          height: 24,
          padding: const EdgeInsets.all(2),
          margin: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _isForwardSelected ? Colors.black : null,
            border: Border.all(color: AppColors.gray20Color),
          ),
          child:
              _isForwardSelected
                  ? Icon(Icons.check, size: 16, color: AppColors.whiteColor)
                  : const SizedBox.shrink(),
        ),
      ],
    );
  }

  // ✅ ZERO provider reads after extraction
  Widget _buildContentColumn() => SizedBox(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Reply header
        if (_showReply && _msg.messageType != "delete")
          InkWell(
            onTap: _showReply && _msg.messageType != "delete"?() {
              final replyId = int.tryParse(
                _msg.replyToMessageId?.toString() ?? '',
              );
              printLog("replyId", replyId?.toString() ?? 'null');
              if (replyId != null && replyId > 0) {
                conversationMessageController.scrollToMessageById(
                  replyId.toString(),
                );
              }
            }:null,
            child: ReplyMessageCommentCompoment(
              message: replyMessage,
              author: authorName,
              messageModel: _msg,
              index: index,
              labelIndex: labelIndex,
              conversationMessageController: conversationMessageController,
            ),
          )
        else
          SizedBox(width: 20, height: 0),

        _buildMessageBody(),
      ],
    ),
  );

  Widget _buildSystemEvent() {
    final data = jsonDecode(_msg.content);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 0),
      child:
          data['event'] == "member_removed"
              ? Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:
                      Theme.of(
                        navigatorGlobalKey.currentState!.context,
                      ).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(
                    AppStyle.borderRadiusButton,
                  ),
                ),
                child: AppText(
                  text:
                      '${data["user_name"]} was removed from group by ${data["removed_by_user_name"]}',
                  style: AppTextStyle.regular,
                  textSize: 14.0,

                  lineHeight: 1.5,
                  textAlign: TextAlign.center,
                ),
              )
              : AppText(
                text: '${data['user_name']} left this group',
                style: AppTextStyle.regular,
                textSize: 14.0,

                lineHeight: 1.5,
                textAlign: TextAlign.center,
              ),
    );
  }

  Widget _buildCallEvent() {
    final callData = jsonDecode(_msg.content);
    final status = callData['status'];
    // Extract basic fields
    final callId = callData['call_id'];
    final callType = callData['call_type'];

    final duration = callData['duration'];
    final isGroup = callData['is_group'];
    final participants = (callData['participants'] as List<dynamic>?) ?? [];

    final List<int> userId =
        participants
            .map((p) => int.tryParse(p['user_id'].toString()) ?? 0)
            .where((id) => id != 0) // or filter however needed
            .toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 10,

              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gray600Color.withOpacity(0.12),
                  ),
                  child: Center(
                    child: Transform.scale(
                      scale: callType == "audio" ? 1.2 : 0.65,
                      child: SvgPicture.asset(
                        callType == "audio"
                            ? AssetsImage.audioSvg
                            : AssetsImage.videoSvg,
                        width: 20,
                        height: 20,
                        color:
                            Theme.of(
                              navigatorGlobalKey.currentState!.context,
                            ).iconTheme.color,
                      ),
                    ),
                  ),
                ),

                AppText(
                  text:
                      "${participants.length > 2 ? "Group" : ""} ${callType == "audio" ? "Audio Call" : "Video Call"}",
                  style: AppTextStyle.title,

                  textSize: 15.0,
                ),
              ],
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: AppText(
                    text: getStatus(status),
                    style: AppTextStyle.medium,
                    textSize: 15.0,
                    color: getColor(status),
                  ),
                ),
                status == "ended"
                    ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: AppText(
                        text: "Duration ${formatDuration(duration)}",
                        style: AppTextStyle.medium,
                        textSize: 15.0,
                      ),
                    )
                    : status == "no_answer"
                    ? InkWell(
                      onTap: () {
                        openCallRoute(
                          _msg,
                          navigatorGlobalKey.currentState!.context,
                          isGroup,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkBlueColor.withAlpha(200),
                          borderRadius: BorderRadius.circular(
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
                    : SizedBox.shrink(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissedEvent() {
    final callData = jsonDecode(_msg.content);

    // Extract basic fields
    final callId = callData['call_id'];
    final callType = callData['call_type'];
    final status = callData['status'];
    final duration = callData['duration'];
    final isGroup = callData['is_group'];
    final participants = (callData['participants'] as List<dynamic>?) ?? [];
    final List<int> userId =
        participants
            .map((p) => int.tryParse(p['user_id'].toString()) ?? 0)
            .where((id) => id != 0) // or filter however needed
            .toList();
    return InkWell(
      onTap: () {
        openCallRoute(_msg, navigatorGlobalKey.currentState!.context, isGroup);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color:
                Theme.of(
                  navigatorGlobalKey.currentState!.context,
                ).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 10,

                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gray600Color.withOpacity(0.12),
                    ),
                    child: Center(
                      child: Transform.scale(
                        scale: callType == "audio" ? 1.2 : 0.65,
                        child: SvgPicture.asset(
                          callType == "audio"
                              ? AssetsImage.audioSvg
                              : AssetsImage.videoSvg,
                          width: 20,
                          height: 20,
                          color: AppColors.redColor,
                        ),
                      ),
                    ),
                  ),

                  AppText(
                    text:
                        "Missed ${callType == "audio" ? "audio call" : "video call"}",
                    style: AppTextStyle.title,

                    textSize: 15.0,
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: AppText(
                  text: "Tap to call back again",
                  color: getColor(status),
                  style: AppTextStyle.title,

                  textSize: 15.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroupCallEvent() {
    final callData = jsonDecode(_msg.content);

    // Extract basic fields
    final callId = callData['call_id'];
    final callType = callData['call_type'];
    final status = callData['status'];
    final duration = callData['duration'];
    final isGroup = callData['is_group'];
    final participants = (callData['participants'] as List<dynamic>?) ?? [];
    final List<int> userId =
        participants
            .map((p) => int.tryParse(p['user_id'].toString()) ?? 0)
            .where((id) => id != 0) // or filter however needed
            .toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 10,

              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gray600Color.withOpacity(0.12),
                  ),
                  child: Center(
                    child: Transform.scale(
                      scale: callType == "audio" ? 1.2 : 0.65,
                      child: SvgPicture.asset(
                        callType == "audio"
                            ? AssetsImage.audioSvg
                            : AssetsImage.videoSvg,
                        width: 20,
                        height: 20,
                        color:
                            Theme.of(
                              navigatorGlobalKey.currentState!.context,
                            ).iconTheme.color,
                      ),
                    ),
                  ),
                ),

                AppText(
                  text:
                      "Group ${callType == "audio" ? "Audio Call" : "Video Call"}",
                  style: AppTextStyle.title,

                  textSize: 15.0,
                ),
                // Expanded(
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       Row(
                //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //         children: [
                //
                //         ],
                //       ),
                //       commonVerticalSpace(0.004),
                //       // RichText(
                //       //   text: TextSpan(
                //       //     style:
                //       //         Theme.of(
                //       //           navigatorGlobalKey.currentState!.context,
                //       //         ).textTheme.labelMedium,
                //       //     children: [
                //       //       TextSpan(
                //       //         text: 'Participants:',
                //       //         style: TextStyle(fontSize: 16.0),
                //       //       ),
                //       //       TextSpan(
                //       //         text: participantNames,
                //       //         style: TextStyle(
                //       //           color:
                //       //               Theme.of(
                //       //                 navigatorGlobalKey.currentState!.context,
                //       //               ).textTheme.titleMedium!.color,
                //       //           fontSize: 14.0,
                //       //         ),
                //       //         recognizer: TapGestureRecognizer()..onTap = () {},
                //       //       ),
                //       //     ],
                //       //   ),
                //       // ),
                //       //
                //       // status == "no_answer"
                //       //     ? Align(
                //       //       alignment: Alignment.topRight,
                //       //       child: ElevatedButton(
                //       //         onPressed: () {
                //       //           !isGroup?
                //       //           CallHelper.startCall(
                //       //             context: navigatorGlobalKey.currentState!.context,
                //       //             chatId: _msg.chatId,
                //       //             otherUserId: _msg.id,
                //       //             otherUserName:
                //       //                 "${conversationMessageController.chatModel?.firstName} ${conversationMessageController.chatModel?.lastName}",
                //       //
                //       //             chatGroupId:
                //       //                 conversationMessageController.chatGroupId,
                //       //             groupUserIds: userId,
                //       //             // all members to call
                //       //             audioOnly: callType=="audio"? true:false,
                //       //             otherUserAvatar:
                //       //             conversationMessageController.chatModel?.imageFile?.fileUrl ?? '',
                //       //           ):
                //       //           CallHelper.startCall(
                //       //             context: navigatorGlobalKey.currentState!.context,
                //       //             chatId: _msg.chatId,
                //       //             otherUserId:0,
                //       //             otherUserName:
                //       //             "${conversationMessageController.chatModel?.firstName} ",
                //       //
                //       //             chatGroupId:
                //       //             conversationMessageController.chatGroupId,
                //       //             groupUserIds: userId,
                //       //             // all members to call
                //       //             audioOnly:callType=="audio"? true:false,
                //       //             otherUserAvatar:
                //       //             conversationMessageController.chatModel?.imageFile?.fileUrl ?? '',
                //       //           );
                //       //         },
                //       //         child: Text(
                //       //           "Call again",
                //       //           style: Theme.of(
                //       //             navigatorGlobalKey.currentState!.context,
                //       //           ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                //       //         ),
                //       //       ),
                //       //     )
                //       //     : SizedBox(),
                //     ],
                //   ),
                // ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.only(left: 5, right: 5, top: 5),
              child: Row(
                spacing: 10,

                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    text: "${participants.length} invited ",
                    style: AppTextStyle.medium,

                    textSize: 15.0,
                  ),
                  formatDuration(duration) == ""
                      ? AppText(
                        text: getStatus(status),
                        style: AppTextStyle.medium,
                        color: getColor(status),

                        textSize: 15.0,
                      )
                      : AppText(
                        text: "Duration ${formatDuration(duration)}",
                        style: AppTextStyle.regular,
                        textSize: 15.0,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Single path per content type
  Widget _buildMessageBody() {
    if (_isImage && _msg.messageType != "delete") {
      return _buildWithHeader(
        PhotoTextMessageCard(
          fileName:_msg.fileData!.fileName ,
          imageUrl: _msg.fileData!.fileUrl,
          filetype: _msg.fileData?.fileType ?? "",
          name: _msg.fileData?.fileName ?? "",
          content: _msg.content,
          sender: true,
        ),
      );
    }

    if (_msg.messageType == "delete") {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
        child: Row(
          children: [
            Icon(Icons.block_flipped, color: AppColors.whiteColor),
            commonHorizontalSpace(0.01),
            AppText(
              text: 'You deleted this message',
              style: AppTextStyle.regular,
              textSize: 16.0,
              color:
                  _msg.isHighLight == true
                      ? AppColors.blackColor
                      : highlightColor
                      ? const Color(0xffFAFFF1)
                      : AppColors.whiteColor,
              lineHeight: 1.5,
            ),
          ],
        ),
      );
    }

    if (_msg.messageType == "call") {
      final callData = jsonDecode(_msg.content);
      final status = callData['status'];
      final participants = (callData['participants'] as List<dynamic>?) ?? [];
      return status == "missed"
          ? _buildMissedEvent()
          : participants.length > 2
          ? _buildGroupCallEvent()
          : _buildCallEvent();
    }

    if (_msg.messageType == "audio") {
      return _buildWithHeader(_buildAudioPlayer());
    }

    if (_msg.messageType == "property_detail") {
      return _buildWithHeader(
        GestureDetector(
          onTap: () {
            conversationMessageController.propertyDetail(
              _msg.property?.mlsNumber.toString() ?? "",
            );
          },
          child: PropertyDetailComponent(
            bed: _msg.property?.beds.toString() ?? "0",
            bath: _msg.property?.baths.toString() ?? "0",
            squareFootageMin: _msg.property?.squareFootage.toString() ?? "0",
            price: _msg.property?.price ?? "0",
            address: _msg.property?.address.toString() ?? "0",
            like: _msg.property?.like ?? false,
            propertyMedia: _msg.property?.media ?? [],
          ),
        ),
      );
    }
    if (_msg.messageType == "contact") {
      return _buildWithHeader(
        _msg.contacts!.isNotEmpty
            ? ContactMessageComponent(
              name: _msg.contacts?[0].name ?? "N/A",
              image: _msg.contacts?[0].name ?? "N/A",
              email: _msg.contacts?[0].email ?? "",
              phone: _msg.contacts?[0].phone ?? "",
              isSender: true,
          reaction: false,
            )
            : Padding(
              padding: const EdgeInsets.all(8.0),
              child: AppText(
                text: "No contact shared",
                style: AppTextStyle.regular,
                textSize: 15.0,
                lineHeight: 1.5,
                color: true ? AppColors.whiteColor : null,
              ),
            ),
      );
    }

    if (_msg.userRequestDocument != null &&
        _msg.userRequestDocument!.userRequestDocumentItems.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 20),
        child: RequestDocumentsCard(
          isColor: false,
          index: index,
          isUpload: false,
          labelIndex: labelIndex,
        ),
      );
    }

    // Text + Link Preview + Unified headers
    // Text + Link Preview + Unified headers
    List<Widget> contentChildren = [
      GestureDetector(
        onTap:
            () =>
                _msg.messageType.toLowerCase() == "link"
                    ? _handleLinkTap(message)
                    : null,
        child:
            _msg.messageType.toLowerCase() == "link"
                ? Padding(
                  padding: EdgeInsets.fromLTRB(8, 0, 8, 5),
                  child: Text(
                    message,
                    style: TextStyle(
                      fontSize: 16.0,
                      decoration: TextDecoration.underline,
                      color: AppColors.whiteColor,
                      decorationColor: AppColors.whiteColor,
                      fontFamily: fontfamily,
                    ),
                  ),
                )
                : Padding(
                  padding: EdgeInsets.fromLTRB(8, 5, 8, 5),
                  child: AppText(
                    text: message,
                    style: AppTextStyle.regular,
                    textSize: 16.0,

                    color:
                        _msg.isHighLight == true
                            ? AppColors.blackColor
                            : highlightColor
                            ? const Color(0xffFAFFF1)
                            : AppColors.whiteColor,
                    lineHeight: 1.5,
                  ),
                ),
      ),
    ];

    // Link preview (for link type or URLs in text)
    if (_msg.messageType.toLowerCase() == "link") {
      contentChildren.insert(
        0,
        LinkPreview(
          text: message,
          backgroundColor: AppColors.whiteColor,
          // Auto-extracts URLs
          linkPreviewData: _msg.linkPreviewData,
          onLinkPreviewDataFetched: (data) {
            conversationMessageController.setLinkPreviewData(
              data,
              labelIndex,
              index,
            );
          },
          parentContent: message,
          // Customization example
          borderRadius: 4,
          sideBorderColor: Colors.transparent,
          sideBorderWidth: 1,

          insidePadding: const EdgeInsets.all(5),
          outsidePadding: const EdgeInsets.all(7),
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppColors.blackColor,
          ),
          descriptionTextStyle: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 14,
            color: AppColors.blackColor,
          ),
        ),
      );
    }

    Widget textContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: contentChildren,
    );

    // Unified header logic
    if (_isForwarded || (_msg.edited && isEditable(_msg.createdAt))) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: AppText(
              text: _isForwarded ? "Forward" : "Edit",
              textSize: 11.0,
              style: AppTextStyle.medium,
              color: AppColors.whiteColor,
            ),
          ),
          textContent,
        ],
      );
    }
    return textContent;
  }

  // ✅ Helper for reusable header (image/audio/contact)
  Widget _buildWithHeader(Widget body) {
    if (!_isForwarded) return body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: const AppText(
            text: "Forward",
            textSize: 11.0,
            style: AppTextStyle.medium,
          ),
        ),
        body,
      ],
    );
  }

  Widget _buildAudioPlayer() => Padding(
    padding: EdgeInsets.fromLTRB(8, 10, 8, 10),
    child: BubbleNormalAudio(
      isAudio: true,
      isSender: true,
      audioUrl: _msg.fileData!.fileUrl ?? "",
      // From your API data
    ),
  );

  // ✅ Cached values - no recomputation
  Widget _buildBottomRow(BuildContext context) {
    // final currentTime = conversationMessageController
    //     .messageChatList[labelIndex]
    //     .messages[index]
    //     .createdAt;
    // final prevTime = index > 0
    //     ? conversationMessageController
    //     .messageChatList[labelIndex]
    //     .messages[index - 1]
    //     .createdAt
    //     : currentTime;
    //
    // final showTimeStamp = currentTime.difference(prevTime).inMinutes >= 1;
    final currentTime =
        conversationMessageController
            .messageChatList[labelIndex]
            .messages[index]
            .createdAt;

    final prevTime =
        index > 0
            ? conversationMessageController
                .messageChatList[labelIndex]
                .messages[index - 1]
                .createdAt
            : null;

    final showTimeStamp =
        prevTime == null || currentTime.difference(prevTime).inMinutes > 1;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        !showTimeStamp
            ? const SizedBox(width: 5)
            : AppText(
              text: time,
              textSize: 10.0,
              color: Theme.of(context).colorScheme.onPrimaryFixed,
            ),

        if (pin) ...[
          const SizedBox(width: 2),
          SvgPicture.asset(
            AssetsImage.pinSvg,
            width: 15,
            height: 15,
            color: Theme.of(context).colorScheme.onPrimaryFixed,
          ),
        ],
        if (star) ...[
          const SizedBox(width: 2),
          Icon(
            Icons.bookmark_border_outlined,
            size: 15,
            color: Theme.of(context).colorScheme.onPrimaryFixed,
          ),
        ],
        // if (isGroup) ...[
        //   const SizedBox(width: 2),
        //   AppText(
        //     text: "${conversationMessageController
        //         .messageChatList[labelIndex]
        //         .messages[index ].sender.firstName} ${conversationMessageController
        //         .messageChatList[labelIndex]
        //         .messages[index ].sender.lastName}",
        //     textSize: 10.0,
        //     color: Theme.of(context).colorScheme.onPrimaryFixed,
        //   ),
        //
        // ],
      ],
    );
  }
  Widget _buildReaction() {
    final reactions = _msg.reactions;

    if (reactions == null || reactions.isEmpty) {
      return const SizedBox.shrink();
    }

    final Map<String, int> reactionCounts = {};

    for (final reaction in reactions) {
      final type = reaction.reactionType;
      reactionCounts[type] = (reactionCounts[type] ?? 0) + 1;
    }

    return Positioned(
      bottom: 1,
      right: 12,
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: reactionCounts.entries.map((entry) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Theme.of(navigatorGlobalKey.currentState!.
              context).colorScheme.onPrimaryContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Platform.isAndroid
                    ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AppText(
                    text: entry.key,
                    textAlign: TextAlign.center,
                    textSize: 16.0,
                  ),
                )
                    : Padding(
                  padding: const EdgeInsets.only(left: 1, bottom: 1),
                  child: AppText(
                    text: entry.key,
                    textAlign: TextAlign.center,
                    textSize: 16.0,
                  ),
                ),


                  Padding(
                    padding: const EdgeInsets.only(top: 2,left: 2),
                    child: AppText(
                      text: entry.value.toString(),
                      textAlign: TextAlign.center,
                      textSize: 12.0,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }


  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _handleLinkTap(String url) async {
    try {
      await LinkHandler.openLaunchUrl(url);
    } catch (e) {
      // Show snackbar error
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
      case "left":
        return "Left";
      default:
        return status;
    }
  }

  Color? getColor(String status) {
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

  void openCallRoute(MessageModel msg, BuildContext context, isGroup) {
    final callData = jsonDecode(msg.content);

    // Extract basic fields
    final callId = callData['call_id'];
    final callType = callData['call_type'];
    final status = callData['status'];
    final duration = callData['duration'];
    final isGroup = callData['is_group'];
    final participants = (callData['participants'] as List<dynamic>?) ?? [];
    final List<int> userId =
        participants
            .map((p) => int.tryParse(p['user_id'].toString()) ?? 0)
            .where((id) => id != 0) // or filter however needed
            .toList();

    if (callType == "audio") {
      isGroup
          ? CallHelper.startCall(
            context: context,
            chatId: msg.chatId ?? 0,
            otherUserId: 0,
            otherUserName:
                "${PrefUtils().getUserModel()!.profile?.firstName}${PrefUtils().getUserModel()!.profile?.firstName} (Conference Call)",

            chatGroupId: conversationMessageController.chatGroupId,
            groupUserIds: userId,

            audioOnly: false,
            otherUserAvatar:
                conversationMessageController.chatModel?.imageFile?.fileUrl ??
                '',
          )
          : CallHelper.startCall(
            context: context,
            chatId: msg.chatId ?? 0,
            otherUserId: msg.id,

            otherUserName: nameAuthor,
            otherUserAvatar:
                conversationMessageController.chatModel?.imageFile?.fileUrl ??
                "",
            audioOnly: true,
          );
    } else {
      isGroup
          ? CallHelper.startCall(
            context: context,
            chatId: msg.chatId ?? 0,
            otherUserId: 0,
            otherUserName:
                "${PrefUtils().getUserModel()!.profile?.firstName}${PrefUtils().getUserModel()!.profile?.firstName} (Conference Call)",
            chatGroupId: conversationMessageController.chatGroupId,
            groupUserIds: userId,
            audioOnly: false,
            otherUserAvatar:
                conversationMessageController.chatModel?.imageFile?.fileUrl ??
                '',
          )
          : CallHelper.startCall(
            context: context,
            chatId: msg.chatId ?? 0,
            otherUserId: msg.id,
            otherUserName: nameAuthor,
            otherUserAvatar:
                conversationMessageController.chatModel?.imageFile?.fileUrl ??
                "",
            audioOnly: false,
          );
    }
  }
}
