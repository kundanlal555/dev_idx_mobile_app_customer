import 'dart:io';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:idx_client_app/AppUtils/app_style.dart';
import '../../Model/ChatModel/message_response_model.dart';

import '../../AppUtils/app_export_file.dart';
import '../Controller/conversation_message_controller.dart';
import '../MessageCompoment/audio_component_page.dart';
import '../MessageCompoment/contact_message_compoment.dart';
import '../MessageCompoment/photo_text_message.dart';
import '../MessageCompoment/request_documents_card.dart';
import '../property_detail_compoment.dart';

Future<void> chatMessageReaction(
  BuildContext context,
  String message,
  AlignmentGeometry alignment,
  ConversationMessageController controller,
  MessageModel messageModel,
  labelIndex,
  index,
  bool iSender,
) {
  return showDialog(
    context: context,
    barrierColor: Theme.of(context).colorScheme.background.withOpacity(0.8),
    builder: (BuildContext context) {
      return Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child:
              messageModel.messageType == "delete"
                  ? Column(
                    mainAxisSize: MainAxisSize.min, // ✅ Tight column
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // 1. EMOJI ROW - Fixed width
                      Container(
                        margin: EdgeInsets.only(bottom: 4), // Minimal spacing
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(5),
                            topRight: Radius.circular(5),
                            bottomLeft: Radius.circular(5),
                          ),
                        ),
                        child: SizedBox(),
                      ),

                      // 2. MESSAGE - NO HEIGHT, NO WIDTH, NO MARGINS
                      Container(
                        margin: EdgeInsets.only(bottom: 4), // Minimal spacing
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(5),
                            topRight: Radius.circular(5),
                            bottomLeft: Radius.circular(5),
                          ),
                        ),
                        child: SizedBox(),
                      ),

                      Align(
                        widthFactor: 5,
                        alignment: alignment,
                        child: Material(
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                          borderRadius: BorderRadius.circular(8),
                          elevation: 0,
                          child: Container(
                            alignment: Alignment.centerLeft,
                            color: Theme.of(context).colorScheme.surface,
                            padding: EdgeInsets.only(left: 5, right: 5),
                            width: 170,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _menuItem(
                                  AssetsImage.deleteIcon,
                                  "Delete",
                                  () {
                                    _showBottomSheet(
                                      context,
                                      widget: Container(
                                        height:
                                            !isEditable(messageModel.createdAt)
                                                ? 170
                                                : 220,
                                        padding: EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          // Important to wrap content tightly
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child:
                                                      SizedBox(), // Matches text flex:2
                                                ),
                                                Expanded(
                                                  flex: 3,
                                                  child: AppText(
                                                    text: "Delete Message",
                                                    textSize: 17.0,
                                                    lineHeight: 1.3,
                                                    style: AppTextStyle.medium,
                                                    color: Color(0xff414141),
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
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                  20,
                                  20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                  : messageModel.messageType == "property_detail"
                  ? Column(
                    mainAxisSize: MainAxisSize.min, // ✅ Tight column
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // 1. EMOJI ROW - Fixed width
                      Container(
                        margin: EdgeInsets.only(bottom: 4), // Minimal spacing
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(5),
                            topRight: Radius.circular(5),
                            bottomLeft: Radius.circular(5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children:
                              ['❤️', '😂', '😮', '😢', '👍', '👎', '+'].map((
                                emoji,
                              ) {
                                return GestureDetector(
                                  onTap: () {
                                    if (emoji == "+") {
                                      Navigator.pop(context);
                                      _showFullPicker(
                                        controller,
                                        messageModel.id.toString(),
                                      );
                                    } else {
                                      Navigator.pop(context);
                                      controller.setReactMessage(
                                        messageModel.id.toString(),
                                        emoji,
                                      );
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Text(
                                      emoji,
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                  ),
                                );
                              }).toList(),
                        ),
                      ),

                      // 2. MESSAGE - NO HEIGHT, NO WIDTH, NO MARGINS
                      Container(
                        padding: const EdgeInsets.all(8.0),
                        margin: const EdgeInsets.only(
                          left: 10,
                          top: 0,
                          bottom: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.all(
                            Radius.circular(AppStyle.borderRadiusButton),
                          ),
                        ),
                        child: Material(
                          child: _buildMessageBody(
                            messageModel,
                            labelIndex,
                            index,
                            controller,
                            false,
                            false,
                          ),
                        ),
                      ),

                      Align(
                        widthFactor: 3,
                        alignment: alignment,
                        child: Material(
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                          borderRadius: BorderRadius.circular(8),
                          elevation: 0,
                          child: Container(
                            alignment: Alignment.centerLeft,
                            color: Theme.of(context).colorScheme.surface,
                            padding: EdgeInsets.only(left: 5, right: 5),
                            width: 170,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _menuItem(
                                  AssetsImage.replyIcon,
                                  "Reply",
                                  () {
                                    controller.replayFunction(
                                      messageModel.chatId.toString(),
                                      messageModel.id.toString(),
                                      labelIndex,
                                      index,
                                      message,
                                      messageModel,
                                    );
                                  },
                                  20,
                                  20,
                                ),
                                messageModel.userRequestDocument != null
                                    ? SizedBox()
                                    : _menuItem(
                                      AssetsImage.forwardIcon,
                                      "Forward",
                                      () {
                                        Navigator.pop(context);
                                        controller.setForwardValue(true);
                                        controller.setForwardMessage(
                                          labelIndex,
                                          index,
                                        );
                                      },
                                      20,
                                      20,
                                    ),

                                _menuItem(
                                  AssetsImage.pinSvg,

                                  controller
                                              .messageChatList[labelIndex]
                                              .messages[index]
                                              .isPinned ==
                                          1
                                      ? "Unpin"
                                      : "Pin",
                                  () {
                                    if (controller
                                            .messageChatList[labelIndex]
                                            .messages[index]
                                            .isPinned ==
                                        1) {
                                      controller.unPinFunction(
                                        messageModel.chatId.toString(),
                                        messageModel.id.toString(),
                                        labelIndex,
                                        index,
                                      );
                                    } else {
                                      _showBottomSheet(
                                        context,
                                        widget: Container(
                                          height: 240,
                                          padding: EdgeInsets.only(
                                            left: 16,
                                            right: 16,
                                            top: 10,
                                            bottom: 10,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisSize: MainAxisSize.min,
                                            // Important to wrap content tightly
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Expanded(
                                                    flex: 2,
                                                    child:
                                                        SizedBox(), // Matches text flex:2
                                                  ),
                                                  Expanded(
                                                    flex: 3,
                                                    child: AppText(
                                                      text: "Pin Message",
                                                      textSize: 17.0,
                                                      lineHeight: 1.3,
                                                      style:
                                                          AppTextStyle.medium,
                                                      color: Color(0xff414141),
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

                                              CommonBoxShadowWidget(
                                                cPadding: EdgeInsets.only(
                                                  left: 15,
                                                  right: 15,
                                                  bottom: 1,
                                                  top: 10,
                                                ),
                                                cMargin: EdgeInsets.only(
                                                  top: 5,
                                                ),
                                                color:
                                                    Theme.of(
                                                          navigatorGlobalKey
                                                              .currentState!
                                                              .context,
                                                        )
                                                        .colorScheme
                                                        .primaryContainer,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SizedBox(
                                                      height: 30,
                                                      child: TextButton(
                                                        style: TextButton.styleFrom(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          // Removes all padding
                                                          minimumSize: Size(
                                                            10,
                                                            10,
                                                          ),
                                                          // Removes minimum size constraints
                                                          tapTargetSize:
                                                              MaterialTapTargetSize
                                                                  .shrinkWrap, // Shrinks tap target size
                                                        ),
                                                        onPressed: () {
                                                          Navigator.pop(
                                                            navigatorGlobalKey
                                                                .currentState!
                                                                .context,
                                                          );
                                                          controller
                                                              .pinFunction(
                                                                messageModel
                                                                    .chatId
                                                                    .toString(),
                                                                messageModel.id
                                                                    .toString(),
                                                                labelIndex,
                                                                index,
                                                                "24",
                                                              );
                                                        },
                                                        child: AppText(
                                                          text: "24 Hours",

                                                          textSize: 16.0,
                                                        ),
                                                      ),
                                                    ),
                                                    Divider(),
                                                    SizedBox(
                                                      height: 30,
                                                      child: TextButton(
                                                        style: TextButton.styleFrom(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          // Removes all padding
                                                          minimumSize: Size(
                                                            0,
                                                            0,
                                                          ),
                                                          // Removes minimum size constraints
                                                          tapTargetSize:
                                                              MaterialTapTargetSize
                                                                  .shrinkWrap, // Shrinks tap target size
                                                        ),

                                                        onPressed: () {
                                                          Navigator.pop(
                                                            navigatorGlobalKey
                                                                .currentState!
                                                                .context,
                                                          );
                                                          controller
                                                              .pinFunction(
                                                                messageModel
                                                                    .chatId
                                                                    .toString(),
                                                                messageModel.id
                                                                    .toString(),
                                                                labelIndex,
                                                                index,
                                                                "7",
                                                              );
                                                        },
                                                        child: AppText(
                                                          text: "7 Days",

                                                          textSize: 16.0,
                                                        ),
                                                      ),
                                                    ),
                                                    Divider(),
                                                    SizedBox(
                                                      height: 30,
                                                      child: TextButton(
                                                        style: TextButton.styleFrom(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          // Removes all padding
                                                          minimumSize: Size(
                                                            0,
                                                            0,
                                                          ),
                                                          // Removes minimum size constraints
                                                          tapTargetSize:
                                                              MaterialTapTargetSize
                                                                  .shrinkWrap, // Shrinks tap target size
                                                        ),

                                                        onPressed: () {
                                                          Navigator.pop(
                                                            navigatorGlobalKey
                                                                .currentState!
                                                                .context,
                                                          );
                                                          controller
                                                              .pinFunction(
                                                                messageModel
                                                                    .chatId
                                                                    .toString(),
                                                                messageModel.id
                                                                    .toString(),
                                                                labelIndex,
                                                                index,
                                                                "30",
                                                              );
                                                        },
                                                        child: AppText(
                                                          text: "30 Days",

                                                          textSize: 16.0,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }
                                  },

                                  20,
                                  20,
                                ),
                                _menuItem(
                                  AssetsImage.markPng,
                                  controller
                                              .messageChatList[labelIndex]
                                              .messages[index]
                                              .isStarred ==
                                          1
                                      ? "Unmark Message"
                                      : "Mark Message",
                                  () {
                                    controller.starFunction(
                                      messageModel.chatId.toString(),
                                      messageModel.id.toString(),
                                      labelIndex,
                                      index,
                                    );
                                  },
                                  20,
                                  20,
                                ),

                                _menuItem(
                                  AssetsImage.deleteIcon,
                                  "Delete",
                                  () {
                                    _showBottomSheet(
                                      context,
                                      widget: Container(
                                        height:
                                            !isEditable(messageModel.createdAt)
                                                ? 170
                                                : 220,
                                        padding: EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          // Important to wrap content tightly
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child:
                                                      SizedBox(), // Matches text flex:2
                                                ),
                                                Expanded(
                                                  flex: 3,
                                                  child: AppText(
                                                    text: "Delete Message",
                                                    textSize: 17.0,
                                                    lineHeight: 1.3,
                                                    style: AppTextStyle.medium,
                                                    color: Color(0xff414141),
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
                                            !isEditable(messageModel.createdAt)
                                                ? SizedBox()
                                                : commonVerticalSpace(0.01),
                                            !isEditable(messageModel.createdAt)
                                                ? SizedBox()
                                                : SizedBox(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width,
                                                  height: AppStyle.heightButton,
                                                  child: ElevatedButton(
                                                    style: ButtonStyle(
                                                      backgroundColor:
                                                          WidgetStateProperty.all(
                                                            AppColors.redColor,
                                                          ),
                                                    ),
                                                    onPressed: () {
                                                      Navigator.pop(
                                                        navigatorGlobalKey
                                                            .currentState!
                                                            .context,
                                                      );
                                                      controller.deleteEveryone(
                                                        messageModel.chatId
                                                            .toString(),
                                                        messageModel.id
                                                            .toString(),
                                                        labelIndex,
                                                        index,
                                                      );
                                                    },
                                                    child: Text(
                                                      "Delete for everyone",
                                                      style: Theme.of(context)
                                                          .elevatedButtonTheme
                                                          .style
                                                          ?.textStyle
                                                          ?.resolve({}),
                                                    ),
                                                  ),
                                                ),
                                            commonVerticalSpace(0.01),

                                            // TextButton(
                                            //       style: TextButton.styleFrom(
                                            //         padding: EdgeInsets.zero,
                                            //         // Removes all padding
                                            //         minimumSize: Size(10, 10),
                                            //         // Removes minimum size constraints
                                            //         tapTargetSize:
                                            //             MaterialTapTargetSize
                                            //                 .shrinkWrap, // Shrinks tap target size
                                            //       ),
                                            //       onPressed: () {
                                            //         Navigator.pop(
                                            //           navigatorGlobalKey
                                            //               .currentState!
                                            //               .context,
                                            //         );
                                            //         controller.deleteEveryone(
                                            //           messageModel.chatId
                                            //               .toString(),
                                            //           messageModel.id.toString(),
                                            //           labelIndex,
                                            //           index,
                                            //         );
                                            //       },
                                            //       child: AppText(
                                            //         text: "Delete for everyone",
                                            //         color: AppColors.redColor,
                                            //         textSize: 16.0,
                                            //       ),
                                            //     ),
                                            SizedBox(
                                              width:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width,
                                              height: AppStyle.heightButton,
                                              child: ElevatedButton(
                                                onPressed: () {
                                                  Navigator.pop(
                                                    navigatorGlobalKey
                                                        .currentState!
                                                        .context,
                                                  );
                                                  controller.singleDelete(
                                                    messageModel.chatId
                                                        .toString(),
                                                    messageModel.id.toString(),
                                                    labelIndex,
                                                    index,
                                                  );
                                                },
                                                child: Text(
                                                  "Delete Message",
                                                  style: Theme.of(context)
                                                      .elevatedButtonTheme
                                                      .style
                                                      ?.textStyle
                                                      ?.resolve({}),
                                                ),
                                              ),
                                            ),

                                            commonVerticalSpace(0.02),
                                          ],
                                        ),
                                      ),
                                    );
                                    //
                                  },
                                  20,
                                  20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                  : Column(
                    mainAxisSize: MainAxisSize.min, // ✅ Tight column
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // 1. EMOJI ROW - Fixed width
                      Container(
                        margin: EdgeInsets.only(bottom: 4), // Minimal spacing
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(5),
                            topRight: Radius.circular(5),
                            bottomLeft: Radius.circular(5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children:
                              ['❤️', '😂', '😮', '😢', '👍', '👎', '+'].map((
                                emoji,
                              ) {
                                return GestureDetector(
                                  onTap: () {
                                    if (emoji == "+") {
                                      Navigator.pop(context);
                                      _showFullPicker(
                                        controller,
                                        messageModel.id.toString(),
                                      );
                                    } else {
                                      Navigator.pop(context);
                                      controller.setReactMessage(
                                        messageModel.id.toString(),
                                        emoji,
                                      );
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Text(
                                      emoji,
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                  ),
                                );
                              }).toList(),
                        ),
                      ),

                      // 2. MESSAGE - NO HEIGHT, NO WIDTH, NO MARGINS
                      Container(
                        padding: const EdgeInsets.all(8.0),
                        margin: const EdgeInsets.only(
                          left: 10,
                          top: 0,
                          bottom: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.all(
                            Radius.circular(AppStyle.borderRadiusButton),
                          ),
                        ),
                        child: Material(
                          child: _buildMessageBody(
                            messageModel,
                            labelIndex,
                            index,
                            controller,
                            false,
                            false,
                          ),
                        ),
                      ),

                      Align(
                        widthFactor: 3,
                        alignment: alignment,
                        child: Material(
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                          borderRadius: BorderRadius.circular(8),
                          elevation: 0,
                          child: Container(
                            alignment: Alignment.centerLeft,
                            color: Theme.of(context).colorScheme.surface,
                            padding: EdgeInsets.only(left: 5, right: 5),
                            width: 170,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _menuItem(
                                  AssetsImage.replyIcon,
                                  "Reply",
                                  () {
                                    controller.replayFunction(
                                      messageModel.chatId.toString(),
                                      messageModel.id.toString(),
                                      labelIndex,
                                      index,
                                      message,
                                      messageModel,
                                    );
                                  },
                                  20,
                                  20,
                                ),
                                messageModel.userRequestDocument != null
                                    ? SizedBox()
                                    : _menuItem(
                                      AssetsImage.forwardIcon,
                                      "Forward",
                                      () {
                                        Navigator.pop(context);
                                        controller.setForwardValue(true);
                                        controller.setForwardMessage(
                                          labelIndex,
                                          index,
                                        );
                                      },
                                      20,
                                      20,
                                    ),
                                messageModel.userRequestDocument != null ||
                                        messageModel.messageType
                                                .toString()
                                                .toLowerCase() ==
                                            "audio"
                                    ? SizedBox()
                                    : _menuItem(
                                      AssetsImage.copyIcon,
                                      "Copy",
                                      () {
                                        messageModel.messageType == "contact"
                                            ? copyToClipboard(
                                              context: context,
                                              text:
                                                  messageModel
                                                      .contacts![0]
                                                      .phone,
                                              message: "Contact saved",
                                            )
                                            : Clipboard.setData(
                                              ClipboardData(text: message),
                                            );
                                        Navigator.pop(context);
                                      },
                                      20,
                                      20,
                                    ),
                                !isEditable(messageModel.createdAt)
                                    ? SizedBox()
                                    : messageModel.userRequestDocument !=
                                            null ||
                                        messageModel.messageType
                                                .toString()
                                                .toLowerCase() ==
                                            "audio"
                                    ? SizedBox()
                                    : messageModel.fileData != null ||
                                        messageModel.messageType == "contact"
                                    ? SizedBox()
                                    : _menuItem(
                                      AssetsImage.editIconSvg,
                                      "Edit",
                                      () {
                                        Navigator.pop(
                                          navigatorGlobalKey
                                              .currentState!
                                              .context,
                                        );
                                        controller.EditMessage(
                                          message,
                                          controller
                                              .messageChatList[labelIndex]
                                              .messages[index]
                                              .id
                                              .toString(),
                                        );
                                      },
                                      20,
                                      20,
                                    ),
                                _menuItem(
                                  AssetsImage.pinSvg,

                                  controller
                                              .messageChatList[labelIndex]
                                              .messages[index]
                                              .isPinned ==
                                          1
                                      ? "Unpin"
                                      : "Pin",
                                  () {
                                    if (controller
                                            .messageChatList[labelIndex]
                                            .messages[index]
                                            .isPinned ==
                                        1) {
                                      controller.unPinFunction(
                                        messageModel.chatId.toString(),
                                        messageModel.id.toString(),
                                        labelIndex,
                                        index,
                                      );
                                    } else {
                                      _showBottomSheet(
                                        context,
                                        widget: Container(
                                          height: 240,
                                          padding: EdgeInsets.only(
                                            left: 16,
                                            right: 16,
                                            top: 10,
                                            bottom: 10,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisSize: MainAxisSize.min,
                                            // Important to wrap content tightly
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Expanded(
                                                    flex: 2,
                                                    child:
                                                        SizedBox(), // Matches text flex:2
                                                  ),
                                                  Expanded(
                                                    flex: 3,
                                                    child: AppText(
                                                      text: "Pin Message",
                                                      textSize: 17.0,
                                                      lineHeight: 1.3,
                                                      style:
                                                          AppTextStyle.medium,
                                                      color: Color(0xff414141),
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

                                              CommonBoxShadowWidget(
                                                cPadding: EdgeInsets.only(
                                                  left: 15,
                                                  right: 15,
                                                  bottom: 1,
                                                  top: 10,
                                                ),
                                                cMargin: EdgeInsets.only(
                                                  top: 5,
                                                ),
                                                color:
                                                    Theme.of(
                                                          navigatorGlobalKey
                                                              .currentState!
                                                              .context,
                                                        )
                                                        .colorScheme
                                                        .primaryContainer,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SizedBox(
                                                      height: 30,
                                                      child: TextButton(
                                                        style: TextButton.styleFrom(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          // Removes all padding
                                                          minimumSize: Size(
                                                            10,
                                                            10,
                                                          ),
                                                          // Removes minimum size constraints
                                                          tapTargetSize:
                                                              MaterialTapTargetSize
                                                                  .shrinkWrap, // Shrinks tap target size
                                                        ),
                                                        onPressed: () {
                                                          Navigator.pop(
                                                            navigatorGlobalKey
                                                                .currentState!
                                                                .context,
                                                          );
                                                          controller
                                                              .pinFunction(
                                                                messageModel
                                                                    .chatId
                                                                    .toString(),
                                                                messageModel.id
                                                                    .toString(),
                                                                labelIndex,
                                                                index,
                                                                "24",
                                                              );
                                                        },
                                                        child: AppText(
                                                          text: "24 Hours",

                                                          textSize: 16.0,
                                                        ),
                                                      ),
                                                    ),
                                                    Divider(),
                                                    SizedBox(
                                                      height: 30,
                                                      child: TextButton(
                                                        style: TextButton.styleFrom(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          // Removes all padding
                                                          minimumSize: Size(
                                                            0,
                                                            0,
                                                          ),
                                                          // Removes minimum size constraints
                                                          tapTargetSize:
                                                              MaterialTapTargetSize
                                                                  .shrinkWrap, // Shrinks tap target size
                                                        ),

                                                        onPressed: () {
                                                          Navigator.pop(
                                                            navigatorGlobalKey
                                                                .currentState!
                                                                .context,
                                                          );
                                                          controller
                                                              .pinFunction(
                                                                messageModel
                                                                    .chatId
                                                                    .toString(),
                                                                messageModel.id
                                                                    .toString(),
                                                                labelIndex,
                                                                index,
                                                                "7",
                                                              );
                                                        },
                                                        child: AppText(
                                                          text: "7 Days",

                                                          textSize: 16.0,
                                                        ),
                                                      ),
                                                    ),
                                                    Divider(),
                                                    SizedBox(
                                                      height: 30,
                                                      child: TextButton(
                                                        style: TextButton.styleFrom(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          // Removes all padding
                                                          minimumSize: Size(
                                                            0,
                                                            0,
                                                          ),
                                                          // Removes minimum size constraints
                                                          tapTargetSize:
                                                              MaterialTapTargetSize
                                                                  .shrinkWrap, // Shrinks tap target size
                                                        ),

                                                        onPressed: () {
                                                          Navigator.pop(
                                                            navigatorGlobalKey
                                                                .currentState!
                                                                .context,
                                                          );
                                                          controller
                                                              .pinFunction(
                                                                messageModel
                                                                    .chatId
                                                                    .toString(),
                                                                messageModel.id
                                                                    .toString(),
                                                                labelIndex,
                                                                index,
                                                                "30",
                                                              );
                                                        },
                                                        child: AppText(
                                                          text: "30 Days",

                                                          textSize: 16.0,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }
                                  },

                                  20,
                                  20,
                                ),
                                _menuItem(
                                  AssetsImage.markPng,
                                  controller
                                              .messageChatList[labelIndex]
                                              .messages[index]
                                              .isStarred ==
                                          1
                                      ? "Unmark Message"
                                      : "Mark Message",
                                  () {
                                    controller.starFunction(
                                      messageModel.chatId.toString(),
                                      messageModel.id.toString(),
                                      labelIndex,
                                      index,
                                    );
                                  },
                                  20,
                                  20,
                                ),

                                _menuItem(
                                  AssetsImage.deleteIcon,
                                  "Delete",
                                  () {
                                    _showBottomSheet(
                                      context,
                                      widget: Container(
                                        height:
                                            !isEditable(messageModel.createdAt)
                                                ? 170
                                                : 220,
                                        padding: EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          // Important to wrap content tightly
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child:
                                                      SizedBox(), // Matches text flex:2
                                                ),
                                                Expanded(
                                                  flex: 3,
                                                  child: AppText(
                                                    text: "Delete Message",
                                                    textSize: 17.0,
                                                    lineHeight: 1.3,
                                                    style: AppTextStyle.medium,
                                                    color: Color(0xff414141),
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
                                            !isEditable(messageModel.createdAt)
                                                ? SizedBox()
                                                : commonVerticalSpace(0.01),
                                            !isEditable(messageModel.createdAt)
                                                ? SizedBox()
                                                : SizedBox(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width,
                                                  height: AppStyle.heightButton,
                                                  child: ElevatedButton(
                                                    style: ButtonStyle(
                                                      backgroundColor:
                                                          WidgetStateProperty.all(
                                                            AppColors.redColor,
                                                          ),
                                                    ),
                                                    onPressed: () {
                                                      Navigator.pop(
                                                        navigatorGlobalKey
                                                            .currentState!
                                                            .context,
                                                      );
                                                      controller.deleteEveryone(
                                                        messageModel.chatId
                                                            .toString(),
                                                        messageModel.id
                                                            .toString(),
                                                        labelIndex,
                                                        index,
                                                      );
                                                    },
                                                    child: Text(
                                                      "Delete for everyone",
                                                      style: Theme.of(context)
                                                          .elevatedButtonTheme
                                                          .style
                                                          ?.textStyle
                                                          ?.resolve({}),
                                                    ),
                                                  ),
                                                ),
                                            commonVerticalSpace(0.01),

                                            // TextButton(
                                            //       style: TextButton.styleFrom(
                                            //         padding: EdgeInsets.zero,
                                            //         // Removes all padding
                                            //         minimumSize: Size(10, 10),
                                            //         // Removes minimum size constraints
                                            //         tapTargetSize:
                                            //             MaterialTapTargetSize
                                            //                 .shrinkWrap, // Shrinks tap target size
                                            //       ),
                                            //       onPressed: () {
                                            //         Navigator.pop(
                                            //           navigatorGlobalKey
                                            //               .currentState!
                                            //               .context,
                                            //         );
                                            //         controller.deleteEveryone(
                                            //           messageModel.chatId
                                            //               .toString(),
                                            //           messageModel.id.toString(),
                                            //           labelIndex,
                                            //           index,
                                            //         );
                                            //       },
                                            //       child: AppText(
                                            //         text: "Delete for everyone",
                                            //         color: AppColors.redColor,
                                            //         textSize: 16.0,
                                            //       ),
                                            //     ),
                                            SizedBox(
                                              width:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width,
                                              height: AppStyle.heightButton,
                                              child: ElevatedButton(
                                                onPressed: () {
                                                  Navigator.pop(
                                                    navigatorGlobalKey
                                                        .currentState!
                                                        .context,
                                                  );
                                                  controller.singleDelete(
                                                    messageModel.chatId
                                                        .toString(),
                                                    messageModel.id.toString(),
                                                    labelIndex,
                                                    index,
                                                  );
                                                },
                                                child: Text(
                                                  "Delete Message",
                                                  style: Theme.of(context)
                                                      .elevatedButtonTheme
                                                      .style
                                                      ?.textStyle
                                                      ?.resolve({}),
                                                ),
                                              ),
                                            ),

                                            commonVerticalSpace(0.02),
                                          ],
                                        ),
                                      ),
                                    );
                                    //
                                  },
                                  20,
                                  20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // // 3. MENU - Fixed width
                      // SizedBox(height: 4),  // Minimal spacing
                      // Container(
                      //   width: 170,
                      //   padding: EdgeInsets.only(left: 5, right: 5),
                      //   decoration: BoxDecoration(
                      //     color: Theme.of(context).colorScheme.surface,
                      //     borderRadius: BorderRadius.circular(8),
                      //   ),
                      //   child: Column(
                      //     crossAxisAlignment: CrossAxisAlignment.start,
                      //     mainAxisSize: MainAxisSize.min,
                      //     children: [
                      //       _menuItem(AssetsImage.replyIcon, "Reply", () {
                      //         controller.replayFunction(messageModel.chatId.toString(), messageModel.id.toString(), labelIndex, index, message, messageModel);
                      //       }, 20, 20),
                      //       // ... rest of your menu items
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
        ),
      );
    },
  );
}

Future<void> replyChatMessageReaction(
  BuildContext context,
  String message,
  AlignmentGeometry alignment,
  ConversationMessageController controller,
  MessageModel messageModel,
  labelIndex,
  index,
  bool value,
) {
  {
    return showDialog(
      context: context,
      barrierColor: Theme.of(context).colorScheme.background.withOpacity(0.8),
      builder: (BuildContext context) {
        return Align(
          alignment: alignment,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min, // ✅ Tight column
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. EMOJI ROW - Fixed width
                Container(
                  margin: EdgeInsets.only(bottom: 4), // Minimal spacing
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(5),
                      topRight: Radius.circular(5),
                      bottomLeft: Radius.circular(5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children:
                        ['❤️', '😂', '😮', '😢', '👍', '👎', '+'].map((emoji) {
                          return GestureDetector(
                            onTap: () {
                              if (emoji == "+") {
                                Navigator.pop(context);
                                _showFullPicker(
                                  controller,
                                  messageModel.id.toString(),
                                );
                              } else {
                                Navigator.pop(context);
                                controller.setReactMessage(
                                  messageModel.id.toString(),
                                  emoji,
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ),

                // 2. MESSAGE - NO HEIGHT, NO WIDTH, NO MARGINS
                Container(
                  padding: const EdgeInsets.all(8.0),
                  margin: const EdgeInsets.only(
                    left: 0,
                    top: 0,
                    right: 10,
                    bottom: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppStyle.borderRadiusButton),
                    ),
                  ),
                  child: Material(
                    child: _buildMessageBody(
                      messageModel,
                      labelIndex,
                      index,
                      controller,
                      false,
                      true,
                    ),
                  ),
                ),
                // Align(
                //   alignment: alignment,
                //   child: Container(
                //     height:
                //         messageModel.messageType.toLowerCase() == "audio"
                //             ? 80
                //             : messageModel.userRequestDocument != null
                //             ? 200
                //             : null,
                //     width:
                //         messageModel.messageType.toLowerCase() == "audio" ||
                //                 messageModel.userRequestDocument != null
                //             ? MediaQuery.of(context).size.width / 1
                //             : null,
                //
                //     margin: const EdgeInsets.only(left: 0, top: 5, bottom: 5),
                //     decoration: BoxDecoration(
                //       color: Theme.of(context).colorScheme.surface,
                //       borderRadius: const BorderRadius.all(
                //         Radius.circular(5),
                //       ),
                //     ),
                //     child: Material(
                //       child: Padding(
                //         padding: const EdgeInsets.all(8.0),
                //         child: _buildMessageBody(
                //           messageModel,
                //           labelIndex,
                //           index,
                //           controller,
                //           value,
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
                Align(
                  widthFactor: 2,
                  alignment: alignment,
                  child: Material(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    borderRadius: BorderRadius.circular(8),
                    elevation: 0,
                    child: Container(
                      alignment: Alignment.centerRight,
                      color: Theme.of(context).colorScheme.surface,
                      padding: EdgeInsets.only(left: 5, right: 5),

                      width: 170,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _menuItem(
                            AssetsImage.replyIcon,
                            "Reply",
                            () {
                              controller.replayFunction(
                                messageModel.chatId.toString(),
                                messageModel.id.toString(),
                                labelIndex,
                                index,
                                message,
                                messageModel,
                              );
                            },
                            20,
                            20,
                          ),
                          messageModel.userRequestDocument != null
                              ? SizedBox()
                              : _menuItem(
                                AssetsImage.forwardIcon,
                                "Forward",
                                () {
                                  Navigator.pop(context);
                                  controller.setForwardValue(true);
                                  controller.setForwardMessage(
                                    labelIndex,
                                    index,
                                  );
                                },
                                20,
                                20,
                              ),
                          messageModel.userRequestDocument != null ||
                                  messageModel.messageType
                                          .toString()
                                          .toLowerCase() ==
                                      "audio" ||
                                  messageModel.messageType == "property_detail"
                              ? SizedBox()
                              : _menuItem(
                                AssetsImage.copyIcon,
                                "Copy",
                                () {
                                  messageModel.messageType == "contact"
                                      ? copyToClipboard(
                                        context: context,
                                        text: messageModel.contacts![0].phone,
                                        message: "Contact saved",
                                      )
                                      : Clipboard.setData(
                                        ClipboardData(text: message),
                                      );
                                  Navigator.pop(context);
                                },
                                20,
                                20,
                              ),

                          _menuItem(
                            AssetsImage.pinSvg,

                            controller
                                        .messageChatList[labelIndex]
                                        .messages[index]
                                        .isPinned ==
                                    1
                                ? "Unpin"
                                : "Pin",
                            () {
                              if (controller
                                      .messageChatList[labelIndex]
                                      .messages[index]
                                      .isPinned ==
                                  1) {
                                controller.unPinFunction(
                                  messageModel.chatId.toString(),
                                  messageModel.id.toString(),
                                  labelIndex,
                                  index,
                                );
                              } else {
                                _showBottomSheet(
                                  context,
                                  widget: Container(
                                    height: 240,
                                    padding: EdgeInsets.only(
                                      left: 16,
                                      right: 16,
                                      top: 10,
                                      bottom: 10,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      // Important to wrap content tightly
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child:
                                                  SizedBox(), // Matches text flex:2
                                            ),
                                            Expanded(
                                              flex: 3,
                                              child: AppText(
                                                text: "Pin Message",
                                                textSize: 17.0,
                                                lineHeight: 1.3,
                                                style: AppTextStyle.medium,
                                                color: Color(0xff414141),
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

                                        CommonBoxShadowWidget(
                                          cPadding: EdgeInsets.only(
                                            left: 15,
                                            right: 15,
                                            bottom: 1,
                                            top: 10,
                                          ),
                                          cMargin: EdgeInsets.only(top: 5),
                                          color:
                                              Theme.of(
                                                navigatorGlobalKey
                                                    .currentState!
                                                    .context,
                                              ).colorScheme.primaryContainer,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              SizedBox(
                                                height: 30,
                                                child: TextButton(
                                                  style: TextButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    // Removes all padding
                                                    minimumSize: Size(10, 10),
                                                    // Removes minimum size constraints
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap, // Shrinks tap target size
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pop(
                                                      navigatorGlobalKey
                                                          .currentState!
                                                          .context,
                                                    );
                                                    controller.pinFunction(
                                                      messageModel.chatId
                                                          .toString(),
                                                      messageModel.id
                                                          .toString(),
                                                      labelIndex,
                                                      index,
                                                      "24",
                                                    );
                                                  },
                                                  child: AppText(
                                                    text: "24 Hours",

                                                    textSize: 16.0,
                                                  ),
                                                ),
                                              ),
                                              Divider(),
                                              SizedBox(
                                                height: 30,
                                                child: TextButton(
                                                  style: TextButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    // Removes all padding
                                                    minimumSize: Size(0, 0),
                                                    // Removes minimum size constraints
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap, // Shrinks tap target size
                                                  ),

                                                  onPressed: () {
                                                    Navigator.pop(
                                                      navigatorGlobalKey
                                                          .currentState!
                                                          .context,
                                                    );
                                                    controller.pinFunction(
                                                      messageModel.chatId
                                                          .toString(),
                                                      messageModel.id
                                                          .toString(),
                                                      labelIndex,
                                                      index,
                                                      "7",
                                                    );
                                                  },
                                                  child: AppText(
                                                    text: "7 Days",

                                                    textSize: 16.0,
                                                  ),
                                                ),
                                              ),
                                              Divider(),
                                              SizedBox(
                                                height: 30,
                                                child: TextButton(
                                                  style: TextButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    // Removes all padding
                                                    minimumSize: Size(0, 0),
                                                    // Removes minimum size constraints
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap, // Shrinks tap target size
                                                  ),

                                                  onPressed: () {
                                                    Navigator.pop(
                                                      navigatorGlobalKey
                                                          .currentState!
                                                          .context,
                                                    );
                                                    controller.pinFunction(
                                                      messageModel.chatId
                                                          .toString(),
                                                      messageModel.id
                                                          .toString(),
                                                      labelIndex,
                                                      index,
                                                      "30",
                                                    );
                                                  },
                                                  child: AppText(
                                                    text: "30 Days",

                                                    textSize: 16.0,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }
                            },

                            20,
                            20,
                          ),
                          _menuItem(
                            AssetsImage.markPng,
                            controller
                                        .messageChatList[labelIndex]
                                        .messages[index]
                                        .isStarred ==
                                    1
                                ? "Unmark Message"
                                : "Mark Message",
                            () {
                              controller.starFunction(
                                messageModel.chatId.toString(),
                                messageModel.id.toString(),
                                labelIndex,
                                index,
                              );
                            },
                            20,
                            20,
                          ),

                          _menuItem(
                            AssetsImage.deleteIcon,
                            "Delete",
                            () {
                              _showBottomSheet(
                                context,
                                widget: Container(
                                  height: 170,
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    // Important to wrap content tightly
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child:
                                                SizedBox(), // Matches text flex:2
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: AppText(
                                              text: "Delete Message",
                                              textSize: 17.0,
                                              lineHeight: 1.3,
                                              style: AppTextStyle.medium,
                                              color: Color(0xff414141),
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
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width,
                                        height: AppStyle.heightButton,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            Navigator.pop(
                                              navigatorGlobalKey
                                                  .currentState!
                                                  .context,
                                            );
                                            controller.singleDelete(
                                              messageModel.chatId.toString(),
                                              messageModel.id.toString(),
                                              labelIndex,
                                              index,
                                            );
                                          },
                                          child: Text(
                                            "Delete Message",
                                            style: Theme.of(context)
                                                .elevatedButtonTheme
                                                .style
                                                ?.textStyle
                                                ?.resolve({}),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                              //
                            },
                            20,
                            20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget _menuItem(
  String icon,
  String label,
  VoidCallback onTap,
  double width,
  double height,
) {
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            width: width,
            height: height,
            child: SvgPicture.asset(
              icon,

              color:
                  label.contains("Delete")
                      ? AppColors.redColor
                      : Theme.of(
                        navigatorGlobalKey.currentState!.context,
                      ).iconTheme.color,
            ),
          ),
          commonHorizontalSpace(0.02),
          AppText(
            text: label,
            textSize: 12.3,
            lineHeight: 1.3,
            maxlines: 1,

            style: AppTextStyle.regular,
            color: label.contains("Delete") ? AppColors.redColor : null,
          ),
        ],
      ),
    ),
  );
}

Widget _buildMessageBody(
  MessageModel messageModel,
  labelIndex,
  index,
  ConversationMessageController controller,
  bool value,
  bool isReceiver,
) {
  if (messageModel.fileData != null && messageModel.messageType != "audio") {
    return SizedBox(
      width: 400,
      height: 200,
      child: PhotoTextMessageCard(
        fileName: messageModel.fileData!.fileName,
        imageUrl: messageModel.fileData!.fileUrl,
        filetype: messageModel.fileData?.fileType ?? "",
        name: messageModel.fileData?.fileName ?? "",
        content: messageModel.content,
        sender: isReceiver==false?true:false,
      ),
    );
  }

  if (messageModel.messageType == "audio") {
    return _buildAudioPlayer(messageModel, value);
  }
  if (messageModel.messageType == "contact") {
    return ContactMessageComponent(
      name: messageModel.contacts![0].name,
      image: messageModel.contacts![0].name,
      email: messageModel.contacts![0].email,
      phone: messageModel.contacts![0].phone,
      isSender: isReceiver==false?true:false,
      reaction: true,

    );
  }
  if (messageModel.messageType == "property_detail") {
    return PropertyDetailComponent(
      bed: messageModel.property?.beds.toString() ?? "0",
      bath: messageModel.property?.baths.toString() ?? "0",
      squareFootageMin: messageModel.property?.squareFootage.toString() ?? "0",
      price: messageModel.property?.price ?? "0",
      address: messageModel.property?.address.toString() ?? "0",
      like: messageModel.property?.like ?? false,
      propertyMedia: messageModel.property?.media ?? [],
    );
  }
  if (messageModel.userRequestDocument != null &&
      messageModel.userRequestDocument!.userRequestDocumentItems.isNotEmpty) {
    return IgnorePointer(
      ignoring: isReceiver,
      child: RequestDocumentsCard(
        isColor: true,
        index: index,
        isUpload: isReceiver,
        labelIndex: labelIndex,
      ),
    );
  }

  // Text + Forward label
  Widget textContent = Padding(
    padding: EdgeInsets.fromLTRB(8, 5, 8, 5),
    child: AppText(
      text: messageModel.content,
      style: AppTextStyle.regular,
      textSize: 14.0,
      maxlines: 10,

      lineHeight: 1.5,
    ),
  );

  if (messageModel.forwardedFromMessageId != null) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: AppText(
            text: "Forward",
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

Widget _buildAudioPlayer(MessageModel msg, bool value) => Padding(
  padding: EdgeInsets.fromLTRB(8, 10, 8, 10),
  child: BubbleNormalAudio(
    isAudio: true,
    isSender: value,
    audioUrl: "https://www.soundjay.com/misc/sounds/bell-ringing-05.mp3",
    // From your API data
  ),
);

void _showBottomSheet(BuildContext context, {required widget}) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return widget;
    },
  );
}

void _showFullPicker(
  ConversationMessageController controller,
  String messageId,
) {
  showModalBottomSheet(
    context: navigatorGlobalKey.currentState!.context,
    isScrollControlled: true, // Essential for iOS/Android consistency
    backgroundColor: Colors.transparent,
    builder:
        (context) => Container(
          height: MediaQuery.of(context).size.height * 0.4, // Dynamic height
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: EmojiPicker(
            onEmojiSelected: (Category? category, Emoji emoji) {
              Navigator.pop(context);
              controller.setReactMessage(messageId.toString(), emoji.emoji);
            },
            config: Config(
              checkPlatformCompatibility: true,

              // WhatsApp emoji styling
              emojiTextStyle: TextStyle(
                fontSize: 28,
                fontFamily: 'Noto Color Emoji',
              ),

              // Remove customSearchIcon (no search)

              // Emoji grid - WhatsApp spacing
              emojiViewConfig: EmojiViewConfig(
                emojiSizeMax: Platform.isIOS ? 30 * 1.2 : 28,
                columns: Platform.isIOS ? 9 : 8,
                gridPadding: EdgeInsets.all(4),
              ),

              // WhatsApp category tabs
              categoryViewConfig: CategoryViewConfig(
                backgroundColor: Color(0xFFF0F2F5),
                iconColorSelected: Color(0xFF075E54),
                indicatorColor: Color(0xFF075E54),
              ),

              // WhatsApp bottom bar - NO SEARCH
              bottomActionBarConfig: BottomActionBarConfig(
                backgroundColor: Color(0xFFF0F2F5),
                buttonColor: Color(0xFF075E54),
                buttonIconColor: Colors.white,
                showSearchViewButton: false, // Hides search button
              ),
            ),
          ),
        ),
  );
}
