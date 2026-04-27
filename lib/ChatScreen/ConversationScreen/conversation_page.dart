import 'dart:convert';
import 'dart:io';
import 'package:idx_client_app/AppUtils/app_style.dart';
import 'package:idx_client_app/CommonWidget/common_svg_picture_widget.dart';

import 'package:idx_client_app/video_thumbnail_url.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../ChatScreen/MessageCompoment/simple_text_message.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../../Model/ChatModel/single_chat_profile_response_model.dart';
import '../../ShinnerLoader/conversation_loading_item.dart';
import '../../VideoCallScreen/call_helper.dart';
import '../../helper/date_helper.dart';
import '../../AppUtils/app_export_file.dart';

import '../../helper/avatar_color_generator.dart';
import '../Controller/conversation_message_controller.dart';
import '../MessageCompoment/audio_component_page.dart';
import '../MessageCompoment/own_messgae_card.dart';
import '../MessageCompoment/reply_message_compoment.dart';
import 'chat_image_message_component.dart';
import 'chat_message_reaction.dart';

enum RecordState { idle, recording, paused }

class ConversationPage extends StatefulWidget {
  ChatModel? chatModel;
  int? groupId, chatId, isLeftGroup;
  bool isOnline;
  bool block, isGroup;

  /// Optional — when opening this chat as a redirect/deep-link to a
  /// specific message (e.g. notification tap, search result, shared
  /// message link), the target message ID is passed here. After the
  /// initial page-1 load finishes, the chat scrolls to and briefly
  /// highlights this message via `scrollToMessageById`, which:
  ///   * Tries the local list first (covered by the 5-page prefetch).
  ///   * Falls back to the server's targeted-search endpoint to load
  ///     the page containing the target.
  ///   * Briefly highlights the message so the user sees the target.
  /// Ignored if null / empty.
  final String? highlightMessageId;

  ConversationPage({
    super.key,
    required this.groupId,
    required this.chatId,
    required this.isOnline,
    required this.block,
    required this.chatModel,
    required this.isGroup,
    required this.isLeftGroup,
    this.highlightMessageId,
  });

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  late final ScrollController _scrollController; // ✅ Single, local controller

  @override
  void initState() {
    _scrollController = ScrollController(); // ✅ Create once
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Capture the controller BEFORE any await — context is unsafe
      // across async gaps.
      final controller = context.read<ConversationMessageController>();
      controller.reset();
      await controller.initCallApi(
        widget.chatModel!,
        widget.chatId ?? -1,
        widget.groupId ?? 0,
        widget.isOnline,
        _scrollController,
        widget.isLeftGroup ?? 0,
      );

      // Scroll-to-message flow: when this chat was opened to promote
      // or redirect to a specific message, load the page containing
      // it, scroll to it, and briefly highlight it. Page 1 is already
      // rendered from `initCallApi` above; `scrollToMessageById` checks
      // the local list first, and if the target isn't in the prefetched
      // window it hits the server's targeted-search endpoint to fetch
      // the page containing the message. `_scrollToMessage` inside
      // handles the scroll + 1.5s highlight.
      final target = widget.highlightMessageId;
      if (mounted && target != null && target.isNotEmpty) {
        // A brief wait lets the just-built ListView settle before we
        // start driving scroll — otherwise the first frame's extents
        // are stale and the initial positioning lands off-target.
        await Future.delayed(const Duration(milliseconds: 100));
        if (mounted) {
          await controller.scrollToMessageById(target);
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose(); // ✅ Proper cleanup
    // TODO: implement dispose
    navigatorGlobalKey.currentContext!
        .read<ConversationMessageController>()
        .leaveRoom();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).colorScheme.secondaryFixed,

      // resizeToAvoidBottomInset: false,
      // assign true
      // bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBarBoxDecoration(
        height:
            context.watch<ConversationMessageController>().pinChatList.isEmpty
                ? 56
                : context.watch<ConversationMessageController>().isSearch ==
                    true
                ? 65
                : 95,

        appBarChild: Consumer<ConversationMessageController>(
          builder:
              (context, controller, child) =>
                  controller.isSearch == true
                      ? AppBar(
                        elevation: 0,
                        leadingWidth: 0.0,
                        titleSpacing: 0.0,
                        automaticallyImplyLeading: false,
                        title: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            commonHorizontalSpace(0.02),
                            iconArrowButton(context, () {
                              controller.arrowClose(context);
                            }),
                            Expanded(
                              // Isolated search widget — does NOT rebuild
                              // when socket messages trigger notifyListeners
                              child: _ChatSearchField(controller: controller),
                            ),
                          ],
                        ),
                      )
                      : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppBar(
                            actionsPadding: EdgeInsets.only(bottom: 5),

                            leadingWidth: 0.0,
                            titleSpacing: 0.0,
                            automaticallyImplyLeading: false,

                            title: InkWell(
                              onTap:
                                  () => _navigateToProfile(context, controller),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                // Clean edge padding
                                child: Row(
                                  children: [
                                    // Left arrow button (fixed width)
                                    iconArrowButton(context, () {
                                      controller.arrowClose(context);
                                    }),
                                    // CENTERED profile section with proper flex
                                    Expanded(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          commonHorizontalSpace(0.035),
                                          _buildAvatar(
                                            controller.chatModel ??
                                                widget.chatModel!,
                                            controller.chatGroupId,
                                          ),
                                          SizedBox(width: 12),
                                          Expanded(
                                            child: _buildProfileInfo(
                                              controller,
                                              widget.isGroup,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            actions:
                                controller.isForward
                                    ? [_buildCancelForward(controller)]
                                    : _buildChatActions(controller),
                          ),

                          controller.pinChatList.isEmpty
                              ? SizedBox()
                              : SizedBox(
                                width: double.infinity,
                                height: 35,
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  itemCount:
                                      controller.pinChatList.isEmpty ? 0 : 1,

                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                      onTap: () {
                                        controller.setPinChatValue(index);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          left: 28,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 4,
                                              height: 25,
                                              decoration: BoxDecoration(
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).primaryColor,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                            commonHorizontalSpace(0.02),
                                            SvgPicture.asset(
                                              AssetsImage.pinSvg,
                                              color:
                                                  Theme.of(
                                                    context,
                                                  ).iconTheme.color,
                                              width: 16,
                                              height: 16,
                                            ),
                                            commonHorizontalSpace(0.015),
                                            Expanded(
                                              child: AppText(
                                                text:
                                                    controller
                                                                .pinChatList[controller
                                                                    .indexPin]
                                                                .messageType ==
                                                            "property_detail"
                                                        ? "Share Property"
                                                        : controller
                                                                    .pinChatList[controller
                                                                        .indexPin]
                                                                    .fileData ==
                                                                null ||
                                                            controller
                                                                    .pinChatList[controller
                                                                        .indexPin]
                                                                    .messageType ==
                                                                "audio"
                                                        ? controller
                                                            .pinChatList[controller
                                                                .indexPin]
                                                            .content
                                                            .toString()
                                                        : controller
                                                                .pinChatList[controller
                                                                    .indexPin]
                                                                .fileData
                                                                ?.fileUrl ??
                                                            "Media",

                                                maxlines: 1,
                                                textSize: 14.0,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                        ],
                      ),
        ),
      ),

      body: Consumer<ConversationMessageController>(
        builder: (context, controller, child) {
          // if (controller.messageChatList.isNotEmpty &&
          //     controller.scrollStop == false) {
          //   Future.delayed(Duration(seconds: 1), () {
          //     _scrollController.animateTo(
          //       _scrollController.position.maxScrollExtent,
          //       duration: Duration(milliseconds: 500),
          //       curve: Curves.fastOutSlowIn,
          //     );
          //   });
          // }

          if (controller.loading) {
            return ConversationLoadingItem();
          } else {
            return Column(
              children: [
                controller.messageChatList.isEmpty
                    ? Expanded(
                      child: Column(
                        children: [
                          commonVerticalSpace(0.3),
                          Center(
                            child: AppText(
                              text: "No Record Found",
                              // ✅ msgIndex
                              textSize: 18.0,
                              style: AppTextStyle.title,
                            ),
                          ),
                        ],
                      ),
                    )
                    : Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        reverse: true,
                        itemCount:
                            controller.messageChatList.length +
                            (controller.pagination ? 1 : 0),

                        padding: EdgeInsets.only(left: 10, right: 10),
                        itemBuilder: (context, index) {
                          // ✅ FIXED: Loader ONLY at index 0 during pagination
                          if (controller.pagination && index == 0) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          // ✅ FIXED: Safe index calculation
                          final msgIndex =
                              controller.pagination ? index - 1 : index;

                          // ✅ Safety check
                          if (msgIndex >= controller.messageChatList.length ||
                              msgIndex < 0 ||
                              controller.messageChatList.isEmpty) {
                            return SizedBox.shrink();
                          }

                          return Column(
                            children: [
                              commonVerticalSpace(0.01),
                              AppText(
                                text:
                                    controller.messageChatList[msgIndex].label,
                                // ✅ msgIndex
                                textSize: 12.0,
                              ),
                              commonVerticalSpace(0.015),
                              ListView.builder(
                                shrinkWrap: true,

                                padding: EdgeInsets.zero,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount:
                                    controller
                                        .messageChatList[msgIndex]
                                        .messages
                                        .length,
                                // ✅ msgIndex
                                itemBuilder: (context, i) {
                                  final msg =
                                      controller
                                          .messageChatList[msgIndex]
                                          .messages[i];
                                  // Ensure every message has a GlobalKey so
                                  // _scrollToMessage can use ensureVisible.
                                  msg.messageKey ??= GlobalKey();

                                  if (msg.senderId ==
                                      PrefUtils().getUserModel()!.profile!.id) {
                                    return Container(
                                      key: msg.messageKey,
                                      child: OwnMessageCard(
                                        nameAuthor:
                                            "${(controller.chatModel ?? widget.chatModel)?.firstName?.trim()} ${(controller.chatModel ?? widget.chatModel)?.lastName?.trim()}",
                                        isGroup: widget.isGroup,
                                        // ✅ msgIndex
                                        message:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .content,
                                        // ✅ msgIndex
                                        time:
                                            controller.isTimeStamp
                                                ? DateHelper.getTimeHHMMA(
                                                  controller
                                                      .messageChatList[msgIndex]
                                                      .messages[i]
                                                      .createdAt
                                                      .toUtc()
                                                      .toLocal(),
                                                ) // ✅ msgIndex
                                                : "",
                                        highlightColor:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .messageType
                                                .toLowerCase() ==
                                            "link",
                                        // ✅ msgIndex
                                        authorName:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .replyTo
                                                ?.sender
                                                ?.firstName ??
                                            "",
                                        // ✅ msgIndex
                                        replyMessage:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .replyTo
                                                ?.content ??
                                            "",
                                        // ✅ msgIndex
                                        star:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .isStarred ==
                                            1,
                                        // ✅ msgIndex
                                        pin:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .isPinned ==
                                            1,
                                        // ✅ msgIndex
                                        index: i,
                                        labelIndex: msgIndex,
                                        // ✅ msgIndex
                                        onCLick: () {
                                          if (!controller.otherUserBlock &&
                                              !controller.userBlock) {
                                            controller.isForward
                                                ? controller.setForwardMessage(
                                                  msgIndex,
                                                  i,
                                                ) // ✅ msgIndex
                                                : controller
                                                            .messageChatList[msgIndex]
                                                            .messages[i]
                                                            .messageType !=
                                                        "delete" &&
                                                    controller
                                                            .messageChatList[msgIndex]
                                                            .messages[i]
                                                            .messageType !=
                                                        "call" &&
                                                    !controller
                                                        .messageChatList[msgIndex]
                                                        .messages[i]
                                                        .content
                                                        .contains("event")
                                                ? chatMessageReaction(
                                                  context,
                                                  controller
                                                      .messageChatList[msgIndex]
                                                      .messages[i]
                                                      .content,
                                                  // ✅ msgIndex
                                                  controller
                                                              .messageChatList[msgIndex]
                                                              .messages[i]
                                                              .senderId == // ✅ msgIndex
                                                          PrefUtils()
                                                              .getUserModel()!
                                                              .profile!
                                                              .id
                                                      ? Alignment.centerRight
                                                      : Alignment.centerLeft,
                                                  controller,
                                                  controller
                                                      .messageChatList[msgIndex]
                                                      .messages[i],
                                                  // ✅ msgIndex
                                                  msgIndex,
                                                  // ✅ msgIndex
                                                  i,
                                              true
                                                )
                                                : SizedBox.shrink();
                                          }
                                        },
                                        conversationMessageController:
                                            controller,
                                      ),
                                    );
                                  } else {
                                    return Container(
                                      key: msg.messageKey,
                                      child: ReplyCard(
                                        nameAuthor:
                                            "${(controller.chatModel ?? widget.chatModel)?.firstName?.trim()} ${(controller.chatModel ?? widget.chatModel)?.lastName?.trim()}",
                                        isGroup: widget.isGroup,
                                        // ✅ msgIndex
                                        highlightColor:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .messageType
                                                .toLowerCase() ==
                                            "link",
                                        // ✅ msgIndex
                                        message:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .content,
                                        // ✅ msgIndex
                                        time:
                                            controller.isTimeStamp
                                                ? DateHelper.getTimeHHMMA(
                                                  controller
                                                      .messageChatList[msgIndex]
                                                      .messages[i]
                                                      .createdAt
                                                      .toUtc()
                                                      .toLocal(),
                                                ) // ✅ msgIndex
                                                : "",
                                        replyMessage:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .replyTo
                                                ?.content ??
                                            "",
                                        // ✅ msgIndex
                                        authorName:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .replyTo
                                                ?.sender
                                                ?.firstName ??
                                            "",
                                        // ✅ msgIndex
                                        star:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .isStarred ==
                                            1,
                                        // ✅ msgIndex
                                        pin:
                                            controller
                                                .messageChatList[msgIndex]
                                                .messages[i]
                                                .isPinned ==
                                            1,
                                        // ✅ msgIndex
                                        index: i,
                                        conversationMessageController:
                                            controller,
                                        labelIndex: msgIndex,
                                        // ✅ msgIndex
                                        onCLick: () {
                                          if (!controller.otherUserBlock &&
                                              !controller.userBlock) {
                                            controller.isForward
                                                ? controller.setForwardMessage(
                                                  msgIndex,
                                                  i,
                                                ) // ✅ msgIndex
                                                : controller
                                                            .messageChatList[msgIndex]
                                                            .messages[i]
                                                            .messageType !=
                                                        "delete" &&
                                                    controller
                                                            .messageChatList[msgIndex]
                                                            .messages[i]
                                                            .messageType !=
                                                        "call" &&
                                                    !controller
                                                        .messageChatList[msgIndex]
                                                        .messages[i]
                                                        .content
                                                        .contains("event")
                                                ? replyChatMessageReaction(
                                                  context,
                                                  controller
                                                      .messageChatList[msgIndex]
                                                      .messages[i]
                                                      .content,
                                                  // ✅ msgIndex
                                                  controller
                                                              .messageChatList[msgIndex]
                                                              .messages[i]
                                                              .senderId == // ✅ msgIndex
                                                          PrefUtils()
                                                              .getUserModel()!
                                                              .profile!
                                                              .id
                                                      ? Alignment.centerRight
                                                      : Alignment.centerLeft,
                                                  controller,
                                                  controller
                                                      .messageChatList[msgIndex]
                                                      .messages[i],
                                                  // ✅ msgIndex
                                                  msgIndex,
                                                  // ✅ msgIndex
                                                  i,
                                                  false,
                                                )
                                                : SizedBox.shrink();
                                          }
                                        },
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                commonVerticalSpace(0.005),
                Container(
                  color:
                      controller.isForward
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                  // Replace with your desired color, e.g.,
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom:
                            MediaQuery.of(
                              context,
                            ).viewInsets.bottom, // Keyboard height
                      ),
                      child:
                          controller.isLeftGroup == 1
                              ? _buildLeftGroup(context)
                              : controller.userBlock ||
                                  controller.otherUserBlock
                              ? _buildBlockButtons(context)
                              : _buildActionButtons(context),
                    ),
                    //
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildAvatar(ChatModel model, int? chatGroupId) {
    return Container(
      width: 45,

      // Smaller for AppBar
      height: 45,
      clipBehavior: Clip.hardEdge,
      padding: EdgeInsets.only(top: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AvatarColorGenerator.getColor(model.firstName ?? 'U'),
      ),
      child: NetworkImageWidget(
        imageUrl: model.imageFile?.fileUrl ?? '',
        firstName: model.firstName ?? 'U',
        lastName: model.lastName ?? '',
        fit: BoxFit.cover,
        textSize: 18.0, // Smaller
      ),
    );
  }

  Widget _buildProfileInfo(
    ConversationMessageController controller,
    bool value,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppText(
          text:
              widget.isGroup
                  ? "${(controller.chatModel ?? widget.chatModel)?.firstName?.trim()}"
                  : "${(controller.chatModel ?? widget.chatModel)?.firstName?.trim()} ${(controller.chatModel ?? widget.chatModel)?.lastName?.trim()}" ??
                      'N/A',
          style: AppTextStyle.medium,
          textSize: 16.0,

          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 2),
        _buildStatusText(value, controller),
      ],
    );
  }

  Widget _buildStatusText(
    bool groupId,
    ConversationMessageController controller,
  ) {
    if (groupId == true) {
      return SizedBox.shrink();
    }

    final status =
        controller.isOnline
            ? 'Online'
            : controller.lastSeen == null
            ? 'Offline'
            : DateHelper.getDateEEEMMD(controller.lastSeen.toString());

    return AppText(
      text: status,
      textSize: 12.0,
      style: AppTextStyle.regular,
      lineHeight: 1.2,
    );
  }

  List<Widget> _buildChatActions(ConversationMessageController controller) {
    return [
      IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        // remove 48x48 min size
        style: const ButtonStyle(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap, // tighter hit area
        ),
        onPressed: () => controller.setSearchValue(true),
        icon: Image.asset(
          AssetsImage.searchIcon,
          width: 20,
          height: 20,
          color: Theme.of(context).iconTheme.color,
        ),
      ),
      commonHorizontalSpace(0.022),

      IgnorePointer(
        ignoring:
            controller.userBlock == true ||
                    controller.otherUserBlock == true ||
                    controller.isLeftGroup == 1
                ? true
                : false,
        child: _buildMoreMenu(controller),
      ),
      commonHorizontalSpace(0.04),
    ];
  }

  Widget _buildCancelForward(ConversationMessageController controller) {
    return Padding(
      padding: EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: () => controller.setForwardValue(false),
        child: AppText(
          text: 'Cancel',
          textSize: 16.0,
          style: AppTextStyle.medium,
        ),
      ),
    );
  }

  Widget _buildMoreMenu(ConversationMessageController controller) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.onPrimaryContainer,
      onSelected: (value) => _handleMenuAction(value, controller),
      child: SizedBox(
        width: 44,
        height: 30,
        child: Row(
          mainAxisSize: MainAxisSize.min,

          children: [
            SvgPicture.asset(
              AssetsImage.audioSvg,
              width: 20,
              height: 20,
              fit: BoxFit.contain,
              colorFilter: ColorFilter.mode(
                Theme.of(context).iconTheme.color!,
                BlendMode.srcIn,
              ),
            ),
            Transform.translate(
              offset: const Offset(-4, 0),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
          ],
        ),
      ),
      itemBuilder:
          (context) => [
            PopupMenuItem<String>(
              value: 'audio',
              child: _buildMenuItem('Audio Call', AssetsImage.audioSvg),
            ),
            PopupMenuItem<String>(
              value: 'video',
              child: _buildMenuItem('Video Call', AssetsImage.videoSvg),
            ),
          ],
    );
  }

  // Widget _buildMoreMenu(ConversationMessageController controller) {
  //   return PopupMenuButton<String>(
  //     color: Theme.of(context).colorScheme.onPrimaryContainer,
  //     padding: EdgeInsets.zero,
  //     // remove 48x48 min size
  //     child: Container(
  //       // Custom child removes padding
  //       width: 25, // Exact width needed
  //       height: 30, // Exact height needed
  //       alignment: Alignment.center,
  //       child: Row(
  //         children: [
  //           SvgPicture.asset(
  //             AssetsImage.audioSvg,
  //             width: 20,
  //             height: 20,
  //             color: Theme.of(context).iconTheme.color,
  //           ),
  //           Icon(
  //             // Or your down arrow
  //             Icons.keyboard_arrow_down_rounded,
  //             size: 28,
  //             color: Theme.of(context).iconTheme.color,
  //           ),
  //         ],
  //       ),
  //     ),
  //     onSelected: (value) => _handleMenuAction(value, controller),
  //     itemBuilder:
  //         (context) => [
  //           PopupMenuItem(
  //             value: 'audio',
  //             child: _buildMenuItem('Audio Call', AssetsImage.audioSvg),
  //           ),
  //           PopupMenuItem(
  //             value: 'video',
  //             child: _buildMenuItem('Video Call', AssetsImage.videoSvg),
  //           ),
  //           // Add more items
  //         ],
  //   );
  // }

  Widget _buildMenuItem(String title, String iconPath) {
    return Row(
      children: [
        title.toLowerCase().contains("video call")
            ? SvgPicture.asset(
              iconPath,
              width: 15,
              height: 15,
              color: Theme.of(context).iconTheme.color,
            )
            : SvgPicture.asset(
              iconPath,
              width: 20,
              height: 20,
              color: Theme.of(context).iconTheme.color,
            ),
        SizedBox(width: 12),
        AppText(text: title, textSize: 14.0, style: AppTextStyle.regular),
      ],
    );
  }

  void _navigateToProfile(
    BuildContext context,
    ConversationMessageController controller,
  ) {
    Navigator.pushNamed(
      context,
      chatProfileRoute,
      arguments: {
        'chatId': controller.chatId,
        'otherUserId': controller.chatModel!.id,
        "isMessagePage": false,
      },
    ).then((value) {
      if (value == false) {
        context.read<ConversationMessageController>().initCallApi(
          widget.chatModel!,
          widget.chatId ?? -1,
          widget.groupId ?? 0,
          widget.isOnline,
          _scrollController,
          widget.isLeftGroup ?? 0,
        );
      }
    });
  }

  void _handleMenuAction(
    String value,
    ConversationMessageController controller,
  ) {
    switch (value) {
      case 'audio':
        widget.isGroup
            ? Navigator.pushNamed(
              context,
              participateMemberRoute,
              arguments: {"chatId": widget.chatId},
            ).then((value) {
              if (value != null && value != false) {
                final result = value as Map<String, dynamic>;

                final List<int> groupUserIds = List<int>.from(
                  result["ids"] ?? [],
                );

                final Map<int, GroupMember> idToMember =
                    Map<int, GroupMember>.fromEntries(
                      (result["member"] as List<GroupMember>).map(
                        (m) => MapEntry(m.id, m),
                      ),
                    );

                final List<String> fullNames =
                    groupUserIds.map((id) {
                      final m = idToMember[id];
                      return "${m?.firstName ?? ""} ${m?.lastName ?? ""}"
                          .trim();
                    }).toList();
                CallHelper.startCall(
                  context: context,
                  chatId: widget.chatId ?? 0,
                  otherUserId: 0,
                  otherUserName:
                      "${PrefUtils().getUserModel()?.profile?.firstName} ${PrefUtils().getUserModel()?.profile?.lastName} (Conference Call)",

                  chatGroupId: widget.groupId,
                  groupUserIds: groupUserIds,
                  // all members to call
                  audioOnly: true,

                  otherUserAvatar: widget.chatModel?.image?.fileUrl ?? '',
                );
              }
            })
            : CallHelper.startCall(
              context: context,
              chatId: widget.chatId ?? 0,
              otherUserId: controller.chatModel!.id ?? 0,
              otherUserName:
                  "${widget.chatModel!.firstName} ${widget.chatModel!.lastName}",
              otherUserAvatar: widget.chatModel!.imageFile?.fileUrl ?? "",
              audioOnly: true,
            );

        break;
      case 'video':
        widget.isGroup
            ? Navigator.pushNamed(
              context,
              participateMemberRoute,
              arguments: {"chatId": widget.chatId},
            ).then((value) {
              if (value != null && value != false) {
                final result = value as Map<String, dynamic>;

                final List<int> groupUserIds = List<int>.from(
                  result["ids"] ?? [],
                );

                final Map<int, GroupMember> idToMember =
                    Map<int, GroupMember>.fromEntries(
                      (result["member"] as List<GroupMember>).map(
                        (m) => MapEntry(m.id, m),
                      ),
                    );

                final List<String> fullNames =
                    groupUserIds.map((id) {
                      final m = idToMember[id];
                      return "${m?.firstName ?? ""} ${m?.lastName ?? ""}"
                          .trim();
                    }).toList();
                CallHelper.startCall(
                  context: context,
                  chatId: widget.chatId ?? 0,
                  otherUserId: 0,
                  otherUserName:
                      "${PrefUtils().getUserModel()?.profile?.firstName} ${PrefUtils().getUserModel()?.profile?.lastName} (Conference Call)",

                  chatGroupId: widget.groupId,
                  groupUserIds: groupUserIds,
                  // all members to call
                  audioOnly: false,
                  otherUserAvatar: widget.chatModel?.image?.fileUrl ?? '',
                );
              }
            })
            : CallHelper.startCall(
              context: context,
              chatId: widget.chatId ?? 0,
              otherUserId: controller.chatModel!.id ?? 0,
              otherUserName:
                  "${widget.chatModel!.firstName} ${widget.chatModel!.lastName}",
              otherUserAvatar: widget.chatModel!.imageFile?.fileUrl ?? "",
              audioOnly: false,
            );
        break;
    }
  }

  Widget _buildLeftGroup(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAliasWithSaveLayer,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.background,
      ),
      width: double.maxFinite,
      child: Consumer<ConversationMessageController>(
        builder:
            (context, controller, child) => Container(
              padding: const EdgeInsets.all(15),
              child: AppText(
                text: "This group is no longer available",
                textAlign: TextAlign.center,
                lineHeight: 1.5,
                style: AppTextStyle.medium,
              ),
            ),
      ),
    );
  }

  Widget _buildBlockButtons(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAliasWithSaveLayer,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryFixed,
      ),
      width: double.maxFinite,
      child: Consumer<ConversationMessageController>(
        builder:
            (context, controller, child) => Container(
              padding: const EdgeInsets.all(15),

              child:
                  controller.otherUserBlock == true
                      ? AppText(
                        text: "Blocked by ${widget.chatModel!.firstName}",
                        textAlign: TextAlign.center,
                        lineHeight: 1.5,
                        style: AppTextStyle.medium,
                      )
                      : AppText(
                        text: "Chat is blocked. Unblock to continue messaging.",
                        textAlign: TextAlign.center,
                        lineHeight: 1.5,
                        style: AppTextStyle.medium,
                      ),
            ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Container(
      clipBehavior: Clip.none,
      decoration: BoxDecoration(),
      width: double.maxFinite,
      child: Consumer<ConversationMessageController>(
        builder:
            (context, controller, child) =>
                controller.isForward
                    ? Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(
                              context,
                            ).colorScheme.background.withOpacity(0.1),

                            spreadRadius: 5,

                            offset: Offset(0, -5), // changes position of shadow
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.only(
                        left: 30,
                        right: 30,
                        top: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    selectMemberRoute,
                                  ).then((value) {
                                    if (value != null) {
                                      controller.setForwardSocketMessaage(
                                        value as List<String>,
                                      );
                                    }
                                  });
                                },
                                child: Transform.scale(
                                  scale: 1.0,
                                  child: CommonSvgPictureWidget(
                                    width: 25,
                                    height: 25,
                                    image: AssetsImage.forwardIcon,
                                    color: Theme.of(context).iconTheme.color!,
                                  ),
                                ),
                              ),

                              AppText(
                                text:
                                    " ${controller.forwardList.length} Selected",
                                textSize: 15.0,
                                style: AppTextStyle.regular,
                              ),
                              InkWell(
                                onTap: () {
                                  controller.setShareOutApp();
                                },
                                child: Transform.scale(
                                  scale: 1.1,
                                  child: CommonSvgPictureWidget(
                                    width: 25,
                                    height: 25,
                                    image: AssetsImage.shareIconSVG,
                                    color: Theme.of(context).iconTheme.color!,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          commonVerticalSpace(0.01),
                        ],
                      ),
                    )
                    : controller.isRecording == true
                    ? Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText(
                                text: controller.elapsedText,
                                textSize: 18.0,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(8, 10, 8, 20),
                                  child: BubbleNormalAudio(
                                    isAudio: false,
                                    isSender: false,
                                    audioStop:
                                        controller.timer == null ? false : true,
                                    audioUrl: controller.currentPath ?? "",
                                    // From your API data
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () {
                                controller.deleteFile();
                              },
                              icon: Icon(
                                Icons.delete,
                                color: AppColors.redColor,
                                size: 30,
                              ),
                            ),
                            controller.timer == null
                                ? SizedBox()
                                : IconButton(
                                  onPressed: () {
                                    controller.toggleRecord();
                                  },
                                  icon: Icon(
                                    Icons.stop,
                                    color: AppColors.redColor,
                                    size: 30,
                                  ),
                                ),
                            controller.timer != null
                                ? SizedBox()
                                : IconButton(
                                  onPressed: () {
                                    controller.uploadAudio();
                                  },
                                  icon: Icon(Icons.send),
                                ),
                          ],
                        ),
                      ],
                    )
                    : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Reply message UI - only show if replyMessage is not null or empty
                        if (controller.replayMessageList.isNotEmpty)
                          IntrinsicHeight(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                  width: 7,

                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                commonHorizontalSpace(0.02),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      commonVerticalSpace(0.002),
                                      AppText(
                                        text:
                                            controller
                                                        .replayMessageList[0]
                                                        .senderId ==
                                                    PrefUtils()
                                                        .getUserModel()!
                                                        .profile!
                                                        .id
                                                ? "You"
                                                : controller
                                                        .chatModel!
                                                        .firstName ??
                                                    "N/A",
                                        style: AppTextStyle.regular,
                                        textSize: 14.0,
                                        lineHeight: 1.5,
                                        maxlines: 1,
                                      ),
                                      getMessage(
                                        controller
                                            .replayMessageList[0]
                                            .messageType,
                                        context,
                                        controller.replayMessageList[0].content,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    controller.clearReplyMessage();
                                  },
                                  icon: Icon(Icons.close),
                                ),
                              ],
                            ),
                          ),
                        if (controller.localImageList.isNotEmpty)
                          SizedBox(
                            width: double.infinity,
                            height: 80,

                            child: ListView.builder(
                              clipBehavior: Clip.none,
                              scrollDirection: Axis.horizontal,
                              itemCount: controller.localImageList.length,

                              padding: EdgeInsets.zero,
                              // Number of items to display in the list.

                              // Builds each item in the list dynamically based on the index.
                              itemBuilder: (BuildContext context, int index) {
                                return Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.rectangle,
                                        ),
                                        height: 70,
                                        width: 80,
                                        child: buildFilePreview(
                                          controller.localImageList[index],
                                          context,
                                        ),
                                        // child: Image.file(
                                        //   controller.localImageList[index],
                                        //   fit: BoxFit.cover,
                                        // ),
                                      ),
                                      Positioned(
                                        top: -5,
                                        right: 0,
                                        child: GestureDetector(
                                          onTap: () {
                                            controller.removeImageAt(
                                              index,
                                            ); // Implement this method
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.close,
                                              color: Colors.red,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        Container(
                          // color: messageBarColor,
                          padding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 16,
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: TextField(
                                  keyboardAppearance:
                                      Theme.of(context).colorScheme.brightness,
                                  controller: controller.messageController,
                                  keyboardType: TextInputType.multiline,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  minLines: 1,
                                  maxLines: 8,
                                  style: TextStyle(
                                    letterSpacing: 1,
                                    color:
                                        Theme.of(
                                          context,
                                        ).textTheme.titleMedium!.color,
                                    // color: AppColors.pureBlackColor,
                                  ),
                                  decoration: InputDecoration(
                                    fillColor:
                                        Theme.of(context).colorScheme.surface,
                                    filled: true,
                                    prefixIcon: PopupMenuButton<String>(
                                      padding: EdgeInsets.zero,
                                      color: Theme.of(context).iconTheme.color,
                                      icon:
                                          controller.edit == 1
                                              ? GestureDetector(
                                                onTap: () {
                                                  controller.editMessageClear();
                                                },
                                                child: Icon(
                                                  Icons.close,
                                                  color:
                                                      Theme.of(
                                                        context,
                                                      ).iconTheme.color,
                                                ),
                                              )
                                              : PopupMenuButton<String>(
                                                padding: EdgeInsets.zero,
                                                color:
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .onPrimaryContainer,
                                                icon: Icon(
                                                  Icons.add,
                                                  color:
                                                      Theme.of(
                                                        context,
                                                      ).iconTheme.color,
                                                ),
                                                onSelected: (value) {
                                                  switch (value) {
                                                    case '1':
                                                      controller.cameraHelper
                                                          .openChatGallery();
                                                      break;
                                                    case '2':
                                                      // Handle Location
                                                      break;
                                                    case '3':
                                                      Navigator.pushNamed(
                                                        context,
                                                        shareContactRoute,
                                                      ).then((result) {
                                                        if (result != null) {
                                                          controller
                                                              .saveContactNumber(
                                                                result,
                                                              );
                                                        }
                                                      });
                                                      // controller
                                                      //     .pickContactFromPhoneAndSend();
                                                      break;
                                                    case '4':
                                                      controller.cameraHelper
                                                          .openDocumentImagePicker(
                                                            true,
                                                          );
                                                      break;
                                                  }
                                                },
                                                itemBuilder:
                                                    (context) => <
                                                      PopupMenuEntry<String>
                                                    >[
                                                      PopupMenuItem<String>(
                                                        value: '1',
                                                        child: displayRow(
                                                          "Gallery",
                                                          AssetsImage
                                                              .gallerySvg,
                                                        ), // Pass null callback
                                                      ),
                                                      // PopupMenuItem<String>(
                                                      //   value: '2',
                                                      //   child: displayRow(
                                                      //     "Location",
                                                      //     AssetsImage
                                                      //         .locationOutFilledSvg,
                                                      //   ), // Pass null callback
                                                      // ),
                                                      // Remove onTap from displayRow - let onSelected handle actions
                                                      if (controller
                                                          .localImageList
                                                          .isEmpty)
                                                        PopupMenuItem<String>(
                                                          value: '3',
                                                          child: displayRow(
                                                            "Contact",
                                                            AssetsImage
                                                                .contactSvg,
                                                          ), // Pass null callback
                                                        ),
                                                      PopupMenuItem<String>(
                                                        value: '4',
                                                        child: displayRow(
                                                          "File",
                                                          AssetsImage.fileSvg,
                                                        ), // Pass null callback
                                                      ),
                                                      // ... other items
                                                    ],
                                              ),

                                      itemBuilder: (BuildContext context) {
                                        return <PopupMenuEntry<String>>[];
                                      },
                                    ),
                                    //
                                    hintText: "Message",
                                    hintStyle: TextStyle(
                                      color:
                                          Theme.of(
                                            context,
                                          ).textTheme.titleMedium!.color,
                                    ),
                                    contentPadding: EdgeInsets.only(top: 12),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: AppColors.charcoalGrayColor
                                            .withAlpha(50),
                                      ),
                                      gapPadding: 10.0,
                                      borderRadius: BorderRadius.circular(
                                        AppStyle.borderRadiusButton,
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: AppColors.charcoalGrayColor
                                            .withAlpha(50),
                                      ),
                                      gapPadding: 10.0,
                                      borderRadius: BorderRadius.circular(
                                        AppStyle.borderRadiusButton,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: AppColors.charcoalGrayColor
                                            .withAlpha(50),
                                      ),
                                      gapPadding: 10.0,
                                      borderRadius: BorderRadius.circular(
                                        AppStyle.borderRadiusButton,
                                      ),
                                    ),
                                  ),

                                  onChanged: (value) {
                                    controller.notifyListeners();
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: InkWell(
                                  onTap: () {
                                    if (controller
                                        .messageController
                                        .text
                                        .isNotEmpty &&controller
                                        .localImageList
                                        .isEmpty) {
                                      if (controller
                                              .replayMessageList
                                              .isEmpty &&
                                          controller.edit == 0) {
                                        controller.sendMessage(
                                          content: _whatsappSpaceLogic(
                                            controller.messageController.text,
                                          ),
                                        );
                                      } else if (controller.edit == 1) {
                                        controller.editMessageToSocket();
                                      } else if (controller
                                          .replayMessageList
                                          .isNotEmpty) {
                                        controller.sendReplayMessage(
                                          content: _whatsappSpaceLogic(
                                            controller.messageController.text,
                                          ),
                                        );
                                      } else if (controller
                                          .localImageList
                                          .isNotEmpty) {
                                        controller.sendLocalImage();
                                      }
                                    } else if (controller
                                        .localImageList
                                        .isNotEmpty) {
                                      controller.sendLocalImage();
                                    } else {
                                      controller.toggleRecord();
                                    }
                                  },
                                  child: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          Theme.of(
                                            context,
                                          ).colorScheme.onPrimaryContainer,
                                      border: Border.all(
                                        color: AppColors.charcoalGrayColor,
                                        width: 0.1,
                                      ),
                                    ),

                                    child: Icon(
                                      (controller.messageController.text
                                                  .trim()
                                                  .isEmpty &&
                                              controller.localImageList.isEmpty)
                                          ? controller.isRecording
                                              ? Icons.stop
                                              : Icons.mic
                                          : Icons.send,
                                      size: 24,
                                      color:
                                          controller.isRecording
                                              ? AppColors.redColor
                                              : null,
                                    ),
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

  Widget displayMessage(
    MessageModel messageChatList,
    ConversationMessageController controller,
  ) {
    switch (messageChatList.messageType) {
      case "image":
        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(
              navigatorGlobalKey.currentState!.context,
              fullViewMediaRoute,
              arguments: {
                "imageUrl": [messageChatList.fileData!.fileUrl],
                "name":
                    "${messageChatList.sender.firstName} ${messageChatList.sender.lastName}",
              },
            );
          },
          child: ChatImageMessageComponent(
            imageUrl: messageChatList.fileData!.fileUrl,
            dateTimeNow: messageChatList.createdAt,
          ),
        );
      case "text":
        return SimpleMessageText(
          firstName: messageChatList.sender.firstName ?? "",
          lastName: messageChatList.sender.lastName ?? "",
          content: messageChatList.content,
          dateNow: messageChatList.createdAt,
          replayFirstName:
              messageChatList.replyTo == null
                  ? null
                  : messageChatList.replyTo!.senderId ==
                      PrefUtils().getUserModel()!.profile!.id
                  ? "You"
                  : controller.chatModel!.firstName,
          replayMessage: messageChatList.replyTo?.content,
        );
    }
    return const SizedBox.shrink();
  }
}

Widget getMessage(String messageModel, BuildContext context, String content) {
  switch (messageModel.toLowerCase()) {
    case "image":
      return _previewRow(context, Icons.photo, "Photo");

    case "video":
      return _previewRow(context, Icons.videocam_outlined, "Video");

    case "audio":
      return _previewRow(context, Icons.audiotrack, "Audio");

    case "text":
      return AppText(
        text: content,
        textSize: 14.0,
        lineHeight: 1.4,
        style: AppTextStyle.regular,
        maxlines: 1,
        overflow: TextOverflow.ellipsis,
      );

    case "contact":
      return _previewRow(context, Icons.people, "Share contact");

    case "document":
      return _previewRow(context, Icons.upload_file_outlined, "Document");

    case "link":
      return _previewRow(context, Icons.link, "Link");

    case "property_detail":
      return _previewRow(context, Icons.home_filled, "Share Property");

    default:
      return AppText(
        text: content,
        textSize: 14.0,
        lineHeight: 1.4,
        style: AppTextStyle.regular,
        maxlines: 1,
        overflow: TextOverflow.ellipsis,
      );
  }
}

Widget _previewRow(BuildContext context, IconData icon, String label) {
  return Row(
    children: [
      Icon(icon, size: 20, color: Theme.of(context).iconTheme.color),
      const SizedBox(width: 4),
      Expanded(
        child: AppText(
          text: label,
          textSize: 14.0,
          lineHeight: 1.4,
          style: AppTextStyle.regular,
          maxlines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

/// Isolated search widget. This is a StatefulWidget so it owns its own
/// state (_lastSearchQuery) and does NOT rebuild when the parent Consumer
/// triggers from socket messages / incoming chat events. Only rebuilds
/// when the user types or suggestions arrive.
class _ChatSearchField extends StatefulWidget {
  final ConversationMessageController controller;

  const _ChatSearchField({required this.controller});

  @override
  State<_ChatSearchField> createState() => _ChatSearchFieldState();
}

class _ChatSearchFieldState extends State<_ChatSearchField> {
  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return Container(
      margin: EdgeInsets.only(right: 10, left: 10),
      height: AppStyle.textInputHeight,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
      ),
      child: TypeAheadField<Datum>(
        debounceDuration: Duration(milliseconds: 500),
        // Suggestions popup — let it fill most of the available
        // screen height. The default is ~200 px, which truncated
        // the list to 7-8 items even when dozens matched. 75 % of
        // the current screen is a safe upper bound that accounts
        // for status/app bars and the system bottom inset;
        // TypeAhead still respects viewport limits so it won't
        // spill off-screen.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        itemSeparatorBuilder:
            (context, index) => Padding(
              padding: EdgeInsets.only(left: 15, right: 15),
              child: Divider(),
            ),
        builder: (context, controllers, focusNode) {
          controller.searchTextController = controllers;
          return TextField(
            controller: controllers,
            keyboardAppearance: Theme.of(context).colorScheme.brightness,
            focusNode: focusNode,
            style: TextStyle(
              letterSpacing: 1,
              color: Theme.of(context).textTheme.titleMedium!.color,
            ),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.only(top: 5),
              hintText: 'Search chat messages...',
              prefixIcon: Transform.scale(
                scale: 0.9,
                child: Image.asset(
                  AssetsImage.searchIcon,
                  color: Theme.of(context).iconTheme.color,
                ),
              ),
              suffixIconColor: Theme.of(context).iconTheme.color,
              hintStyle: TextStyle(
                color: AppColors.outLineGrayColor400,
                fontFamily: fontfamily,
                fontSize: 14.0,
              ),
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              fillColor: Theme.of(context).colorScheme.onPrimary,
              filled: true,
              border: OutlineInputBorder(),
              suffixIcon: IconButton(
                onPressed: () {
                  controllers.text = "";
                  controller.setClearSearch(false);
                },
                icon: Icon(Icons.close),
              ),
            ),
          );
        },
        suggestionsController: controller.suggestionsController,
        loadingBuilder:
            (context) => Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  AppText(
                    text: 'Searching...',
                    textSize: 14.0,
                    color: AppColors.grayLightTextColor,
                  ),
                ],
              ),
            ),
        emptyBuilder:
            (context) => Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppText(
                    text: 'No results found',
                    textSize: 14.0,
                    color: AppColors.grayLightTextColor,
                    lineHeight: 1.4,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
        itemBuilder: (context, Datum suggestion) {
          final query = controller.searchTextController.text.trim();
          final isLocal = controller.isLocalResult;

          return ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: suggestion.messages.length,
            itemBuilder: (BuildContext context, int index) {
              final msg = suggestion.messages[index];
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    onTap: () {
                      controller.searchTextController.text = openMessage(msg);
                      controller.suggestionsController.close();
                      controller.onSelectValueMessage(msg);
                    },
                    leading: Icon(
                      isLocal
                          ? Icons.chat_bubble_outline
                          : Icons.cloud_outlined,
                      size: 18,
                      color: AppColors.grayLightTextColor,
                    ),
                    title: HighlightedText(
                      text: openMessage(msg),
                      query: query,
                      textSize: 15.0,
                      maxLines: 2,
                    ),
                    subtitle: Row(
                      children: [
                        AppText(
                          text: suggestion.label,
                          textSize: 11.0,
                          color: AppColors.grayLightTextColor,
                        ),
                        SizedBox(width: 6),
                        AppText(
                          text: DateHelper.getDateYYYMMDDHMMA(msg.createdAt),
                          textSize: 11.0,
                          color: AppColors.grayLightTextColor,
                        ),
                      ],
                    ),
                    // trailing:
                    //     !isLocal
                    //         ? Container(
                    //           padding: EdgeInsets.symmetric(
                    //             horizontal: 6,
                    //             vertical: 2,
                    //           ),
                    //           decoration: BoxDecoration(
                    //             color: Theme.of(context).primaryColor.withAlpha(20),
                    //             borderRadius: BorderRadius.circular(4),
                    //           ),
                    //           child: AppText(
                    //             text: 'API',
                    //             textSize: 10.0,
                    //             color: Theme.of(context).primaryColor,
                    //           ),
                    //         )
                    //         : null,
                  ),
                ],
              );
            },
            separatorBuilder: (BuildContext context, int index) {
              return Padding(
                padding: EdgeInsets.only(left: 15, right: 15),
                child: Divider(),
              );
            },
          );
        },
        onSelected: (Datum value) {},
        suggestionsCallback: (pattern) async {
          if (pattern.isEmpty) return [];

          final results = await controller.getSearchSuggestions(pattern);
          return results;
        },
      ),
    );
  }

  String openMessage(MessageModel msg) {
    // Only "call" messages store JSON in `content`. For everything else
    // (plain text, replies, captions) the content is the literal text —
    // running it through jsonDecode crashes on any non-JSON input.
    if (msg.messageType != "call") return msg.content;
    try {
      final callData = jsonDecode(msg.content) as Map<String, dynamic>;
      final status = callData['status'] ?? '';
      final callType = callData['call_type'] ?? '';
      return "$callType $status".trim();
    } catch (_) {
      return msg.content;
    }
  }
}

Widget buildFilePreview(
  File file,
  BuildContext context, {
  double? width,
  double? height,
  bool showInteractive = true,
}) {
  final extension = p.extension(file.path).toLowerCase();
  // IMAGE ✅
  if (['.jpg', '.jpeg', '.png', '.gif', '.webp'].contains(extension)) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(file, fit: BoxFit.cover, width: width, height: height),
    );
  }
  // PDF ✅
  if (extension == '.pdf') {
    return Container(
      height: 70,
      width: 80,

      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.picture_as_pdf, size: 30, color: Colors.red[400]),
          commonVerticalSpace(0.005),
          AppText(text: "PDF", textSize: 14.0, style: AppTextStyle.medium),
        ],
      ),
    );
  }
  // VIDEO ✅
  if (['.mp4', '.mov', '.avi', '.mkv'].contains(extension)) {
    return VideoThumbFromUrl(videoUrl: file.path);
  }
  // DOCUMENTS ✅
  return Container(
    height: 70,
    width: 80,
    decoration: BoxDecoration(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.grey),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CommonSvgPictureWidget(
          width: 30,
          height: 30,
          image: AssetsImage.documentSvg,
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).iconTheme.color!,
        ),
        commonVerticalSpace(0.005),
        AppText(
          text:
              ".${p.extension(file.path).replaceFirst('.', '').toUpperCase()}",
          textSize: 14.0,
          style: AppTextStyle.medium,
        ),
      ],
    ),
  );
  // DEFAULT ✅
}

Container displayRow(String name, String image) {
  return Container(
    padding: EdgeInsets.all(10),
    child: Row(
      children: [
        SvgPicture.asset(
          image,
          height: 20.0,
          width: 20.0,
          fit: BoxFit.contain,

          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).iconTheme.color,
        ),
        SizedBox(width: 10),
        AppText(text: name, textSize: 14.0, style: AppTextStyle.regular),
      ],
    ),
  );
}

String _whatsappSpaceLogic(String text) {
  String trimmed = text.trimLeft().trimRight();

  return trimmed;
}

/// Displays text with the matched [query] portions visually highlighted.
///
/// Highlighting uses bold weight + primary color text + a visible tinted
/// background so matches are obvious on both light and dark themes.
class HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final double textSize;
  final Color? textColor;
  final Color? highlightColor;
  final int? maxLines;
  final double? lineHeight;

  const HighlightedText({
    super.key,
    required this.text,
    required this.query,
    this.textSize = 14.0,
    this.textColor,
    this.highlightColor,
    this.maxLines,
    this.lineHeight,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedQuery = query.trim();

    final defaultColor =
        textColor ?? Theme.of(context).textTheme.titleLarge!.color!;
    final baseStyle = TextStyle(
      fontSize: textSize,
      fontFamily: fontfamily,
      height: lineHeight ?? 1.4,
      color: defaultColor,
    );

    // No query → plain text
    if (trimmedQuery.isEmpty || text.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
        style: baseStyle,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = trimmedQuery.toLowerCase();

    // Query not found in text → plain text (no pointless RichText)
    if (!lowerText.contains(lowerQuery)) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
        style: baseStyle,
      );
    }

    final matchColor = highlightColor ?? Theme.of(context).primaryColor;

    final normalStyle = baseStyle;
    final highlightStyle = baseStyle.copyWith(
      color: matchColor,
      fontWeight: FontWeight.w700,
      // Alpha 60 is clearly visible on both light and dark backgrounds
      backgroundColor: matchColor.withAlpha(60),
    );

    final List<TextSpan> spans = [];
    int start = 0;

    while (start < text.length) {
      final matchIndex = lowerText.indexOf(lowerQuery, start);

      if (matchIndex == -1) {
        spans.add(TextSpan(text: text.substring(start), style: normalStyle));
        break;
      }

      // Text before the match
      if (matchIndex > start) {
        spans.add(
          TextSpan(text: text.substring(start, matchIndex), style: normalStyle),
        );
      }

      // The highlighted match — uses original case from text
      final matchEnd = matchIndex + lowerQuery.length;
      spans.add(
        TextSpan(
          text: text.substring(matchIndex, matchEnd),
          style: highlightStyle,
        ),
      );

      start = matchEnd;
    }

    return Text.rich(
      TextSpan(children: spans),
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
    );
  }
}
