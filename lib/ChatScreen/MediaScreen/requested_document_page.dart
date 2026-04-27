
import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../../ShinnerLoader/media_loading_item.dart';

class RequestedDocumentPage extends StatelessWidget {
  List<UserRequestDocumentItem>? documentChatList;
  bool isLoading;

  RequestedDocumentPage({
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
        ? const Center(child: Text('No Request Document found'))
        : GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.95,  // ✅ Taller portrait (was 1/2)
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: documentChatList!.length,
      itemBuilder: (context, index) {
        final message = documentChatList![index];
        return _MediaTile(
          message: documentChatList??[],


          index: index,
        );
      },
    ),
    );


  }
}

class _MediaTile extends StatelessWidget {
  final List<UserRequestDocumentItem> message;

  final int index;

  const _MediaTile({
    required this.message,

    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _onMediaTap(context, message, index),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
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
            Center(
              child: AppText(
                text:message[index].documentLabel,

                textSize: 14.0,
                maxlines: 2,
                lineHeight: 1.4,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onMediaTap(BuildContext context, List<UserRequestDocumentItem> message, int index) {
    Navigator.pushNamed(
      context,
      previewPhotoPage,
      arguments: {
        "urlFile": message[index].userRequestDocumentItemFile?.file.fileUrl??"",
        "filetype":message[index].userRequestDocumentItemFile?.file.fileType??"",
        "reason": "",
        "fileName":message[index].userRequestDocumentItemFile?.file.fileName,
      },
    );
  }
}

//   RequestedDocumentPage({
//     required this.documentChatList,
//     required this.isLoading,
//     super.key,
//   });
//
//   List<Datum>? documentChatList;
//   bool isLoading;
//
//   @override
//   Widget build(BuildContext context) {
//     return isLoading
//         ? DocumentLoadingItem()
//         : documentChatList!.isEmpty
//         ? const Center(
//           child: AppText(text: 'No Document found', textSize: 16.0),
//         )
//         : ListView.builder(
//           padding: const EdgeInsets.only(left: 15, right: 15),
//           itemCount: documentChatList!.length,
//           itemBuilder: (BuildContext context, int index) {
//             return Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: ListView.separated(
//                 shrinkWrap: true,
//                 physics: NeverScrollableScrollPhysics(),
//                 padding: EdgeInsets.zero,
//                 itemCount: documentChatList![index].messages.length,
//                 itemBuilder: (BuildContext context, int i) {
//                   final chatGroup = documentChatList![index];
//                   final firstMessage = chatGroup.messages[i];
//                   final docRequest = firstMessage.userRequestDocument;
//
//                   return docRequest==null?SizedBox(): InkWell(
//                     onTap: () {
//                       Navigator.pushNamed(
//                         context,
//                         previewPhotoPage,
//                         arguments: {
//                           "urlFile":
//                               docRequest
//                                   .userRequestDocumentItems[0]
//                                   .userRequestDocumentItemFile!
//                                   .file
//                                   .fileUrl,
//                           "filetype":
//                               docRequest
//                                   .userRequestDocumentItems[0]
//                                   .userRequestDocumentItemFile
//                                   ?.file
//                                   .fileType,
//                           "reason":"",
//                         },
//                       );
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.all(15),
//                       decoration: BoxDecoration(
//                         color: Theme.of(context).colorScheme.primaryContainer,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.05),
//                             blurRadius: 8,
//                             offset: Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         children: [
//                           LinkPreview(
//                             text:     docRequest
//                           .userRequestDocumentItems[0]
//                           .userRequestDocumentItemFile!
//                           .file
//                           .fileUrl,
//                             backgroundColor: AppColors.whiteColor,
//                             // Auto-extracts URLs
//
//                             onLinkPreviewDataFetched: (data) {
//
//                             },
//                             parentContent:     docRequest
//                                 .userRequestDocumentItems[0]
//                                 .userRequestDocumentItemFile!
//                                 .file
//                                 .fileUrl,
//                             // Customization example
//                             borderRadius: 4,
//                             sideBorderColor: Colors.transparent,
//                             sideBorderWidth: 1,
//
//                             insidePadding: const EdgeInsets.all(5),
//                             outsidePadding:  EdgeInsets.zero,
//                             titleTextStyle: TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 18,
//                               color: AppColors.blackColor,
//                             ),
//                             descriptionTextStyle: TextStyle(
//                               fontWeight: FontWeight.normal,
//                               fontSize: 14,
//                               color: AppColors.blackColor,
//                             ),
//                           ),
//                           // Row(
//                           //   crossAxisAlignment: CrossAxisAlignment.center,
//                           //   children: [
//                           //     SvgPicture.asset(
//                           //       AssetsImage.documentSvg,
//                           //       width: 40,
//                           //       height: 40,
//                           //       color: Theme.of(context).iconTheme.color,
//                           //     ),
//                           //     SizedBox(width: 12),
//                           //     Expanded(
//                           //       child: Column(
//                           //         crossAxisAlignment: CrossAxisAlignment.start,
//                           //         children: [
//                           //           AppText(
//                           //             text:
//                           //                 "${docRequest!.userRequestDocumentItems[0].documentLabel} Documents",
//                           //             textSize: 15.0,
//                           //             fontWeight: FontWeight.bold,
//                           //             maxlines: 1,
//                           //           ),
//                           //           commonVerticalSpace(0.005),
//                           //           AppText(
//                           //             text:
//                           //                 docRequest
//                           //                     .userRequestDocumentItems[0]
//                           //                     .documentLabel ??
//                           //                 'Document Request',
//                           //             textSize: 12.0,
//                           //             color: Colors.grey[600],
//                           //             maxlines: 1,
//                           //           ),
//                           //         ],
//                           //       ),
//                           //     ),
//                           //   ],
//                           // ),
//                           Align(
//                             alignment: Alignment.topRight,
//                             child: AppText(
//                               text: DateHelper.getTimeHHMMA(
//                                 chatGroup.messages[i].createdAt.toLocal(),
//                               ),
//                               textSize: 12.0,
//                               color: Colors.grey[500],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//                 separatorBuilder: (BuildContext context, int index) {
//                   return SizedBox(
//                     height: 12,
//                   ); // Proper spacing between grouped items
//                 },
//               ),
//             );
//           },
//         );
//   }
// }
