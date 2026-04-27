import '../../ChatScreen/Controller/conversation_message_controller.dart';
import '../../ShinnerLoader/conversation_loading_item.dart';
import '../AppUtils/app_export_file.dart';
import '../helper/date_helper.dart';
import 'MessageCompoment/own_messgae_card.dart';
import 'MessageCompoment/reply_message_compoment.dart';

class StarListPage extends StatefulWidget {
  final int chatId;
  final bool groupMember;

  const StarListPage({required this.chatId,required this.groupMember, super.key});

  @override
  State<StarListPage> createState() => _StarListPageState();
}

class _StarListPageState extends State<StarListPage> {
  ConversationMessageController? _controller;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _controller = context.read<ConversationMessageController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {

      _controller!.initStarList(widget.chatId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      appBar: customAppBar(title: "Mark Messages"),
      body: Consumer<ConversationMessageController>(
        builder: (context, controller, child) {
          if (controller.loading) {
            return  ConversationLoadingItem();
          }
          if (controller.messageChatList.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                commonVerticalSpace(0.35),
                Center(
                  child: AppText(
                    text: "No Record Found",
                    style: AppTextStyle.medium,
                    textSize: 20.0,
                  ),
                ),
              ],
            );
          } else {
            return Column(
              children: [

                Expanded(
                  child: ListView.builder(
reverse: true,
                    itemCount: controller.messageChatList.length,
                    padding: EdgeInsets.only(left: 10, right: 10),
                    itemBuilder: (context, index) {
                      return Column(
                        children: [
                          commonVerticalSpace(0.02),
                          AppText(
                            text: controller.messageChatList[index].label,
                            textSize: 16.0,
                          ),

                          ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount:
                                controller
                                    .messageChatList[index]
                                    .messages
                                    .length,
                            itemBuilder: (context, i) {
                              if (controller
                                      .messageChatList[index]
                                      .messages[i]
                                      .senderId ==
                                  PrefUtils().getUserModel()!.profile!.id) {
                                return Container(
                                  color:
                                      controller.messageId.toString() ==
                                              controller
                                                  .messageChatList[index]
                                                  .messages[i]
                                                  .id
                                          ? AppColors.redColor
                                          : null,
                                  child: OwnMessageCard(
                                    nameAuthor:"",
                                    isGroup:false ,
                                    message:
                                        controller
                                            .messageChatList[index]
                                            .messages[i]
                                            .content,
                                    time:
                                        controller.isTimeStamp
                                            ? DateHelper.getTimeHHMMA(
                                              controller
                                                  .messageChatList[index]
                                                  .messages[i]
                                                  .createdAt
                                                  .toUtc()
                                                  .toLocal(),
                                            )
                                            : "",
                                    highlightColor:
                                        controller
                                                    .messageChatList[index]
                                                    .messages[i]
                                                    .messageType
                                                    .toLowerCase() ==
                                                "link"
                                            ? true
                                            : false,
                                    authorName:
                                        controller
                                                    .messageChatList[index]
                                                    .messages[i]
                                                    .replyTo ==
                                                null
                                            ? ""
                                            : controller
                                                .messageChatList[index]
                                                .messages[i]
                                                .replyTo!
                                                .sender!
                                                .firstName,
                                    replyMessage:
                                        controller
                                                    .messageChatList[index]
                                                    .messages[i]
                                                    .replyTo ==
                                                null
                                            ? ""
                                            : controller
                                                    .messageChatList[index]
                                                    .messages[i]
                                                    .replyTo!
                                                    .content ??
                                                "",

                                    star:
                                        controller
                                                    .messageChatList[index]
                                                    .messages[i]
                                                    .isStarred ==
                                                1
                                            ? true
                                            : false,
                                    pin:
                                        controller
                                                    .messageChatList[index]
                                                    .messages[i]
                                                    .isPinned ==
                                                1
                                            ? true
                                            : false,
                                    index: i,
                                    labelIndex: index,
                                    onCLick: () {
                                    },
                                    conversationMessageController: controller,
                                  ),
                                );
                              } else {
                                return ReplyCard(
                                  nameAuthor: "",
                                  isGroup: widget.groupMember ,
                                  highlightColor: false,
                                  message:
                                      controller
                                          .messageChatList[index]
                                          .messages[i]
                                          .content,
                                  time:
                                      controller.isTimeStamp
                                          ? DateHelper.getTimeHHMMA(
                                            controller
                                                .messageChatList[index]
                                                .messages[i]
                                                .createdAt
                                                .toUtc()
                                                .toLocal(),
                                          )
                                          : "",
                                  replyMessage:
                                      controller
                                                  .messageChatList[index]
                                                  .messages[i]
                                                  .replyTo ==
                                              null
                                          ? ""
                                          : controller
                                                  .messageChatList[index]
                                                  .messages[i]
                                                  .replyTo!
                                                  .content ??
                                              "",
                                  authorName:
                                      controller
                                                  .messageChatList[index]
                                                  .messages[i]
                                                  .replyTo ==
                                              null
                                          ? ""
                                          : controller
                                              .messageChatList[index]
                                              .messages[i]
                                              .replyTo!
                                              .sender!
                                              .firstName,
                                  star:
                                      controller
                                                  .messageChatList[index]
                                                  .messages[i]
                                                  .isStarred ==
                                              1
                                          ? true
                                          : false,
                                  pin:
                                      controller
                                                  .messageChatList[index]
                                                  .messages[i]
                                                  .isPinned ==
                                              1
                                          ? true
                                          : false,
                                  index: i,
                                  conversationMessageController: controller,
                                  labelIndex: index,
                                  onCLick: () {},
                                );
                              }
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
                commonVerticalSpace(0.06),
              ],
            );
          }
        },
      ),
    );
  }
}
