import '../../AppUtils/app_export_file.dart';
import '../Controller/conversation_message_controller.dart';

class RequestDocumentsCard extends StatelessWidget {

  final int index, labelIndex;
  final bool isUpload;
  final   bool isColor;
  const RequestDocumentsCard({

    required this.index,
    required this.labelIndex,
    required this.isUpload,
    required  this.isColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(3.0),
      child: Consumer<ConversationMessageController>(
        builder: (context, conversationMessageController, child)=>
         Column(
           mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              text: "Requested",
              textSize: 12.0,
              style: AppTextStyle.regular,
              color: AppColors.lightSearchBackgroundColor,
            ),


      ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: NeverScrollableScrollPhysics(),
                itemCount:
                    conversationMessageController
                        .messageChatList[labelIndex]
                        .messages[index]
                        .userRequestDocument!
                        .userRequestDocumentItems
                        .length,
                // Number of items to display in the list.
              
                // Builds each item in the list dynamically based on the index.
                itemBuilder: (BuildContext context, int i) {
                  return ListTile(
                    minLeadingWidth: 2,
              
                    horizontalTitleGap: 10,
              
                    minTileHeight: 2,
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color:          isColor?Theme.of(context).textTheme.titleLarge!.color:AppColors.whiteColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: AppText(
                      text:
                          conversationMessageController
                              .messageChatList[labelIndex]
                              .messages[index]
                              .userRequestDocument!
                              .userRequestDocumentItems[i]
                              .documentLabel
                              .toString(),
                      textSize: 14.0,
                      lineHeight: 1.4,
              
                      color:isUpload==true?null:
                      isColor?null:
              
                      AppColors.whiteColor,
                      style: AppTextStyle.medium,
                    ),
                    trailing:
                        isUpload
                            ? Container(
                              padding: EdgeInsets.all(4),
                              decoration:
                                  conversationMessageController
                                                  .messageChatList[labelIndex]
                                                  .messages[index]
                                                  .userRequestDocument!
                                                  .userRequestDocumentItems[i]
                                                  .status
                                                  .toLowerCase() ==
                                              "completed" ||
                                          conversationMessageController
                                                  .messageChatList[labelIndex]
                                                  .messages[index]
                                                  .userRequestDocument!
                                                  .userRequestDocumentItems[i]
                                                  .status
                                                  .toLowerCase() ==
                                              "accepted"
                                      ? BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.greenColor,
                                          width: 2,
                                        ),
                                        color: Color(0xffB9FFAF),
                                      )
                                      : conversationMessageController
                                              .messageChatList[labelIndex]
                                              .messages[index]
                                              .userRequestDocument!
                                              .userRequestDocumentItems[i]
                                              .status
                                              .toLowerCase() ==
                                          "rejected"
                                      ? BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.redColor,
                                          width: 2,
                                        ),
                                        color: Color(0xffF8CCCC),
                                      )
                                      : BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.yellowColor,
                                          width: 2,
                                        ),
                                        color: AppColors.yellowColor.withAlpha(40),
                                      ),
              
                              child: AppText(
                                text:
                                    conversationMessageController
                                        .messageChatList[labelIndex]
                                        .messages[index]
                                        .userRequestDocument!
                                        .userRequestDocumentItems[i]
                                        .status
                                        .toString(),
                                textSize: 12.0,
              
                                color:
                                    conversationMessageController
                                                    .messageChatList[labelIndex]
                                                    .messages[index]
                                                    .userRequestDocument!
                                                    .userRequestDocumentItems[i]
                                                    .status
                                                    .toLowerCase() ==
                                                "completed" ||
                                            conversationMessageController
                                                    .messageChatList[labelIndex]
                                                    .messages[index]
                                                    .userRequestDocument!
                                                    .userRequestDocumentItems[i]
                                                    .status
                                                    .toLowerCase() ==
                                                "accepted"
                                        ? AppColors.darkGreen
                                        : conversationMessageController
                                                .messageChatList[labelIndex]
                                                .messages[index]
                                                .userRequestDocument!
                                                .userRequestDocumentItems[i]
                                                .status
                                                .toLowerCase() ==
                                            "rejected"
                                        ? AppColors.redColor
                                        : Colors.amberAccent,
                                style: AppTextStyle.medium,
                              ),
                            )
                            : GestureDetector(
                              onTap: () {
              
              
              
                                Navigator.pushNamed(
                                  context,
                                  previewPhotoPage,
                                  arguments: {
                                    "urlFile":
                                        conversationMessageController
                                            .messageChatList[labelIndex]
                                            .messages[index]
                                            .userRequestDocument!
                                            .userRequestDocumentItems[i]
                                            .userRequestDocumentItemFile!
                                            .file
                                            .fileUrl,
                                    "reason":
                                    conversationMessageController
                                        .messageChatList[labelIndex]
                                        .messages[index]
                                        .userRequestDocument!
                                        .userRequestDocumentItems[i]
                                        .userRequestDocumentItemFile!
                                        .rejectReason??"",
                                        "fileName":  conversationMessageController
                                            .messageChatList[labelIndex]
                                            .messages[index]
                                            .userRequestDocument!
                                            .userRequestDocumentItems[i]
                                            .userRequestDocumentItemFile!.file.fileName,
                                  },
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Color(0xff010919).withAlpha(80),
                                ),
              
                                child: AppText(
                                  text: "Preview",
                                  textSize: 12.0,
              
                                  color: AppColors.whiteColor,
                                  style: AppTextStyle.medium,
                                ),
                              ),
                            ),
                  );
                },
              ),

            !checkCondition(conversationMessageController) || isUpload == false
                ? SizedBox()
                : GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      uploadDocumentRoute,
                      arguments: {
                        "documentList":
                            conversationMessageController
                                .messageChatList[labelIndex]
                                .messages[index]
                                .userRequestDocument!
                                .userRequestDocumentItems,
                        "chatId": conversationMessageController.chatId,
                        "messageId": conversationMessageController
                            .messageChatList[labelIndex]
                            .messages[index]
                            .id.toString()
                      },
                    ).then((value) {
                      print(value);
                      if (value != null) {
                        conversationMessageController.setSocketDocument(
                          value,
                          conversationMessageController
                              .messageChatList[labelIndex]
                              .messages[index]
                              .id,
                          labelIndex,
                          index,
                        );
                      }
                    });
                  },
                  child: Stack(
                    children: [
                      AppText(
                        text: "Upload",
                        color: Theme.of(context).textTheme.bodyMedium!.color,
                        textSize: 16.0,
                        style: AppTextStyle.title,
                        lineHeight: 2.9,

                        // underline: true,
                        // underlineColor:
                        //     Theme.of(
                        //       context,
                        //     ).textTheme.bodyMedium!.color,
                      ),

                      Positioned(
                        width: 140,
                        height: 20,
                        bottom: -1,
                        child: Divider(color: Color(0xff6B6B6B)),
                      ),
                    ],
                  ),
                ),


          ],

        )

      ),
    );
  }

  bool checkCondition(ConversationMessageController conversationMessageController) {
    final msg =
        conversationMessageController
            .messageChatList[labelIndex]
            .messages[index];
    return msg.userRequestDocument?.userRequestDocumentItems.any(
          (item) =>
              item.status.toLowerCase() == 'rejected' ||
              item.status.toLowerCase() == 'pending',
        ) ??
        false;
  }
}
