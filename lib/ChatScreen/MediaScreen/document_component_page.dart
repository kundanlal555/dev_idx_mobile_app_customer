
import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../../ShinnerLoader/media_loading_item.dart';

class DocumentComponentPage extends StatelessWidget {
  List<Datum>? documentChatList;
  bool isLoading;

  DocumentComponentPage({
    required this.documentChatList,
    required this.isLoading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8,bottom: 8)
,      child:
          isLoading
              ? MediaLoadingItem(
            itemCrossAxisCount: 3,
          )
              : documentChatList!.isEmpty
              ? const Center(child: Text('No Document found'))
              : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.95,  // ✅ Taller portrait (was 1/2)
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: documentChatList!.length,
                itemBuilder: (context, index) {
                  final message = documentChatList![index];
                  return

        _MediaTile(
                    messageList: documentChatList!,
                    message: message.messages,
                    index: index,
                  );
                },
              ),
    );


  }
}

class _MediaTile extends StatelessWidget {
  final List<MessageModel> message;
  final List<Datum> messageList;
  final int index;

  const _MediaTile({
    required this.message,
    required this.messageList,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return

      GestureDetector(
      onTap: () => _onMediaTap(context, messageList, index),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Column(
          children: [
            Hero(
              tag: 'media_$index',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: SizedBox(
                  width: 100,
                  height: 80,
                  child: Transform.scale(
                    scale: 0.7,
                    child: SvgPicture.asset(
                      AssetsImage.documentSvg,
                      color: Theme.of(context).iconTheme.color,
                      width: 35,
                      height: 35,
                    ),
                  ),
                ),
              ),
            ),
            AppText(
              text: messageList[index].messages[0].fileData?.fileName??"",

              textSize: 14.0,
              maxlines: 2,
              lineHeight: 1.4,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
          );
  }

  void _onMediaTap(BuildContext context, List<Datum> message, int index) {
    Navigator.pushNamed(
      context,
      previewPhotoPage,
      arguments: {
        "urlFile": message[index].messages[0].fileData!.fileUrl,
        "filetype": message[index].messages[0].fileData!.fileType,
        "reason": "",
        "fileName": message[index].messages[0].fileData!.fileName,
      },
    );
  }
}
