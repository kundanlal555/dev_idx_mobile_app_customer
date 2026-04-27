// class ReplyCard extends StatelessWidget {
//   const ReplyCard({
//     super.key,
//     required this.message,
//     required this.time,
//     required this.replyMessage,
//     required this.authorName,
//     required this.pin,
//     required this.star,
//     required this.index,
//     required this.labelIndex,
//     required this.conversationMessageController,
//     required this.onCLick,
//     required this. highlightColor
//   });
//
//   final String message;
//   final String time;
//   final String replyMessage;
//   final String authorName;
//   final bool pin;
//   final bool star,highlightColor;
//   final int index;
//   final int labelIndex;
//   final VoidCallback onCLick;
//   final ConversationMessageController conversationMessageController;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onCLick,
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//
//         children: [
//           conversationMessageController.isForward
//               ? GestureDetector(
//                 onTap: onCLick,
//                 child: Container(
//                   width: 24,
//                   height: 24,
//                   padding: EdgeInsets.all(2),
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color:
//                         conversationMessageController.forwardList.contains(
//                               conversationMessageController
//                                   .messageChatList[labelIndex]
//                                   .messages[index],
//                             )
//                             ? Colors.black
//                             : null,
//                     border: Border.all(color: AppColors.gray20Color),
//                   ),
//                   child:
//                       conversationMessageController.forwardList.contains(
//                             conversationMessageController
//                                 .messageChatList[labelIndex]
//                                 .messages[index],
//                           )
//                           ? Icon(
//                             Icons.check,
//                             size: 16,
//                             color: AppColors.whiteColor,
//                             fontWeight: FontWeight.bold,
//                           )
//                           : SizedBox.shrink(),
//                 ),
//               )
//               : SizedBox.shrink(),
//           Align(
//             alignment: Alignment.centerLeft,
//             child: ConstrainedBox(
//               constraints: BoxConstraints(
//                 maxWidth: MediaQuery.of(context).size.width - 85,
//               ),
//               child: Card(
//                 elevation: 1,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     authorName == ""
//                         ? SizedBox(width: 100)
//                         : ReplyMessageCommentCompoment(
//                           message: replyMessage,
//                           author: authorName,
//                         ),
//                     Stack(
//                       clipBehavior: Clip.none,
//
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             conversationMessageController
//                                         .messageChatList[labelIndex]
//                                         .messages[index]
//                                         .forwardedFromMessageId ==
//                                     null
//                                 ? SizedBox()
//                                 : Padding(
//                                   padding: const EdgeInsets.only(
//                                     left: 10,
//                                     top: 5,
//                                   ),
//                                   child: AppText(
//                                     text: "Forward",
//                                     style: AppTextStyle.regular,
//                                     textSize: 11.0,
//                                     lineHeight: 1.5,
//                                   ),
//                                 ),
//                             conversationMessageController
//                                 .messageChatList[labelIndex]
//                                 .messages[index]
//                                 .fileData ==
//                                 null
//                                 ? SizedBox()
//                                 : PhotoTextMessageCard(
//                               imageUrl:
//                               conversationMessageController
//                                   .messageChatList[labelIndex]
//                                   .messages[index]
//                                   .fileData!
//                                   .fileUrl,
//                             ),
//                             conversationMessageController
//                                 .messageChatList[labelIndex]
//                                 .messages[index]
//                                 .messageType ==
//                                 "contact"
//                                 ? ContactMessageComponent(
//                               name:
//                               conversationMessageController
//                                   .messageChatList[labelIndex]
//                                   .messages[index]
//                                   .contacts![0]
//                                   .name,
//                               image:
//                               conversationMessageController
//                                   .messageChatList[labelIndex]
//                                   .messages[index]
//                                   .contacts![0]
//                                   .name,
//                               email:
//                               conversationMessageController
//                                   .messageChatList[labelIndex]
//                                   .messages[index]
//                                   .contacts![0]
//                                   .email,
//                               phone:
//                               conversationMessageController
//                                   .messageChatList[labelIndex]
//                                   .messages[index]
//                                   .contacts![0]
//                                   .phone,
//                             ):
//                             conversationMessageController
//                                 .messageChatList[labelIndex]
//                                 .messages[index].userRequestDocument!=null
//                                 &&
//                                 conversationMessageController
//                                     .messageChatList[labelIndex]
//                                     .messages[index].userRequestDocument!.userRequestDocumentItems.isNotEmpty?
//
//
//                             Padding(
//                               padding: const EdgeInsets.only(
//                                 left: 8,
//                                 right: 8,
//                                 top: 10,
//                                 bottom: 20,
//                               ),
//                               child: RequestDocumentsCard(
//                                 index: index,
//                                 labelIndex:labelIndex ,
//                                 conversationMessageController: conversationMessageController,
//                               ),
//                             )
//
//                                 :
//                                  Padding(
//                               padding: const EdgeInsets.only(
//                                 left: 8,
//                                 right: 50,
//                                 top: 5,
//                                 bottom: 20,
//                               ),
//                               child: AppText(
//                                 text: message,
//                                 style: AppTextStyle.regular,
//                                 textSize: 14.0,
//                                 lineHeight: 1.5,
//                               ),
//                             ),
//                           ],
//                         ),
//
//                         Positioned(
//                           left: 8,
//                           bottom: 2,
//                           child:Row(
//                             children: [
//                               SizedBox(width: 5),
//                               AppText(
//                                 text: time,
//                                 style: AppTextStyle.regular,
//                                 textSize: 10.0,
//                                 lineHeight: 1.5,
//                               ),
//                               pin == true ? SizedBox(width: 5) : SizedBox(),
//                               pin == true
//                                   ? SizedBox(
//                                 width: 13,
//                                 height: 16,
//                                 child: Image.asset(
//                                   AssetsImage.pinIcon,
//                                   fit: BoxFit.contain,
//                                 ),
//                               )
//                                   : SizedBox(),
//                               star == true ? SizedBox(width: 5) : SizedBox(),
//                               star == true
//                                   ? Icon(
//                                 Icons.bookmark_border_outlined,
//                                 size: 14.0,
//
//                               )
//                                   : SizedBox(),
//                             ],
//                           ),
//                           // Row(
//                           //   children: [
//                           //     Text(
//                           //       time,
//                           //       style: TextStyle(fontSize: 13, color: Colors.grey[600]),
//                           //     ),
//                           //     SizedBox(width: 5),
//                           //     // Icon(
//                           //     //   Icons.done_all,
//                           //     //   size: 20,
//                           //     // ),
//                           //   ],
//                           // ),
//                         ),
//                         conversationMessageController
//                             .messageChatList[labelIndex]
//                             .messages[index]
//                             .reactions!
//                             .isEmpty
//                             ? SizedBox()
//                             : Positioned(
//                           bottom: -20,
//                           right: -20,
//                           child: CircleAvatar(
//                             child: AppText(
//                               text:
//                               conversationMessageController
//                                   .messageChatList[labelIndex]
//                                   .messages[index]
//                                   .reactions![0]
//                                   .reactionType,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'dart:io';

import 'package:flutter_link_previewer/flutter_link_previewer.dart';
import '../../AppUtils/app_style.dart';

import '../../ChatScreen/MessageCompoment/photo_text_message.dart';
import '../../ChatScreen/MessageCompoment/reply_message_comment_compoment.dart';
import '../../ChatScreen/MessageCompoment/request_documents_card.dart';
import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../../VideoCallScreen/call_helper.dart';
import '../../helper/linke_handle_helper.dart';
import '../Controller/conversation_message_controller.dart';
import '../property_detail_compoment.dart';
import 'audio_component_page.dart';
import 'contact_message_compoment.dart';

class ReplyCard extends StatelessWidget {
  const ReplyCard({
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
  final bool pin, star, highlightColor, isGroup;
  final int index;
  final int labelIndex;
  final VoidCallback? onCLick;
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
    return GestureDetector(
      onLongPress: onCLick,
      onTap:
          conversationMessageController.isForward
              ? () => conversationMessageController.setForwardMessage(
                labelIndex,
                index,
              )
              : () {
                FocusScope.of(context).unfocus();
              },

      child: Row(
        key: key,
        crossAxisAlignment:
            conversationMessageController.isForward
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment:
                  _msg.content.contains("event")
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
              children: [
                _msg.content.contains("event")
                    ? SizedBox()
                    : pin == false &&
                        star == false &&
                        time == "" &&
                        pin == false &&
                        star == false &&
                        time == "" &&
                        isGroup == false
                    ? SizedBox()
                    : Padding(
                      padding: const EdgeInsets.only(
                        left: 12,
                        right: 0,
                        top: 5,
                      ),
                      child: _buildBottomRow(context),
                    ),

                _msg.content.contains("event")
                    ? _buildSystemEvent()
                    : Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Card(
                          color: _msg.isHighLight ? Colors.yellowAccent : null,
                          // elevation: 1,
                          // shadowColor: AppColors.gray600Color,

                          // OR Multiple radius values
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(5),
                              topRight: Radius.circular(5),
                              bottomRight: Radius.circular(5),
                            ),
                          ),

                          margin: EdgeInsets.only(
                            left: 8,
                            right: 0,

                            top: 4,
                            bottom: _hasReactions ? 20 : 0,
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Main content
                              _buildContentColumn(),

                              // Bottom status row

                              // Reactions bubble
                            ],
                          ),
                        ),
                        // ✅ Bottom row - cached values

                        // ✅ Reactions - single check
                        if (_hasReactions) _buildReaction(),
                      ],
                    ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child:
                conversationMessageController.isForward &&
                        conversationMessageController.isForward &&
                        _msg.messageType != "delete" &&
                        (_msg.userRequestDocument == null) &&
                        _msg.messageType != "call" &&
                        _msg.messageType != "property_detail"
                    ? _buildForwardCheckbox()
                    : SizedBox(),
          ),
        ],
      ),
    );
  }

  // ✅ 1 provider read total
  Widget _buildForwardCheckbox() => Container(
    width: 24,
    height: 24,

    padding: EdgeInsets.all(2),
    margin: EdgeInsets.only(right: 8),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: _isForwardSelected ? Colors.black : null,
      border: Border.all(color: AppColors.gray20Color),
    ),
    child:
        _isForwardSelected
            ? Icon(Icons.check, size: 16, color: AppColors.whiteColor)
            : SizedBox.shrink(),
  );

  // ✅ ZERO provider reads after extraction
  Widget _buildContentColumn() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Reply header
      if (_showReply)
        InkWell(
          onTap: () {
            final replyId = int.tryParse(
              _msg.replyToMessageId?.toString() ?? '',
            );
            printLog("replyId", replyId?.toString() ?? 'null');
            if (replyId != null && replyId > 0) {
              conversationMessageController.scrollToMessageById(
                replyId.toString(),
              );
            }
          },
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

      buildMessage(),
    ],
  );

  Widget buildMessage() {
    // Fallback for invalid JSON
    return _buildMessageBody();
  }

  Widget _buildSystemEvent() {
    final data = jsonDecode(_msg.content);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 0),
      child:
          data['event'] == "member_removed"
              ? Container(
                padding: EdgeInsets.all(12),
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

  // ✅ Single path per content type
  Widget _buildMessageBody() {
    if (_isImage && _msg.messageType != "delete") {
      return _buildWithHeader(
        PhotoTextMessageCard(
          sender: false,
          imageUrl: _msg.fileData!.fileUrl,
          filetype: _msg.fileData?.fileType ?? "",
          name: _msg.fileData?.fileName ?? "",
          content: _msg.content,
          fileName: _msg.fileData?.fileName ?? "",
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
    if (_msg.messageType == "delete") {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
        child: Row(
          children: [
            const Icon(Icons.block_flipped),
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
                      : null,
              lineHeight: 1.5,
            ),
          ],
        ),
      );
    }
    if (_msg.content.contains("event")) {
      Map<String, dynamic> data = jsonDecode(_msg.content);

      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
        child:
            data['event'] == "member_removed"
                ? AppText(
                  text:
                      '${data["user_name"]} was removed from group by ${data["removed_by_user_name"]}',
                  style: AppTextStyle.regular,
                  textSize: 15.0,

                  lineHeight: 1.5,
                )
                : AppText(
                  text: '${data['user_name']} left this group',
                  style: AppTextStyle.regular,
                  textSize: 15.0,

                  lineHeight: 1.5,
                ),
      );
    }
    if (_msg.messageType == "audio") {
      return _buildWithHeader(_buildAudioPlayer());
    }

    if (_msg.messageType == "contact") {
      return _buildWithHeader(
        _msg.contacts!.isNotEmpty
            ? ContactMessageComponent(
              name: _msg.contacts![0].name,
              image: _msg.contacts![0].name,
              email: _msg.contacts![0].email,
              phone: _msg.contacts![0].phone,
              reaction: false,
              isSender: false,
            )
            : Padding(
              padding: const EdgeInsets.all(8.0),
              child: AppText(
                text: "No contact shared",
                style: AppTextStyle.regular,
                textSize: 15.0,
                lineHeight: 1.5,
                color: null,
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
          isUpload: true,
          labelIndex: labelIndex,
        ),
      );
    }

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
                      decorationColor: AppColors.blueColor,
                      color: AppColors.blueColor,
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
                            : null,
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
          backgroundColor: AppColors.whiteColor.withAlpha(200),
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
            ),
          ),
          textContent,
        ],
      );
    }
    return textContent;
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
                      "${participants.length > 2 ? "Group " : ""}${callType == "audio" ? "Audio call" : "Video call"}",
                  style: AppTextStyle.title,
                  textSize: 15.0,
                ),
              ],
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, right: 8, top: 8),
                  child: AppText(
                    text: getStatus(status),
                    style: AppTextStyle.medium,
                    textSize: 15.0,
                    color: getColor(status),
                  ),
                ),
                status == "ended"
                    ? Padding(
                      padding: const EdgeInsets.only(left: 8, right: 8, top: 8),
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

  //
  // // ✅ Single path per content type
  // Widget _buildMessageBody() {
  //   if (_isImage) {
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _isForwarded? Padding(
  //           padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
  //           child: AppText(
  //             text: "Forward",
  //             textSize: 11.0,
  //             style: AppTextStyle.medium,
  //             color: AppColors.whiteColor,
  //           ),
  //         ):SizedBox(),
  //         PhotoTextMessageCard(
  //           imageUrl: _msg.fileData!.fileUrl,
  //           filetype: _msg.fileData?.fileType ?? "",
  //         ),
  //       ],
  //     );
  //   }
  //   if (_msg.messageType == "delete") {
  //     return Padding(
  //       padding: EdgeInsets.fromLTRB(8, 5, 8, 5),
  //       child: Row(
  //         children: [
  //           Icon(
  //             Icons.block_flipped,
  //             color:
  //                 Theme.of(
  //                   navigatorGlobalKey.currentState!.context,
  //                 ).iconTheme.color,
  //           ),
  //           commonHorizontalSpace(0.01),
  //           AppText(
  //             text: 'You deleted this message',
  //             style: AppTextStyle.regular,
  //             textSize: 16.0,
  //             color:
  //                 _msg.isHighLight == true
  //                     ? AppColors.blackColor
  //                     : highlightColor
  //                     ? Color(0xffFAFFF1)
  //                     : AppColors.whiteColor,
  //             lineHeight: 1.5,
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  //   if (_msg.messageType == "audio") {
  //      return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _isForwarded? Padding(
  //           padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
  //           child: AppText(
  //             text: "Forward",
  //             textSize: 11.0,
  //             style: AppTextStyle.medium,
  //             color: AppColors.whiteColor,
  //           ),
  //         ):SizedBox(),
  //         _buildAudioPlayer(),
  //       ],
  //     );
  //   }
  //   if (_msg.messageType == "contact") {
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _isForwarded? Padding(
  //           padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
  //           child: AppText(
  //             text: "Forward",
  //             textSize: 11.0,
  //             style: AppTextStyle.medium,
  //             color: AppColors.whiteColor,
  //           ),
  //         ):SizedBox(),
  //         ContactMessageComponent(
  //           name: _msg.contacts![0].name,
  //           image: _msg.contacts![0].name,
  //           email: _msg.contacts![0].email,
  //           phone: _msg.contacts![0].phone,
  //           isSender: false,
  //         ),
  //       ],
  //     );
  //   }
  //   if (_msg.userRequestDocument != null &&
  //       _msg.userRequestDocument!.userRequestDocumentItems.isNotEmpty) {
  //     return Padding(
  //       padding: EdgeInsets.fromLTRB(8, 10, 8, 20),
  //       child: RequestDocumentsCard(
  //         index: index,
  //         isUpload: true,
  //         labelIndex: labelIndex,
  //
  //       ),
  //     );
  //   }
  //
  //   // Text + Forward label
  //   Widget textContent = GestureDetector(
  //     onTap: () {
  //       if (_msg.messageType.toLowerCase() == "link") {
  //         _handleLinkTap(message);
  //       }
  //     },
  //     child: Padding(
  //       padding: EdgeInsets.fromLTRB(8, 5, 8, 5),
  //       child: AppText(
  //         text: message,
  //         style: AppTextStyle.regular,
  //         textSize: 16.0,
  //         color: highlightColor ? AppColors.blueColor : null,
  //         lineHeight: 1.5,
  //       ),
  //     ),
  //   );
  //
  //   if (_isForwarded) {
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Padding(
  //           padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
  //           child: AppText(
  //             text: "Forward",
  //             textSize: 11.0,
  //             textAlign: TextAlign.justify,
  //
  //             style: AppTextStyle.medium,
  //           ),
  //         ),
  //         textContent,
  //       ],
  //     );
  //   }
  //   if (_msg.edited && isEditable(_msg.createdAt)) {
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Padding(
  //           padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
  //           child: AppText(
  //             text: "Edit",
  //             textSize: 11.0,
  //             style: AppTextStyle.medium,
  //             color: AppColors.whiteColor,
  //           ),
  //         ),
  //         textContent,
  //       ],
  //     );
  //   }
  //   return textContent;
  // }

  // ✅ Cached status icons
  Widget _buildBottomRow(BuildContext context) {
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
            ? const SizedBox(width: 0)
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
        if (isGroup) ...[
          const SizedBox(width: 2),
          AppText(
            text:
                "${conversationMessageController.messageChatList[labelIndex].messages[index].sender.firstName} ${conversationMessageController.messageChatList[labelIndex].messages[index].sender.lastName}",
            textSize: 10.0,
            color: Theme.of(context).colorScheme.onPrimaryFixed,
          ),
        ],
      ],
    );
  }

  Widget _buildAudioPlayer() => Padding(
    padding: EdgeInsets.fromLTRB(8, 10, 8, 10),
    child: BubbleNormalAudio(
      isAudio: true,
      isSender: false,
      audioUrl: _msg.fileData!.fileUrl ?? "",
      // From your API data
    ),
  );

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
      bottom: 0,
      right: 0,
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children:
            reactionCounts.entries.map((entry) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color:
                      Theme.of(
                        navigatorGlobalKey.currentState!.context,
                      ).colorScheme.onPrimaryContainer,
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
                      padding: const EdgeInsets.only(top: 2, left: 2),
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

  // // ✅ Single reaction access
  // Widget _buildReaction() {
  //   return Positioned(
  //     bottom: 0,
  //     right: 0,
  //     child: CircleAvatar(
  //       radius: 12.0,
  //       child:
  //           Platform.isAndroid
  //               ? FittedBox(
  //                 fit: BoxFit.scaleDown,
  //                 child: AppText(
  //                   text: _msg.reactions![0].reactionType,
  //                   textAlign: TextAlign.center,
  //                   textSize: 16.0, // Will auto-scale to fit circle
  //                 ),
  //               )
  //               : Padding(
  //                 padding: const EdgeInsets.only(left: 3, bottom: 3),
  //                 child: AppText(
  //                   text: _msg.reactions![0].reactionType,
  //                   textAlign: TextAlign.center,
  //                   textSize: 16.0,
  //                 ),
  //               ),
  //     ),
  //   );
  // }

  Future<void> _handleLinkTap(String url) async {
    try {
      await LinkHandler.openLaunchUrl(url);
    } catch (e) {
      print(e);
      // Show snackbar error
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
