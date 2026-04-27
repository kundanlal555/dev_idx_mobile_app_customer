import '../../ChatScreen/MessageCompoment/photo_text_message.dart';
import '../../ChatScreen/MessageCompoment/request_documents_card.dart';

import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../Controller/conversation_message_controller.dart';
import 'audio_component_page.dart';
import 'contact_message_compoment.dart';

class ReplyMessageCommentCompoment extends StatelessWidget {
  const ReplyMessageCommentCompoment({
    super.key,
    required this.author,
    required this.message,
    required this.messageModel,
    required this.conversationMessageController,
    required this.index,
    required this.labelIndex,
  });

  final String author;
  final String message;
  final ConversationMessageController conversationMessageController;
  final int index, labelIndex;
  final MessageModel messageModel;

  bool get _isImage =>
      messageModel.replyTo!.fileData != null &&
      messageModel.replyTo!.messageType != "audio";

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF175CD3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      elevation: 1,
      child: IntrinsicHeight(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border(
              left: BorderSide(width: 5, color: Color(0xFF5588D5)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              bottom: 5,
              right: 5,
              top: 5,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: author,
                  textSize: 14.0,
                  lineHeight: 1.5,
                  color: AppColors.whiteColor,
                ),
                _buildMessageBody(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Single path per content type
  Widget _buildMessageBody() {
    if (_isImage && messageModel.messageType != "delete") {
      return PhotoTextMessageCard(
        fileName:      messageModel.fileData!.fileName ,
        imageUrl: messageModel.replyTo!.fileData!.fileUrl,
        filetype: messageModel.fileData?.fileType ?? "",
        name: messageModel.fileData?.fileName ?? "",
        content: messageModel.content,
        sender: false,
      );
    }

    if (messageModel.messageType == "audio") {
      return _buildAudioPlayer();
    }
    if (messageModel.messageType == "contact") {
      return ContactMessageComponent(
        name: messageModel.contacts![0].name,
        image: messageModel.contacts![0].name,
        email: messageModel.contacts![0].email,
        phone: messageModel.contacts![0].phone,
        isSender: true,
        reaction: false,
      );
    }
    if (messageModel.userRequestDocument != null &&
        messageModel.userRequestDocument!.userRequestDocumentItems.isNotEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(8, 10, 8, 20),
        child: RequestDocumentsCard(
          isColor: false,
          index: index,
          isUpload: false,
          labelIndex: labelIndex,

        ),
      );
    }

    // Text + Forward label
    Widget textContent = GestureDetector(
      onTap: () {
        if (messageModel.messageType.toLowerCase() == "link") {}
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 5, 8, 5),
        child: AppText(
          text: message,
          style: AppTextStyle.regular,
          textSize: 16.0,
          color: AppColors.whiteColor,
          lineHeight: 1.5,
        ),
      ),
    );

    return textContent;
  }

  Widget _buildAudioPlayer() => Padding(
    padding: EdgeInsets.fromLTRB(8, 10, 8, 10),
    child: BubbleNormalAudio(
      isAudio: true,
      isSender: true,
      audioUrl: messageModel.fileData!.fileUrl ?? "",
      // From your API data
    ),
  );
}
