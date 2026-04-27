import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../../ShinnerLoader/media_loading_item.dart';
import '../../video_thumbnail_url.dart';

class MediaComponentPage extends StatelessWidget {
  List<Datum>? mediaChatList;
  bool isLoading;

  MediaComponentPage({
    required this.mediaChatList,
    required this.isLoading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Flatten all media messages across chats
    final allMediaMessages =
        mediaChatList!
            .expand(
              (chat) => chat.messages.where(
                (msg) =>
                    msg.messageType == "image" || msg.messageType == "video",
              ),
            )
            .toList();
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child:
          isLoading
              ? MediaLoadingItem(itemCrossAxisCount: 4)
              : allMediaMessages.isEmpty
              ? const Center(child: Text('No media found'))
              : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 2 / 2, // Portrait media ratio
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: allMediaMessages.length,
                itemBuilder: (context, index) {
                  final message = allMediaMessages[index];
                  return _MediaTile(
                    message: message,
                    messageList: allMediaMessages,
                    index: index,
                  );
                },
              ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  final MessageModel message;
  final List<MessageModel> messageList;
  final int index;

  const _MediaTile({
    required this.message,
    required this.messageList,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _onMediaTap(context, messageList, index),
      child: Hero(
        tag: 'media_${message.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: SizedBox(
            width: 380,
            height: 300,
            child:
                message.fileData!.fileType!.toLowerCase() == "mp4" ||
                        message.fileData!.fileType! == "mp3"
                    ? VideoThumbFromUrl(videoUrl: message.fileData!.fileUrl)
                    : NetworkImageWidget(
                      lastName: "",
                      imageUrl: message.fileData!.fileUrl,
                      firstName:
                          message.fileData!.fileName
                              .substring(0, 1)
                              .toUpperCase() ??
                          'M',
                      fit: BoxFit.cover,
                    ),
          ),
        ),
      ),
    );
  }

  void _onMediaTap(
    BuildContext context,
    List<MessageModel> message,
    int index,
  ) {
    // Navigate to full-screen media viewer
    Navigator.pushNamed(
      context,
      viewFullMediaRoute,
      arguments: {
        "media": message, // ✅ Full List<MessageModel>
        "index": index, // ✅ Selected thumbnail index
        "name": "Chat Media Gallery",
      },
    );
  }
}
