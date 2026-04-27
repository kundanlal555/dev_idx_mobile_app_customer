// // import 'dart:async';
// //
// // import 'package:audioplayers/audioplayers.dart';
// // import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
// // import '../AppUtils/app_export_file.dart';
// // import '../ChatScreen/chat_call_page.dart' as AvatarColorGenerator;
// // import 'Controller/video_call_controller.dart';
// // import 'call_helper.dart';
// //
// // class VideoCallPage extends StatefulWidget {
// //   final bool isIncoming;
// //
// //   const VideoCallPage({super.key, this.isIncoming = false});
// //
// //   @override
// //   State<VideoCallPage> createState() => _VideoCallPageState();
// // }
// //
// // class _VideoCallPageState extends State<VideoCallPage> {
// //   // Ringing countdown timer
// //   int _remainingSeconds = 40;
// //   Timer? _ringTimer;
// //   bool _isRinging = false;
// //   VideoCallController? _controller;
// //   bool _didHandleEnd = false;
// //   @override
// //   void initState() {
// //     super.initState();
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       _controller = context.read<VideoCallController>();
// //       if (widget.isIncoming) {
// //         _controller!.acceptCall();
// //       } else {
// //         _controller!.initiateCall();
// //       }
// //     });
// //   }
// //
// //   void _startRingTimer() {
// //     _ringTimer?.cancel();
// //     _remainingSeconds = 40;
// //     if (_controller!.status == CallStatus.ringing)
// //       _startRinging();
// //     else {
// //       if (!mounted) {
// //         _stopRinging();
// //       }
// //     }
// //
// //     _ringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
// //       if (!mounted) {
// //         timer.cancel();
// //         return;
// //       }
// //       setState(() {
// //         _remainingSeconds--;
// //       });
// //       if (_remainingSeconds <= 0) {
// //         _stopRinging();
// //         _controller!.leaveCall();
// //         if (mounted && Navigator.canPop(context)) {
// //           Navigator.pop(context);
// //         }
// //       }
// //     });
// //   }
// //
// //   void _stopRingTimer() {
// //     _ringTimer?.cancel();
// //     _ringTimer = null;
// //     _stopRinging();
// //   }
// //
// //   void _startRinging() {
// //     if (_isRinging) return; // Prevent double-start
// //     _isRinging = true;
// //     debugPrint('📞 Starting ringtone');
// //     try {
// //       FlutterRingtonePlayer().play(
// //         fromAsset: AssetsImage.soundEffect,
// //
// //         looping: true, // Android API >= 28 only
// //         volume: 1.0, // Android API >= 28 only
// //         asAlarm: true, // plays even in silent/vibration mode
// //       );
// //     } catch (e) {
// //       debugPrint('📞 Ringtone error: $e');
// //     }
// //   }
// //
// //   void _stopRinging() {
// //     _isRinging = false;
// //     debugPrint('📞 Stopping ringtone');
// //     try {
// //       FlutterRingtonePlayer().stop();
// //     } catch (e) {
// //       debugPrint('📞 Ringtone stop error: $e');
// //     }
// //   }
// //
// //   @override
// //   void dispose() {
// //     _ringTimer?.cancel();
// //     _stopRingTimer();
// //
// //     _stopRinging();
// //     CallHelper.resetCallState();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: PreferredSize(
// //         preferredSize: const Size.fromHeight(kToolbarHeight),
// //         child: Consumer<VideoCallController>(
// //           builder: (context, controller, _) {
// //             return customAppBar(
// //               title: controller.audioOnly ? "Audio" : "Video",
// //             );
// //           },
// //         ),
// //       ),
// //       backgroundColor: Theme.of(context).colorScheme.secondaryFixed,
// //       body: Center(
// //         child: Consumer<VideoCallController>(
// //           builder: (context, controller, _) {
// //             printLog("controller.status", controller.status.toString());
// //             switch (controller.status) {
// //               case CallStatus.idle:
// //                 return widget.isIncoming
// //                     ? _buildIncoming(context, controller)
// //                     : _buildConnecting(context, controller);
// //               case CallStatus.ringing:
// //                 return _buildRinging(context, controller);
// //               case CallStatus.connecting:
// //                 _stopRingTimer();
// //                 return _buildConnecting(context, controller);
// //               case CallStatus.inCall:
// //                 _stopRingTimer();
// //                 return _buildInCall(context);
// //               case CallStatus.ended:
// //                 _stopRingTimer();
// //
// //                 if (!_didHandleEnd) {
// //                   _didHandleEnd = true;
// //                   WidgetsBinding.instance.addPostFrameCallback((_) {
// //                     if (!mounted) return;
// //                     if (Navigator.canPop(context)) {
// //                       Navigator.pop(context);
// //                     }
// //                   });
// //                 }
// //                 return const SizedBox.shrink();
// //               case CallStatus.error:
// //                 _stopRingTimer();
// //                 return _buildError(context, controller);
// //
// //                 return const SizedBox.shrink();
// //             }
// //           },
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildAvatar(VideoCallController controller) {
// //     return CircleAvatar(
// //       radius: 55,
// //
// //       backgroundColor: AvatarColorGenerator.getColor(
// //         controller.otherUserName,
// //       ),
// //       foregroundColor: AvatarColorGenerator.getColor(
// //         controller.otherUserName,
// //       ),
// //       backgroundImage:
// //           controller.otherUserAvatar != null &&
// //                   controller.otherUserAvatar!.isNotEmpty
// //               ? NetworkImage(controller.otherUserAvatar!)
// //               : null,
// //       child:
// //           controller.otherUserAvatar == null ||
// //                   controller.otherUserAvatar!.isEmpty
// //               ? AppText(
// //                 text:
// //                     controller.otherUserName.isNotEmpty
// //                         ? controller.otherUserName[0].toUpperCase()
// //                         : "?",
// //                 textSize: 40.0,
// //                 style: AppTextStyle.title,
// //                 lineHeight: 1.5,
// //             maxlines: 2,
// //               )
// //               : null,
// //     );
// //   }
// //
// //   void popOrGoHome(BuildContext context) {
// //     Navigator.pop(context);
// //     // if (Navigator.canPop(context)) {
// //     //   Navigator.pop(context);
// //     // } else {
// //     //   Navigator.pushNamedAndRemoveUntil(
// //     //     context,
// //     //     HomeRoute,
// //     //         (Route<dynamic> route) => false,
// //     //     arguments: {"selectTable": "Chat"},
// //     //   );
// //     // }
// //   }
// //
// //   /// Incoming call — accept / decline
// //   Widget _buildIncoming(BuildContext context, VideoCallController controller) {
// //     return SafeArea(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.center,
// //           children: [
// //             const Spacer(flex: 2),
// //             _buildAvatar(controller),
// //             const SizedBox(height: 24),
// //             Padding(
// //               padding: const EdgeInsets.only(left: 14,right: 14),
// //               child: AppText(
// //                 text: controller.otherUserName,
// //                 textSize: 26.0,
// //                 style: AppTextStyle.medium,
// //                 lineHeight: 1.5,
// //                 maxlines: 2,
// //               ),
// //             ),
// //             const SizedBox(height: 8),
// //             AppText(
// //               text:
// //                   controller.audioOnly
// //                       ? "Incoming voice call..."
// //                       : "Incoming video call...",
// //               textSize: 16.0,
// //               style: AppTextStyle.regular,
// //               lineHeight: 1.5,
// //             ),
// //             const Spacer(flex: 3),
// //             Padding(
// //               padding: const EdgeInsets.symmetric(horizontal: 60),
// //               child: Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   _buildCircleButton(
// //                     icon: Icons.call_end,
// //                     color: Colors.red,
// //                     label: "Decline",
// //                     onTap: () {
// //                       controller.declineCall();
// //                     },
// //                   ),
// //                   _buildCircleButton(
// //                     icon: Icons.call,
// //                     color: Colors.green,
// //                     label: "Accept",
// //                     onTap: () => controller.acceptCall(),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             const SizedBox(height: 60),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   /// Outgoing call — ringing, waiting for remote to accept
// //   Widget _buildRinging(BuildContext context, VideoCallController controller) {
// //     // Start countdown timer when ringing starts
// //     if (_ringTimer == null || !_ringTimer!.isActive) {
// //       _startRingTimer();
// //     }
// //
// //     return SafeArea(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: Center(
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.center,
// //             children: [
// //               const Spacer(flex: 2),
// //               _buildAvatar(controller),
// //               const SizedBox(height: 24),
// //               Padding(
// //                 padding: const EdgeInsets.only(left: 14,right: 14),
// //                 child: AppText(
// //                   text: controller.otherUserName,
// //                   textSize: 26.0,
// //                   style: AppTextStyle.medium,
// //                   lineHeight: 1.5,
// //                   maxlines: 2,
// //                   textAlign: TextAlign.center,
// //                 ),
// //               ),
// //               const SizedBox(height: 12),
// //               // Ringing bell icon + text
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.center,
// //                 children: [
// //                   Icon(
// //                     Icons.notifications_active,
// //                     color: Colors.green[400],
// //                     size: 22,
// //                   ),
// //                   const SizedBox(width: 8),
// //                   AppText(
// //                     text: "Ringing...",
// //                     textSize: 16.0,
// //                     style: AppTextStyle.medium,
// //                     lineHeight: 1.5,
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 12),
// //               // Countdown timer
// //               AppText(
// //                 text: "0:${_remainingSeconds.toString().padLeft(2, '0')}",
// //                 textSize: 32.0,
// //                 style: AppTextStyle.regular,
// //                 lineHeight: 1.5,
// //               ),
// //               const Spacer(flex: 3),
// //               _buildCircleButton(
// //                 icon: Icons.call_end,
// //                 color: Colors.red,
// //                 label: "Cancel",
// //                 onTap: () {
// //                   _stopRingTimer();
// //                   controller.cancelCall(context);
// //                 },
// //               ),
// //               const SizedBox(height: 60),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   /// Connecting to Jitsi room
// //   Widget _buildConnecting(
// //     BuildContext context,
// //     VideoCallController controller,
// //   ) {
// //     return SafeArea(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.center,
// //           children: [
// //             const Spacer(flex: 2),
// //             _buildAvatar(controller),
// //             const SizedBox(height: 24),
// //             Padding(
// //               padding: const EdgeInsets.all(8.0),
// //               child: AppText(
// //                 text: controller.otherUserName,
// //                 textSize: 26.0,
// //                 style: AppTextStyle.title,
// //                 lineHeight: 1.5,
// //                 maxlines: 2,
// //               ),
// //             ),
// //
// //             const SizedBox(height: 8),
// //             AppText(
// //               text: "Connecting...",
// //               textSize: 16.0,
// //               style: AppTextStyle.regular,
// //               lineHeight: 1.5,
// //             ),
// //             const SizedBox(height: 40),
// //             const CircularProgressIndicator(color: Colors.white),
// //             const Spacer(flex: 3),
// //             _buildCircleButton(
// //               icon: Icons.call_end,
// //               color: Colors.red,
// //               label: "Cancel",
// //               onTap: () {
// //                 controller.leaveCall();
// //                 popOrGoHome(context);
// //               },
// //             ),
// //             const SizedBox(height: 60),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildInCall(BuildContext context) {
// //     final controller = context.read<VideoCallController>();
// //     return SafeArea(
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.center,
// //         children: [
// //           const Spacer(flex: 2),
// //           _buildAvatar(controller),
// //           const SizedBox(height: 24),
// //           Padding(
// //             padding: const EdgeInsets.only(left: 14,right: 14),
// //             child: AppText(
// //               text: controller.otherUserName,
// //               textSize: 26.0,
// //               style: AppTextStyle.medium,
// //               lineHeight: 1.5,
// //               maxlines: 2,
// //             ),
// //           ),
// //           const SizedBox(height: 12),
// //           AppText(
// //             text: "Call in progress...",
// //             textSize: 16.0,
// //             style: AppTextStyle.regular,
// //             lineHeight: 1.5,
// //           ),
// //           const Spacer(flex: 3),
// //           _buildCircleButton(
// //             icon: Icons.call_end,
// //             color: Colors.red,
// //             label: "End Call",
// //             onTap: () {
// //               controller.leaveCall();
// //               popOrGoHome(context);
// //             },
// //           ),
// //           const SizedBox(height: 60),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildError(BuildContext context, VideoCallController controller) {
// //     final rawMessage = controller.errorMessage ?? "Call failed";
// //     final isNoAnswer = rawMessage == "No answer";
// //     final isDeclined = rawMessage == "Call declined";
// //     final message = isNoAnswer ? "No answering phone" : rawMessage;
// //
// //     return SafeArea(
// //       child: Center(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             // Avatar
// //             _buildAvatar(controller),
// //             const SizedBox(height: 24),
// //             Padding(
// //               padding: const EdgeInsets.only(left: 14,right: 14),
// //               child: AppText(
// //                 text: controller.otherUserName,
// //                 textSize: 26.0,
// //                 style: AppTextStyle.medium,
// //                 lineHeight: 1.5,
// //                 maxlines: 2,
// //               ),
// //             ),
// //             const SizedBox(height: 16),
// //             // Status icon + message
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Icon(
// //                   isNoAnswer
// //                       ? Icons.call_missed
// //                       : isDeclined
// //                       ? Icons.call_end
// //                       : Icons.error_outline,
// //                   color: Colors.red,
// //                   size: 24,
// //                 ),
// //                 const SizedBox(width: 8),
// //                 AppText(
// //                   text: message,
// //                   style: AppTextStyle.medium,
// //                   lineHeight: 1.5,
// //                   color: Colors.red,
// //                   textSize: 19.0,
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 40),
// //             // Close button (auto-closes after 2s from controller)
// //             _buildCircleButton(
// //               icon: Icons.close,
// //               color: Colors.grey[700]!,
// //               label: "Close",
// //               onTap: () => Navigator.pop(context),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildCircleButton({
// //     required IconData icon,
// //     required Color color,
// //     required String label,
// //     required VoidCallback onTap,
// //   }) {
// //     return Column(
// //       children: [
// //         GestureDetector(
// //           onTap: onTap,
// //           child: CircleAvatar(
// //             radius: 32,
// //             backgroundColor: color,
// //             child: Icon(icon, color: Colors.white, size: 30),
// //           ),
// //         ),
// //         const SizedBox(height: 8),
// //         AppText(text: label, textSize: 18.0),
// //       ],
// //     );
// //   }
// // }
// import 'dart:async';
//
// import 'package:audioplayers/audioplayers.dart';
// import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
// import '../AppUtils/app_export_file.dart';
// import '../ChatScreen/chat_call_page.dart' as AvatarColorGenerator;
// import 'Controller/video_call_controller.dart';
// import 'call_helper.dart';
//
// class VideoCallPage extends StatefulWidget {
//   final bool isIncoming;
//   final int? chatId;
//   final int? otherUserId;
//   final String otherUserName;
//   final String? otherUserAvatar;
//   final bool audioOnly;
//   final int? chatGroupId;
//   final List<int>? groupUserIds;
//
//   int? callId;
//
//   String? roomName;
//   String? jwt;
//   String? meetingUrl;
//
//   VideoCallPage({
//     super.key,
//     this.isIncoming = false,
//     this.chatId,
//     this.otherUserId,
//     required this.otherUserName,
//     this.otherUserAvatar,
//     required this.audioOnly,
//     this.chatGroupId,
//     this.groupUserIds,
//     this.roomName,
//     this.callId,
//     this.meetingUrl,
//     this.jwt,
//
//   });
//
//   @override
//   State<VideoCallPage> createState() => _VideoCallPageState();
// }
//
// class _VideoCallPageState extends State<VideoCallPage> {
//   // Single ringtone player instance — using FlutterRingtonePlayer() each
//   // time creates a new object, and stop() on a different instance may not
//   // reach the native player that play() started.
//   final _ringtonePlayer = FlutterRingtonePlayer();
//
//   // Ringing countdown timer
//   int _remainingSeconds = 40;
//   Timer? _ringTimer;
//   bool _isRinging = false;
//   VideoCallController? _controller;
//   bool _didHandleEnd = false;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _controller = context.read<VideoCallController>();
//       _controller!.configureCall(
//         otherUserName:widget.otherUserName ,
//         jwt:widget.jwt ,
//
//         audioOnly:widget.audioOnly ,
//         callId: widget.callId,
//         chatGroupId: widget.chatGroupId,
//         chatId:widget.chatId ,
//         groupUserIds: widget.groupUserIds,
//         isIncoming:widget.isIncoming ,
//         meetingUrl: widget.meetingUrl,
//         otherUserAvatar: widget.otherUserAvatar,
//         otherUserId: widget.otherUserId,
//         roomName: widget.roomName,
//         backButton: true
//       );
//       // Listen for status changes to stop ringing reliably —
//       // not as a side effect inside builder.
//       _controller!.addListener(_onStatusChanged);
//
//     });
//   }
//
//   void _onStatusChanged() {
//     if (!mounted || _controller == null) return;
//     final status = _controller!.status;
//     // Stop ringing the moment status leaves "ringing"
//     if (status != CallStatus.ringing && status != CallStatus.idle) {
//       _stopRingTimer();
//     }
//   }
//
//   void _startRingTimer() {
//     _ringTimer?.cancel();
//     _remainingSeconds = 40;
//     if (_controller!.status == CallStatus.ringing)
//       _startRinging();
//     else {
//       if (!mounted) {
//         _stopRinging();
//       }
//     }
//
//     _ringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (!mounted) {
//         timer.cancel();
//         return;
//       }
//       setState(() {
//         _remainingSeconds--;
//       });
//       if (_remainingSeconds <= 0) {
//         _stopRinging();
//         _controller!.leaveCall();
//       }
//     });
//   }
//
//   void _stopRingTimer() {
//     _ringTimer?.cancel();
//     _ringTimer = null;
//     _stopRinging();
//   }
//
//   void _startRinging() {
//     if (_isRinging) return; // Prevent double-start
//     _isRinging = true;
//     debugPrint('📞 Starting ringtone');
//     try {
//       _ringtonePlayer.play(
//         fromAsset: AssetsImage.soundEffect,
//
//         looping: true, // Android API >= 28 only
//         volume: 1.0, // Android API >= 28 only
//         asAlarm: true, // plays even in silent/vibration mode
//       );
//     } catch (e) {
//       debugPrint('📞 Ringtone error: $e');
//     }
//   }
//
//   void _stopRinging() {
//     _isRinging = false;
//     debugPrint('📞 Stopping ringtone');
//     try {
//       _ringtonePlayer.stop();
//       // Redundant delayed stop — the play() platform channel is async,
//       // so if stop() arrives before the native player has started,
//       // it's a no-op and the ring continues. A second stop 300ms later
//       // catches that race.
//       Future.delayed(const Duration(milliseconds: 300), () {
//         try {
//           _ringtonePlayer.stop();
//         } catch (_) {}
//       });
//     } catch (e) {
//       debugPrint('📞 Ringtone stop error: $e');
//     }
//   }
//
//   @override
//   void dispose() {
//     _controller?.removeListener(_onStatusChanged);
//     _ringTimer?.cancel();
//     _ringTimer = null;
//     // Force-stop ringing unconditionally on dispose — don't rely on the
//     // _isRinging guard, because the sound may be playing on the alarm
//     // stream which a previous stop() call didn't reach.
//     _isRinging = false;
//     try {
//       _ringtonePlayer.stop();
//     } catch (_) {}
//     CallHelper.resetCallState();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(kToolbarHeight),
//         child: Consumer<VideoCallController>(
//           builder: (context, controller, _) {
//             return customAppBar(
//               title: controller.audioOnly??false ? "Audio" : "Video",
//             );
//           },
//         ),
//       ),
//       backgroundColor: Theme.of(context).colorScheme.secondaryFixed,
//       body: Center(
//         child: Consumer<VideoCallController>(
//           builder: (context, controller, _) {
//             printLog("controller.status", controller.status.toString());
//             switch (controller.status) {
//               case CallStatus.idle:
//                 return widget.isIncoming
//                     ? _buildIncoming(context, controller)
//                     : _buildConnecting(context, controller);
//               case CallStatus.ringing:
//                 return _buildRinging(context, controller);
//               case CallStatus.connecting:
//                 return _buildConnecting(context, controller);
//               case CallStatus.inCall:
//                 return _buildInCall(context);
//               case CallStatus.ended:
//                 if (!_didHandleEnd) {
//                   _didHandleEnd = true;
//                   WidgetsBinding.instance.addPostFrameCallback((_) {
//                     if (!mounted) return;
//                     if (Navigator.canPop(context)) {
//                       Navigator.pop(context);
//                     }
//                   });
//                 }
//                 return const SizedBox.shrink();
//               case CallStatus.error:
//                 return _buildError(context, controller);
//
//                 return const SizedBox.shrink();
//             }
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildAvatar(VideoCallController controller) {
//     return CircleAvatar(
//       radius: 55,
//
//       backgroundColor: AvatarColorGenerator.getColor(
//         controller.otherUserName?[0]??"L",
//       ),
//       foregroundColor: AvatarColorGenerator.getColor(
//         controller.otherUserName?[0]??"L",
//       ),
//       backgroundImage:
//           controller.otherUserAvatar != null &&
//                   controller.otherUserAvatar!.isNotEmpty
//               ? NetworkImage(controller.otherUserAvatar!)
//               : null,
//       child:
//           controller.otherUserAvatar == null ||
//                   controller.otherUserAvatar!.isEmpty
//               ? AppText(
//                 text:
//                     controller.otherUserName?.isNotEmpty??false
//                         ? controller.otherUserName != null? controller.otherUserName![0].toUpperCase():
//                         "?":"",
//                 textSize: 40.0,
//                 style: AppTextStyle.title,
//                 lineHeight: 1.5,
//                 maxlines: 2,
//               )
//               : null,
//     );
//   }
//
//   void popOrGoHome(BuildContext context) {
//     Navigator.pop(context);
//     // if (Navigator.canPop(context)) {
//     //   Navigator.pop(context);
//     // } else {
//     //   Navigator.pushNamedAndRemoveUntil(
//     //     context,
//     //     HomeRoute,
//     //         (Route<dynamic> route) => false,
//     //     arguments: {"selectTable": "Chat"},
//     //   );
//     // }
//   }
//
//   /// Incoming call — accept / decline
//   Widget _buildIncoming(BuildContext context, VideoCallController controller) {
//     return SafeArea(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             const Spacer(flex: 2),
//             _buildAvatar(controller),
//             const SizedBox(height: 24),
//             Padding(
//               padding: const EdgeInsets.only(left: 14, right: 14),
//               child: AppText(
//                 text: controller.otherUserName??"",
//                 textSize: 26.0,
//                 style: AppTextStyle.medium,
//                 lineHeight: 1.5,
//                 maxlines: 2,
//               ),
//             ),
//             const SizedBox(height: 8),
//             AppText(
//               text:
//                   controller.audioOnly??false
//                       ? "Incoming voice call..."
//                       : "Incoming video call...",
//               textSize: 16.0,
//               style: AppTextStyle.regular,
//               lineHeight: 1.5,
//             ),
//             const Spacer(flex: 3),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 60),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _buildCircleButton(
//                     icon: Icons.call_end,
//                     color: Colors.red,
//                     label: "Decline",
//                     onTap: () {
//                       controller.declineCall();
//                     },
//                   ),
//                   _buildCircleButton(
//                     icon: Icons.call,
//                     color: Colors.green,
//                     label: "Accept",
//                     onTap: () => controller.acceptCall(),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 60),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// Outgoing call — ringing, waiting for remote to accept
//   Widget _buildRinging(BuildContext context, VideoCallController controller) {
//     // Start countdown timer when ringing starts.
//     // Schedule outside build to avoid side effects during layout.
//     if (_ringTimer == null || !_ringTimer!.isActive) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (!mounted) return;
//         // Re-check status — it may have changed by the time this fires
//         if (_controller?.status == CallStatus.ringing) {
//           _startRingTimer();
//         }
//       });
//     }
//
//     return SafeArea(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             const Spacer(flex: 2),
//             _buildAvatar(controller),
//             const SizedBox(height: 24),
//             Padding(
//               padding: const EdgeInsets.only(left: 14, right: 14),
//               child: AppText(
//                 text: controller.otherUserName??"",
//                 textSize: 26.0,
//                 style: AppTextStyle.medium,
//                 lineHeight: 1.5,
//                 maxlines: 2,
//               ),
//             ),
//             const SizedBox(height: 12),
//             // Ringing bell icon + text
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.notifications_active,
//                   color: Colors.green[400],
//                   size: 22,
//                 ),
//                 const SizedBox(width: 8),
//                 AppText(
//                   text: "Ringing...",
//                   textSize: 16.0,
//                   style: AppTextStyle.medium,
//                   lineHeight: 1.5,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             // Countdown timer
//             AppText(
//               text: "0:${_remainingSeconds.toString().padLeft(2, '0')}",
//               textSize: 32.0,
//               style: AppTextStyle.regular,
//               lineHeight: 1.5,
//             ),
//             const Spacer(flex: 3),
//             _buildCircleButton(
//               icon: Icons.call_end,
//               color: Colors.red,
//               label: "Cancel",
//               onTap: () {
//                 _stopRingTimer();
//                 controller.cancelCall(context);
//               },
//             ),
//             const SizedBox(height: 60),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// Connecting to Jitsi room
//   Widget _buildConnecting(
//     BuildContext context,
//     VideoCallController controller,
//   ) {
//     return SafeArea(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             const Spacer(flex: 2),
//             _buildAvatar(controller),
//             const SizedBox(height: 24),
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: AppText(
//                 text: controller.otherUserName??"",
//                 textSize: 26.0,
//                 style: AppTextStyle.title,
//                 lineHeight: 1.5,
//                 maxlines: 2,
//               ),
//             ),
//
//             const SizedBox(height: 8),
//             AppText(
//               text: "Connecting...",
//               textSize: 16.0,
//               style: AppTextStyle.regular,
//               lineHeight: 1.5,
//             ),
//             const SizedBox(height: 40),
//             const CircularProgressIndicator(color: Colors.white),
//             const Spacer(flex: 3),
//             _buildCircleButton(
//               icon: Icons.call_end,
//               color: Colors.red,
//               label: "Cancel",
//               onTap: () {
//                 controller.leaveCall();
//                 popOrGoHome(context);
//               },
//             ),
//             const SizedBox(height: 60),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInCall(BuildContext context) {
//     final controller = context.read<VideoCallController>();
//     return SafeArea(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           const Spacer(flex: 2),
//           _buildAvatar(controller),
//           const SizedBox(height: 24),
//           Padding(
//             padding: const EdgeInsets.only(left: 14, right: 14),
//             child: AppText(
//               text: controller.otherUserName??"",
//               textSize: 26.0,
//               style: AppTextStyle.medium,
//               lineHeight: 1.5,
//               maxlines: 2,
//             ),
//           ),
//           const SizedBox(height: 12),
//           AppText(
//             text: "Call in progress...",
//             textSize: 16.0,
//             style: AppTextStyle.regular,
//             lineHeight: 1.5,
//           ),
//           const Spacer(flex: 3),
//           _buildCircleButton(
//             icon: Icons.call_end,
//             color: Colors.red,
//             label: "End Call",
//             onTap: () {
//               controller.leaveCall();
//               popOrGoHome(context);
//             },
//           ),
//           const SizedBox(height: 60),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildError(BuildContext context, VideoCallController controller) {
//     final rawMessage = controller.errorMessage ?? "Call failed";
//     final isNoAnswer = rawMessage == "No answer";
//     final isDeclined = rawMessage == "Call declined";
//     final message = isNoAnswer ? "No answering phone" : rawMessage;
//
//     return SafeArea(
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Avatar
//             _buildAvatar(controller),
//             const SizedBox(height: 24),
//             Padding(
//               padding: const EdgeInsets.only(left: 14, right: 14),
//               child: AppText(
//                 text: controller.otherUserName??"",
//                 textSize: 26.0,
//                 style: AppTextStyle.medium,
//                 lineHeight: 1.5,
//                 maxlines: 2,
//               ),
//             ),
//             const SizedBox(height: 16),
//             // Status icon + message
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   isNoAnswer
//                       ? Icons.call_missed
//                       : isDeclined
//                       ? Icons.call_end
//                       : Icons.error_outline,
//                   color: Colors.red,
//                   size: 24,
//                 ),
//                 const SizedBox(width: 8),
//                 AppText(
//                   text: message,
//                   style: AppTextStyle.medium,
//                   lineHeight: 1.5,
//                   color: Colors.red,
//                   textSize: 19.0,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 40),
//             // Close button (auto-closes after 2s from controller)
//             _buildCircleButton(
//               icon: Icons.close,
//               color: Colors.grey[700]!,
//               label: "Close",
//               onTap: () => Navigator.pop(context),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCircleButton({
//     required IconData icon,
//     required Color color,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return Column(
//       children: [
//         GestureDetector(
//           onTap: onTap,
//           child: CircleAvatar(
//             radius: 32,
//             backgroundColor: color,
//             child: Icon(icon, color: Colors.white, size: 30),
//           ),
//         ),
//         const SizedBox(height: 8),
//         AppText(text: label, textSize: 18.0),
//       ],
//     );
//   }
// }
