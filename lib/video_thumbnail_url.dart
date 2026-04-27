import 'dart:io';

import 'package:video_thumbnail/video_thumbnail.dart';

import 'AppUtils/app_export_file.dart';
import 'ShinnerLoader/shimmer_widget.dart';

class VideoThumbFromUrl extends StatefulWidget {
  final String videoUrl;

  const VideoThumbFromUrl({super.key, required this.videoUrl});

  @override
  State<VideoThumbFromUrl> createState() => _VideoThumbFromUrlState();
}

class _VideoThumbFromUrlState extends State<VideoThumbFromUrl> {
  String? _thumbPath;

  @override
  void initState() {
    super.initState();
    _generateThumb();
  }

  Future<void> _generateThumb() async {
    try {
      _thumbPath = await VideoThumbnail.thumbnailFile(
        video: widget.videoUrl,
        imageFormat: ImageFormat.PNG,
        maxHeight: 200,
        timeMs: 1500,
        quality: 85,
      );
    } catch (_) {} // Silent fail
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child:
          _thumbPath != null
              ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(_thumbPath!), fit: BoxFit.cover),
                  Center(
                    child: Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              )
              : ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: SizedBox(
                  width: 380,
                  height: 300,
                  child: ShimmerWidget.rectangular(
                    height: 25,
                    width: MediaQuery.of(context).size.width / 7.2,
                  ),
                ),
              ),
    );
  }
}
