// import 'dart:convert';
//
// import '../AppUtils/app_export_file.dart';
// import '../helper/avatar_color_generator.dart';
//
// class GroupChatItem extends StatelessWidget {
//   final String name, message, image;
//   final bool isStarred, isPin, isMuted, isBlock, isNotification;
//   int count;
//   DateTime? lastActivity;
//   final VoidCallback? onCLick;
//   final VoidCallback? onProfileCLick;
//   final String messageType;
//
//   GroupChatItem({
//     super.key,
//     required this.name,
//     required this.message,
//     required this.image,
//     required this.isBlock,
//     required this.lastActivity,
//     required this.isMuted,
//     required this.isPin,
//     required this.isStarred,
//     required this.messageType,
//     this.onCLick,
//     this.onProfileCLick,
//     required this.isNotification,
//     required this.count,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return ListTile(
//       horizontalTitleGap: 0,
//       dense: true,
//       visualDensity: VisualDensity.adaptivePlatformDensity,
//       contentPadding: EdgeInsets.only(left: 15, right: 0),
//
//       onTap: onCLick,
//       leading: InkWell(
//         onTap: onProfileCLick,
//         child: Container(
//           width: 75,
//           height: 75,
//           alignment: Alignment.center,
//           clipBehavior: Clip.hardEdge,
//
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: AvatarColorGenerator.getColor(name),
//           ),
//           child: NetworkImageWidget(
//             imageUrl: image,
//             lastName: getChatShort(name),
//             firstName: name,
//             fit: BoxFit.cover,
//             alignment: Alignment.center,
//             textSize: 21.0,
//           ),
//         ),
//       ),
//
//       title: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.start,
//
//         children: [
//           AppText(
//             text: name,
//             textSize: 14.0,
//             lineHeight: 1.4,
//             maxlines: 1,
//             style: AppTextStyle.title,
//           ),
//
//           getMessage(messageType, context, message),
//         ],
//       ),
//
//       trailing: SizedBox(
//         width: 138,
//         child: Padding(
//           padding: const EdgeInsets.only(right: 15),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               lastActivity == null
//                   ? SizedBox()
//                   : AppText(
//                     text: formatDateSmart(lastActivity!),
//                     style: AppTextStyle.regular,
//                     color: Theme.of(context).textTheme.bodySmall!.color,
//                     textSize: 12.0,
//                   ),
//               commonVerticalSpace(0.01),
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   isNotification
//                       ? Padding(
//                         padding: const EdgeInsets.only(left: 2, right: 3),
//                         child: Transform.scale(
//                           scale: 1,
//                           child: SvgPicture.asset(
//                             AssetsImage.AddreminderSVG,
//                             color: Theme.of(context).textTheme.bodySmall!.color,
//                             width: 22,
//                             height: 22,
//                           ),
//                         ),
//                       )
//                       : SizedBox(),
//                   count != 0
//                       ? Padding(
//                         padding: const EdgeInsets.only(left: 2, right: 2),
//                         child: CircleAvatar(
//                           backgroundColor:
//                               Theme.of(context).textTheme.titleLarge!.color,
//
//                           radius: 9,
//                           child: AppText(
//                             text: count.toString(),
//                             textSize: 11.0,
//                             color:
//                                 Theme.of(context)
//                                     .elevatedButtonTheme
//                                     .style
//                                     ?.textStyle!
//                                     .resolve({})!
//                                     .color,
//                           ),
//                         ),
//                       )
//                       : SizedBox(),
//                   isStarred
//                       ? Padding(
//                         padding: const EdgeInsets.only(left: 2, right: 2),
//                         child: Transform.scale(
//                           scale: 0.9,
//                           child: SvgPicture.asset(
//                             AssetsImage.starSvg,
//                             width: 20,
//                             height: 20,
//                             color: Theme.of(context).textTheme.bodySmall!.color,
//                           ),
//                         ),
//                       )
//                       : SizedBox(),
//                   isMuted
//                       ? Padding(
//                         padding: const EdgeInsets.only(left: 2, right: 2),
//                         child: Transform.scale(
//                           scale: 0.9,
//                           child: SvgPicture.asset(
//                             AssetsImage.muteSvg,
//                             color: Theme.of(context).textTheme.bodySmall!.color,
//                             width: 20,
//                             height: 20,
//                           ),
//                         ),
//                       )
//                       : SizedBox(),
//
//                   isPin
//                       ? Transform.scale(
//                         scale: 1,
//                         child: SvgPicture.asset(
//                           AssetsImage.pinSvg,
//                           color: Theme.of(context).textTheme.bodySmall!.color,
//                           width: 20,
//                           height: 20,
//                         ),
//                       )
//                       : SizedBox(),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget getMessage(String messageModel, BuildContext context, String message) {
//     if (message.contains("event")) {
//       final data = jsonDecode(message);
//
//       return data['event'] == "member_removed"
//           ? AppText(
//             text:
//                 '${data["user_name"]} was removed from group by ${data["removed_by_user_name"]}',
//             style: AppTextStyle.regular,
//             textSize: 14.0,
//
//             lineHeight: 1.5,
//             maxlines: 1,
//             textAlign: TextAlign.left,
//           )
//           : AppText(
//             text: '${data['user_name']} left this group',
//             style: AppTextStyle.regular,
//             textSize: 14.0,
//         maxlines: 1,
//             lineHeight: 1.5,
//             textAlign: TextAlign.left,
//           );
//     } else {
//       switch (messageModel.toLowerCase()) {
//         case "image":
//           return Row(
//             children: [
//               Icon(
//                 Icons.photo,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               commonHorizontalSpace(0.01),
//               AppText(
//                 text: "Photo",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 2,
//               ),
//             ],
//           );
//         case "video":
//           return Row(
//             children: [
//               Icon(
//                 Icons.video_call,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               commonHorizontalSpace(0.01),
//               AppText(
//                 text: "Video",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 2,
//               ),
//             ],
//           );
//         case "call":
//           final Map<String, dynamic> callData =
//           jsonDecode(message) as Map<String, dynamic>;
//           return Row(
//             children: [
//               Icon(
//                 callData["call_type"] == "audio" ? Icons.phone : Icons.video_call,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               commonHorizontalSpace(0.01),
//               AppText(
//                 text: callData["call_type"] == "audio" ? "Call" : "Video",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 2,
//               ),
//             ],
//           );
//         case "audio":
//           return Row(
//             children: [
//               Icon(
//                 Icons.audiotrack,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               AppText(
//                 text: "Audio",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 2,
//               ),
//             ],
//           );
//
//         case "text":
//           return AppText(
//             text: message,
//             textSize: 14.0,
//             lineHeight: 1.4,
//             style: AppTextStyle.regular,
//             maxlines: 2,
//           );
//         case "contact":
//           return Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(
//                 Icons.people,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               commonHorizontalSpace(0.01),
//               AppText(
//                 text: "Share contact",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 1,
//               ),
//             ],
//           );
//         case "request_documents":
//           return Row(
//             children: [
//               Icon(
//                 Icons.upload_file_outlined,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               commonHorizontalSpace(0.01),
//               AppText(
//                 text: "Document",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 2,
//               ),
//             ],
//           );
//         case "document":
//           return Row(
//             children: [
//               Icon(
//                 Icons.upload_file_outlined,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               commonHorizontalSpace(0.01),
//               AppText(
//                 text: "Document",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 2,
//               ),
//             ],
//           );
//         case "link":
//           return Row(
//             children: [
//               Icon(
//                 Icons.link,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               commonHorizontalSpace(0.01),
//               AppText(
//                 text: "Link",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 2,
//               ),
//             ],
//           );
//         case "property_detail":
//           return Row(
//             children: [
//               Icon(
//                 Icons.home_filled,
//                 size: 18,
//                 color: Theme.of(context).iconTheme.color,
//               ),
//               commonHorizontalSpace(0.01),
//               AppText(
//                 text: "Share Property",
//                 textSize: 14.0,
//                 lineHeight: 1.4,
//                 style: AppTextStyle.regular,
//                 maxlines: 2,
//               ),
//             ],
//           );
//         case "":
//           return AppText(
//             text: "No Message Yet",
//             textSize: 14.0,
//             lineHeight: 1.4,
//             style: AppTextStyle.regular,
//             maxlines: 1,
//           );
//         default:
//           return AppText(
//             text: "",
//             textSize: 14.0,
//             lineHeight: 1.4,
//             style: AppTextStyle.regular,
//             maxlines: 1,
//
//           );
//       }
//     }
//   }
//
//   String getStatus(String status) {
//     switch (status) {
//       case "ended":
//         return "Ended";
//       case "missed":
//         return "Missed";
//       case "declined":
//         return "Declined";
//       case "no_answer":
//         return "No Answer";
//       case "ongoing":
//         return "Ongoing";
//       default:
//         return status;
//     }
//   }
//
//   String formatDuration(int seconds) {
//     if (seconds <= 0) return '';
//
//     final hours = seconds ~/ 3600;
//     final minutes = (seconds % 3600) ~/ 60;
//     final remainingSeconds = seconds % 60;
//
//     if (hours > 0) {
//       return '${hours}h ${minutes}m';
//     } else if (minutes > 0) {
//       return '${minutes}m ${remainingSeconds}s';
//     } else {
//       return '${remainingSeconds}s';
//     }
//   }
//
//   Color getColor(String status) {
//     switch (status) {
//       case "ended":
//         return AppColors.gray600Color;
//       case "missed":
//         return AppColors.redColor;
//       case "declined":
//         return AppColors.redColor;
//       case "no_answer":
//         return AppColors.redColor;
//       case "ongoing":
//         return AppColors.greenColor;
//       default:
//         return AppColors.transparentColor;
//     }
//   }
// }
//
// String getChatShort(String name) {
//   if (name.isEmpty) return '??';
//   // Get first number
//   String firstNumber =
//       name
//           .split('')
//           .firstWhere((c) => RegExp(r'\d').hasMatch(c), orElse: () => name[1])
//           .toUpperCase();
//
//   return firstNumber; // "Big Bird 2" → "B2", "Michael" → "M1"
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import '../AppUtils/app_export_file.dart';
import '../helper/avatar_color_generator.dart';

class GroupChatItem extends StatelessWidget {
  final String name, message, image;
  final bool isStarred, isPin, isMuted, isBlock, isNotification;
  final int count;
  final DateTime? lastActivity;
  final VoidCallback? onCLick;
  final VoidCallback? onProfileCLick;
  final String messageType;

  const GroupChatItem({
    super.key,
    required this.name,
    required this.message,
    required this.image,
    required this.isBlock,
    required this.lastActivity,
    required this.isMuted,
    required this.isPin,
    required this.isStarred,
    required this.messageType,
    this.onCLick,
    this.onProfileCLick,
    required this.isNotification,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onCLick,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 20,
          children: [
            InkWell(
              onTap: onProfileCLick,
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AvatarColorGenerator.getColor(name),
                ),
                child: NetworkImageWidget(
                  imageUrl: image,
                  lastName: getChatShort(name),
                  firstName: name,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  textSize: 20.0,
                ),
              ),
            ),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    text: name,
                    textSize: 16.0,
                    lineHeight: 1.3,
                    maxlines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.title,
                  ),
                  const SizedBox(height: 4),
                  getMessage(messageType, context, message),
                ],
              ),
            ),

            const SizedBox(width: 10),

            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 62, maxWidth: 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (lastActivity != null)
                    AppText(
                      text: formatDateSmart(lastActivity!),
                      style: AppTextStyle.regular,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      textSize: 12.0,
                      maxlines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                  const SizedBox(height: 6),

                  Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      if (isNotification)
                        SvgPicture.asset(
                          AssetsImage.AddreminderSVG,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          width: 18,
                          height: 18,
                        ),

                      if (count != 0)
                        CircleAvatar(
                          radius: 9,
                          backgroundColor:
                              Theme.of(context).textTheme.titleLarge?.color,
                          child: AppText(
                            text: count > 99 ? '99+' : count.toString(),
                            textSize: 10.0,
                            color:
                                Theme.of(context)
                                    .elevatedButtonTheme
                                    .style
                                    ?.textStyle
                                    ?.resolve({})
                                    ?.color,
                          ),
                        ),

                      if (isStarred)
                        SvgPicture.asset(
                          AssetsImage.starSvg,
                          width: 17,
                          height: 17,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),

                      if (isMuted)
                        SvgPicture.asset(
                          AssetsImage.muteSvg,
                          width: 17,
                          height: 17,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),

                      if (isPin)
                        SvgPicture.asset(
                          AssetsImage.pinSvg,
                          width: 17,
                          height: 17,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget getMessage(String messageModel, BuildContext context, String message) {
    Map<String, dynamic>? data;

    try {
      data = jsonDecode(message) as Map<String, dynamic>;
    } catch (_) {
      data = null;
    }

    if (data != null && data['event'] != null) {
      final event = data['event'];

      if (event == "member_removed") {
        return AppText(
          text:
              '${data["user_name"] ?? ""} was removed from group by ${data["removed_by_user_name"] ?? ""}',
          style: AppTextStyle.regular,
          textSize: 14.0,
          lineHeight: 1.4,
          maxlines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.left,
        );
      }

      return AppText(
        text: '${data['user_name'] ?? ""} left this group',
        style: AppTextStyle.regular,
        textSize: 14.0,
        maxlines: 1,
        overflow: TextOverflow.ellipsis,
        lineHeight: 1.4,
        textAlign: TextAlign.left,
      );
    }

    switch (messageModel.toLowerCase()) {
      case "image":
        return _buildPreviewRow(context, Icons.photo, "Photo");

      case "video":
        return _buildPreviewRow(context, Icons.videocam_outlined, "Video");

      case "call":
        try {
          final callData = jsonDecode(message) as Map<String, dynamic>;
          final isAudio = callData["call_type"] == "audio";
          return _buildPreviewRow(
            context,
            isAudio ? Icons.phone : Icons.videocam_outlined,
            isAudio ? "Audio" : "Video",
          );
        } catch (_) {
          return _buildPreviewRow(context, Icons.phone, "Call");
        }

      case "audio":
        return _buildPreviewRow(context, Icons.audiotrack, "Audio");

      case "text":
        return AppText(
          text: message,
          textSize: 14.0,
          lineHeight: 1.4,
          style: AppTextStyle.regular,
          maxlines: 1,
          overflow: TextOverflow.ellipsis,
        );

      case "contact":
        return _buildPreviewRow(context, Icons.people, "Share contact");

      case "request_documents":
      case "document":
        return _buildPreviewRow(
          context,
          Icons.upload_file_outlined,
          "Document",
        );

      case "link":
        return _buildPreviewRow(context, Icons.link, "Link");

      case "property_detail":
        return _buildPreviewRow(context, Icons.home_filled, "Share Property");

      case "":
        return AppText(
          text: "No Message Yet",
          textSize: 14.0,
          lineHeight: 1.4,
          style: AppTextStyle.regular,
          maxlines: 1,
          overflow: TextOverflow.ellipsis,
        );

      default:
        return AppText(
          text: message.isEmpty ? "" : message,
          textSize: 14.0,
          lineHeight: 1.4,
          style: AppTextStyle.regular,
          maxlines: 1,
          overflow: TextOverflow.ellipsis,
        );
    }
  }

  Widget _buildPreviewRow(BuildContext context, IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).iconTheme.color),
        const SizedBox(width: 4),
        Expanded(
          child: AppText(
            text: label,
            textSize: 14.0,
            lineHeight: 1.4,
            style: AppTextStyle.regular,
            maxlines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String formatDuration(int seconds) {
    if (seconds <= 0) return '';

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remainingSeconds = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${remainingSeconds}s';
    } else {
      return '${remainingSeconds}s';
    }
  }

  Color getColor(String status) {
    switch (status) {
      case "ended":
        return AppColors.gray600Color;
      case "missed":
      case "declined":
      case "no_answer":
        return AppColors.redColor;
      case "ongoing":
        return AppColors.greenColor;
      default:
        return AppColors.transparentColor;
    }
  }
}

String getChatShort(String name) {
  if (name.trim().isEmpty) return '??';

  final parts =
      name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();

  if (parts.length == 1) {
    return parts.first[0].toUpperCase();
  }

  return (parts.first[0] + parts.last[0]).toUpperCase();
}
