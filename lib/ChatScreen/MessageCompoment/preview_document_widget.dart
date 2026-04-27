import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../AppUtils/app_export_file.dart';
import '../../ChatScreen/MessageCompoment/photo_text_message.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

// Add for InteractiveViewer

class PreviewDocumentWidget extends StatefulWidget {
  final String urlFile, fileType, reason, fileName;

  const PreviewDocumentWidget({
    super.key,
    required this.urlFile,
    required this.fileType,
    required this.reason,
    required this.fileName,
  });

  @override
  State<PreviewDocumentWidget> createState() => _PreviewDocumentWidgetState();
}

class _PreviewDocumentWidgetState extends State<PreviewDocumentWidget> {
  String get fileExtension =>
      Uri.parse(widget.urlFile).path.toLowerCase().split('.').last;

  @override
  Widget build(BuildContext context) {
    final fileExtension = widget.urlFile.toLowerCase().split('.').last;
    return Scaffold(
      appBar: customAppBar(title: "View Document"),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(flex: 1, child: Center(child: _buildFilePreview())),

          widget.reason == ""
              ? SizedBox()
              : Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 50),
                child: RichText(
                  text: TextSpan(
                    text: "Reason:- ",
                    style: TextStyle(
                      color: AppColors.redColor,
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                      fontFamily: fontfamily,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: widget.reason,

                        // recognizer:
                        // TapGestureRecognizer()
                        //   ..onTap =
                        //       () => Navigator.pushNamed(
                        //     context,
                        //     signupRoute,
                        //   ),
                        style: TextStyle(
                          color:
                              Theme.of(context).textTheme.displayLarge!.color,
                          fontSize: 14.0,
                          height: 1.5,

                          fontWeight: FontWeight.w400,
                          fontFamily: fontfamily,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (widget.reason == "")
            GestureDetector(
              onTap: () {
                downloadAndShareFile();
              },
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 30, bottom: 30),
                  child: Icon(Icons.ios_share_outlined),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilePreview() {
    final fileExtension = widget.urlFile.toLowerCase().split('.').last;

    // ✅ PDF - Built-in pinch zoom (Syncfusion)
    if (fileExtension == 'pdf') {
      return SfPdfViewer.network(
        widget.urlFile,
        maxZoomLevel: 4.0, // ✅ Extra zoom
        enableDoubleTapZooming: true,
      );
    } else if (isImageFile(fileExtension.toLowerCase())) {
      return _zoomableImage();
    }
    // Office Documents - Show preview or message
    // Video/Audio - Fullscreen player (zoom handled by Chewie)
    else if (['mp4', 'm4v', 'mov'].contains(fileExtension) ||
        ['mp3', 'm4a', 'wav'].contains(fileExtension)) {
      return FullVideoPlayer(widget.urlFile);
    }
    // ✅ Images - Pinch zoom with InteractiveViewer
    else {
      return _officeDocumentPreview(widget.fileName);
    }
  }

  // ✅ Zoomable Image with InteractiveViewer (Native Flutter)
  Widget _zoomableImage() {
    return InteractiveViewer(
      panEnabled: false,
      // Disable pan, focus on zoom
      boundaryMargin: EdgeInsets.all(20),
      minScale: 0.5,
      maxScale: 4.0,
      child: Center(
        child: NetworkImageWidget(
          fit: BoxFit.contain,
          imageUrl: widget.urlFile,
          lastName: "",
          firstName: 'Document',
          errorWidget: SvgPicture.asset(
            AssetsImage.documentSvg,
            width: 100,
            height: 100,
          ),
        ),
      ),
    );
  }

  // Office docs preview/message
  Widget _officeDocumentPreview(String fileName) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(AssetsImage.documentSvg, height: 80),
        SizedBox(height: 16),
        AppText(text: fileName, textSize: 16.0, fontWeight: FontWeight.w600),
      ],
    );
  }

  Future<void> downloadAndShareFile() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/${widget.fileName}';

      await Dio().download(widget.urlFile, filePath);

      await SharePlus.instance.share(
        ShareParams(
          title: 'IDX Client',

          files: [XFile(filePath)],
          fileNameOverrides: [widget.fileName],
        ),
      );
    } catch (e) {
      debugPrint('Error: $e');
    }
  }
}
