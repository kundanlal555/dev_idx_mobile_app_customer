import 'package:flutter_link_previewer/flutter_link_previewer.dart';
import '../../ShinnerLoader/link_loading_item.dart';
import '../../helper/date_helper.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart' show LinkPreviewData;
import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../../helper/linke_handle_helper.dart';

class LinksComponentPage extends StatelessWidget {
  List<Datum>? linkChatList;
  bool isLoading;

  LinksComponentPage({
    required this.linkChatList,
    required this.isLoading,
    super.key,
  });

  LinkPreviewData? _linkPreviewData;

  @override
  Widget build(BuildContext context) {
    final allMediaMessages =
        linkChatList!
            .expand(
              (chat) => chat.messages.where((msg) => msg.messageType == "link"),
            )
            .toList();

    return isLoading
        ? LinkLoadingItem()
        : allMediaMessages.isEmpty
        ? const Center(child: AppText(text: 'No link found', textSize: 16.0))
        : ListView.separated(
          padding: const EdgeInsets.only(left: 15, right: 15),
          itemCount: allMediaMessages.length,
          // Number of items to display in the list.
          // Builds each item in the list dynamically based on the index.
          itemBuilder: (BuildContext context, int index) {
            return GestureDetector(
              onTap: () {
                _handleLinkTap(allMediaMessages[index].content);
              },
              child: Container(
                padding: const EdgeInsets.all(10),

                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinkPreview(
                      text: allMediaMessages[index].content,
                      backgroundColor: AppColors.whiteColor,
                      // Auto-extracts URLs
                      linkPreviewData:  allMediaMessages[index].linkPreviewData,
                      onLinkPreviewDataFetched: (data) {
                        allMediaMessages[index].linkPreviewData=data;
                      },
                      parentContent: allMediaMessages[index].content,
                      // Customization example
                      borderRadius: 4,
                      sideBorderColor: Colors.transparent,
                      sideBorderWidth: 1,

                      insidePadding: const EdgeInsets.all(5),
                      outsidePadding:  EdgeInsets.zero,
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
commonVerticalSpace(0.01),
                    AppText(
                      text: allMediaMessages[index].content,

                      textSize: 13.0,
                      style: AppTextStyle.regular,
                      color: AppColors.blueColor,
                      maxlines: 2,
                      lineHeight: 1.5,
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: AppText(
                        text: DateHelper.getDateYYYMMDDHMMA(
                          allMediaMessages[index].createdAt.toUtc().toLocal(),
                        ),
                        textSize: 13.0,
                        style: AppTextStyle.regular,

                        lineHeight: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (BuildContext context, int index) {
            return Padding(padding: EdgeInsets.all(5));
          },
        );
  }

  Future<void> _handleLinkTap(String url) async {
    try {
      await LinkHandler.openLaunchUrl(url);
    } catch (e) {
      print(e);
      // Show snackbar error
    }
  }
}
