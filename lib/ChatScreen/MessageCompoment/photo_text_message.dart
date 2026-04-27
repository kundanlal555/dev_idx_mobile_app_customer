import 'package:chewie/chewie.dart';
import '../../ShinnerLoader/shimmer_widget.dart';
import 'package:video_player/video_player.dart';

import '../../AppUtils/app_export_file.dart';

class PhotoTextMessageCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String filetype;
  final String content;
  final String ?fileName;
  final bool sender;


  const PhotoTextMessageCard({
    super.key,
    required this.imageUrl,
    required this.filetype,
    required this.content,
    this.name = "",
    this.fileName,
    required  this.sender
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Enhanced logging
        Navigator.pushNamed(
          context,
          previewPhotoPage,
          arguments: {"urlFile": imageUrl, "filetype": filetype, "reason": "",
            "fileName":fileName,

          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: filetype.toLowerCase() == "pdf"?80 :

                  filetype.toLowerCase() == "mp4" ||filetype.toLowerCase() == "mp3" || isImageFile(filetype.toLowerCase()) ? 200 : null,
              child: _buildContent(context, content),
            ),
            content==""?SizedBox.shrink():   commonVerticalSpace(0.01),
            content==""?SizedBox.shrink():     AppText(text: content, textSize: 14.0, maxlines: 2,

              color:   sender?AppColors.whiteColor:null
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String content) {
    if (filetype.toLowerCase() == "pdf") {
      return _buildPdfViewer(context);
    } else if (filetype.toLowerCase() == "mp4" ||
        filetype.toLowerCase() == "mp3") {
      return FullVideoPlayer(imageUrl);
    }
    else if (isImageFile(filetype.toLowerCase())) {
      return NetworkImageWidget(
        imageUrl: imageUrl,
        firstName: name,
        lastName: "",

        fit: BoxFit.cover,

        loadingWidget: ShimmerWidget.rectangular(height: 400),
      );
    }
    else
      {
        return  Container(
          padding: const EdgeInsets.all(15),

          decoration: BoxDecoration(
            color:
            Theme
                .of(
              navigatorGlobalKey.currentState!.context,
            )
                .colorScheme
                .surfaceDim,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                AssetsImage.documentSvg,
                width: 40,
                height: 40,
                color:
                Theme
                    .of(
                  navigatorGlobalKey.currentState!.context,
                )
                    .iconTheme
                    .color,
              ),

              commonHorizontalSpace(0.04),
              Expanded(
                child: AppText(text: fileName??"2", textSize: 14.0, lineHeight: 1.4,

                ),
              ),
            ],
          ),
        );
      }
    }

    Widget _buildPdfViewer(BuildContext context) {
      return InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            previewPhotoPage,
            arguments: {
              "urlFile": imageUrl,
              "filetype": filetype,
              "reason": "",
              "fileName":fileName,
            },
          );
        },
        child: Container(
          padding: const EdgeInsets.all(15),

          decoration: BoxDecoration(
            color:
            Theme
                .of(
              navigatorGlobalKey.currentState!.context,
            )
                .colorScheme
                .surfaceDim,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                AssetsImage.documentSvg,
                width: 40,
                height: 40,
                color:
                Theme
                    .of(
                  navigatorGlobalKey.currentState!.context,
                )
                    .iconTheme
                    .color,
              ),

              commonHorizontalSpace(0.04),
              Expanded(
                child: AppText(text: fileName??"2", textSize: 14.0, lineHeight: 1.4,

                ),
              ),
            ],
          ),
        ),
      );

    }
  }

  class FullVideoPlayer extends StatefulWidget {
  String name;

  FullVideoPlayer(this.name, {super.key});

  @override
  State<FullVideoPlayer> createState() => _FullVideoPlayerState();
  }

  class _FullVideoPlayerState extends State<FullVideoPlayer> {
  late VideoPlayerController videoPlayerController;
  ChewieController? chewieController;
  bool load = true;

  @override
  void initState() {
  super.initState();
  _initPlayer();
  }

  void _initPlayer() async {
  videoPlayerController = VideoPlayerController.networkUrl(
  Uri.parse(widget.name),
  );
  await videoPlayerController.initialize().then((val) {
  setState(() {
  load = false;
  });
  });

  chewieController = ChewieController(
  allowFullScreen: true,
  videoPlayerController: videoPlayerController,
  autoPlay: false,
  fullScreenByDefault: true,
  looping: false,
  deviceOrientationsAfterFullScreen: [DeviceOrientation.portraitUp],
  // additionalOptions: (context) {
  //   return <OptionItem>[
  //     OptionItem(
  //       iconData: Icons.chat,
  //       title: 'Option 1',
  //       onTap: (BuildContext context) {},
  //     ),
  //     OptionItem(
  //       onTap: (BuildContext context) {},
  //       iconData: Icons.share,
  //       title: 'Option 2',
  //     ),
  //   ];
  // },
  );
  }

  @override
  void dispose() {
  videoPlayerController.dispose();
  chewieController?.dispose();
  super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  return load
  ? ShimmerWidget.rectangular(height: 400)
      : chewieController != null
  ? Chewie(controller: chewieController!)
      : ShimmerWidget.rectangular(height: 400);
  }
  }
