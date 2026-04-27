// import '../../AppUtils/app_export_file.dart';
//
// const double BUBBLE_RADIUS_AUDIO = 16;
//
// ///basic chat bubble type audio message widget
// ///
// /// [onSeekChanged] double pass function to take actions on seek changes
// ///
// /// [onPlayPauseButtonClick] void function to handle play pause button click
// ///
// /// [isPlaying],[isPause] parameters to handle playing state
// ///
// ///[duration] is the duration of the audio message in seconds
// ///
// ///[position] is the current position of the audio message playing in seconds
// ///
// ///[isLoading] is the loading state of the audio
// ///
// ///ex:- fetching from internet or loading from local storage
// ///
// ///chat bubble [BorderRadius] can be customized using [bubbleRadius]
// ///
// ///chat bubble color can be customized using [color]
// ///
// ///chat bubble tail can be customized  using [tail]
// ///
// ///message sender can be changed using [isSender]
// ///
// ///[sent],[delivered] and [seen] can be used to display the message state
// ///
// ///chat bubble [TextStyle] can be customized using [textStyle]
//
// class BubbleNormalAudio extends StatelessWidget {
//   final void Function(double value) onSeekChanged;
//   final void Function() onPlayPauseButtonClick;
//   final bool isPlaying;
//   final bool isPause;
//   final double? duration;
//   final double? position;
//   final bool isLoading;
//   final double bubbleRadius;
//   final bool isSender;
//   final Color color;
//   final bool tail;
//   final bool sent;
//   final bool delivered;
//   final bool seen;
//   final TextStyle textStyle;
//   final BoxConstraints? constraints;
//
//   const BubbleNormalAudio({
//     Key? key,
//     required this.onSeekChanged,
//     required this.onPlayPauseButtonClick,
//     this.isPlaying = false,
//     this.constraints,
//     this.isPause = false,
//     this.duration,
//     this.position,
//     this.isLoading = true,
//     this.bubbleRadius = BUBBLE_RADIUS_AUDIO,
//     this.isSender = true,
//     this.color = Colors.white70,
//     this.tail = true,
//     this.sent = false,
//     this.delivered = false,
//     this.seen = false,
//     this.textStyle = const TextStyle(
//       color: Colors.black87,
//       fontSize: 12,
//     ),
//   }) : super(key: key);
//
//   ///chat bubble builder method
//   @override
//   Widget build(BuildContext context) {
//     bool stateTick = false;
//     Icon? stateIcon;
//
//
//     return  Container(
//       color: Colors.transparent,
//       constraints: constraints ??
//           BoxConstraints(
//               maxWidth: MediaQuery.of(context).size.width * 0.85,
//               maxHeight: 80),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
//         child: Container(
//           decoration: BoxDecoration(
//             color: color,
//             borderRadius: BorderRadius.circular(10)
//             // borderRadius: BorderRadius.only(
//             //   topLeft: Radius.circular(bubbleRadius),
//             //   topRight: Radius.circular(bubbleRadius),
//             //   bottomLeft: Radius.circular(tail
//             //       ? isSender
//             //       ? bubbleRadius
//             //       : 0
//             //       : BUBBLE_RADIUS_AUDIO),
//             //   bottomRight: Radius.circular(tail
//             //       ? isSender
//             //       ? 0
//             //       : bubbleRadius
//             //       : BUBBLE_RADIUS_AUDIO),
//             // ),
//           ),
//           child: Stack(
//             children: [
//               Row(
//                 children: [
//                   RawMaterialButton(
//                     onPressed: onPlayPauseButtonClick,
//                     elevation: 1.0,
//                     fillColor: Theme.of(context).scaffoldBackgroundColor,
//                     padding: EdgeInsets.all(0.0),
//                     shape: CircleBorder(),
//                     child: !isPlaying
//                         ? Icon(
//                       Icons.play_arrow,
//                       size: 30.0,
//
//                     )
//                         : isLoading
//                         ? CircularProgressIndicator()
//                         : isPause
//                         ? Icon(
//                       Icons.play_arrow,
//                       size: 30.0,
//                     )
//                         : Icon(
//                       Icons.pause,
//                       size: 30.0,
//                     ),
//                   ),
//                   Expanded(
//                     child: Slider(
//                       min: 0.0,
//                       max: duration ?? 0.0,
//                       value: position ?? 0.0,
//                       onChanged: onSeekChanged,
//                     ),
//                   ),
//                 ],
//               ),
//               Positioned(
//                 bottom: 6,
//                 right: 25,
//                 child: AppText(
//                   text:
//                   audioTimer(duration ?? 0.0, position ?? 0.0),
//             textSize: 12.0,
//                 ),
//               ),
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   String audioTimer(double duration, double position) {
//     return '${(duration ~/ 60).toInt()}:${(duration % 60).toInt().toString().padLeft(2, '0')}/${position ~/ 60}:${(position % 60).toInt().toString().padLeft(2, '0')}';
//   }
// }

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../../AppUtils/app_export_file.dart';

const double BUBBLE_RADIUS_AUDIO = 16;

class BubbleNormalAudio extends StatefulWidget {
  final String audioUrl;
  final double bubbleRadius;
  final bool isSender;
  final Color color;
  final bool tail;
  final BoxConstraints? constraints;
  final bool isAudio;
  final bool ?audioStop;

  const BubbleNormalAudio({
    super.key,
    required this.audioUrl,
    this.bubbleRadius = BUBBLE_RADIUS_AUDIO,
    required this.isSender,
    this.color = Colors.white70,
    this.tail = true,
    this.audioStop=false,
    this.constraints,
    required this.isAudio,
  });

  @override
  State<BubbleNormalAudio> createState() => _BubbleNormalAudioState();
}

class _BubbleNormalAudioState extends State<BubbleNormalAudio>
    with SingleTickerProviderStateMixin {
  bool isPlaying = false;
  bool isLoading = true;
  double? duration;
  double? position;
  StreamSubscription<PlayerState>? _playingSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<void>? _completionSubscription;

  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      setState(() => isLoading = true);
      // ✅ CRITICAL FIX: Load audio source FIRST to trigger duration
      checkTimeAudio();
      // 1. Player State ✅
      _playingSubscription = _audioPlayer.onPlayerStateChanged.listen((
        PlayerState state,
      ) {
        if (mounted) {
          setState(() {
            isPlaying = state == PlayerState.playing;
          });
        }
      });

      // 2. Position ✅
      _positionSubscription = _audioPlayer.onPositionChanged.listen((
        Duration pos,
      ) {
        if (mounted) {
          setState(() => position = pos.inSeconds.toDouble());
        }
      });

      // 3. Duration ✅
      _durationSubscription = _audioPlayer.onDurationChanged.listen((
        Duration? dur,
      ) {
        if (mounted && dur != null) {
          setState(() => duration = dur.inSeconds.toDouble());
        }
      });

      // 4. Completion ✅
      _completionSubscription = _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted) {
          setState(() {
            position = 0;
            isPlaying = false;
          });
        }
      });
      setState(() => isLoading = false);
    } catch (e) {
      debugPrint('Audio init failed: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> checkTimeAudio() async {
    try {
      // ✅ Use play() WITHOUT UrlSource after setUrl()
      await _audioPlayer.play(
        widget.isAudio == false
            ? DeviceFileSource(
              widget.audioUrl,
              mimeType: _getMimeType(widget.audioUrl),
            )
            : UrlSource(
              widget.audioUrl,
              mimeType: _getMimeType(widget.audioUrl),
            ),
      );
      await _audioPlayer.pause();
    } catch (e) {
      debugPrint('Play/pause error: $e');
    }
  }

  Future<void> togglePlayPause() async {
    try {
      if (isPlaying) {
        await _audioPlayer.pause();
      } else {
        // ✅ Use play() WITHOUT UrlSource after setUrl()
        await _audioPlayer.play(
          widget.isAudio == false
              ? DeviceFileSource(
                widget.audioUrl,
                mimeType: _getMimeType(widget.audioUrl),
              )
              : UrlSource(
                widget.audioUrl,
                mimeType: _getMimeType(widget.audioUrl),
              ),
        );
      }
    } catch (e) {
      debugPrint('Play/pause error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (position ?? 0) / (duration ?? 1);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Play/Pause Button
        widget.audioStop==true? SizedBox(): RawMaterialButton(
          constraints: BoxConstraints(maxWidth: 45.0, minHeight: 45.0),
          onPressed: togglePlayPause,
          elevation: 1.0,
          fillColor: AppColors.backgroundColor,
          padding: const EdgeInsets.all(8.0),
          shape: CircleBorder(),
          child:
              isLoading
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 28,
                    color: Colors.black87,
                  ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 10, right: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ FIXED Progress Bar
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        // Background track
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        // Progress fill ✅ NOW SHOWS COLOR
                        GestureDetector(
                          onHorizontalDragUpdate: (details) {
                            final percentage =
                                details.localPosition.dx / constraints.maxWidth;
                            final newPos = (percentage * (duration ?? 1)).clamp(
                              0.0,
                              duration ?? 1,
                            );
                            _audioPlayer.seek(
                              Duration(seconds: newPos.toInt()),
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 100),
                            width:
                                constraints.maxWidth * progress.clamp(0.0, 1.0),
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.blue, // ✅ VISIBLE COLOR
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 15),
                // Time labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      text: _formatTime(position ?? 0),
                      textSize: 14.0,
                      color:
                          widget.isSender == true ? AppColors.whiteColor : null,
                    ),
                    AppText(
                      text: _formatTime(duration ?? 0),
                      textSize: 14.0,
                      color:
                          widget.isSender == true ? AppColors.whiteColor : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getMimeType(String url) {
    final extension = url.split('.').last.toLowerCase();
    return switch (extension) {
      'mp3' => 'audio/mpeg',
      'm4a' => 'audio/mp4', // ✅ Your S3 URL
      'aac' => 'audio/aac',
      'wav' => 'audio/wav',
      'ogg' => 'audio/ogg',
      'opus' => 'audio/ogg',
      _ => 'audio/mpeg',
    };
  }

  String _formatTime(double seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(1, '0');
    final secs = (seconds % 60).toInt().toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();

    _audioPlayer.dispose();
    super.dispose();
  }
}
