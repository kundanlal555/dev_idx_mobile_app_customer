import 'dart:convert';

import '../AppUtils/app_export_file.dart';
import '../helper/avatar_color_generator.dart';

class ChatItemPage extends StatelessWidget {
  final String name, message, image;
  final String firstName, lastName;
  final bool isStarred, isPin, isMuted, isBlock, isReminder, isNotification;
  final bool isOnline;
  final DateTime? lastActivity;
  final VoidCallback? onCLick;
  final VoidCallback? onProfileCLick;
  final int count;
  final String messageType;

  const ChatItemPage({
    super.key,
    required this.name,
    required this.message,
    required this.image,
    required this.lastActivity,
    required this.isMuted,
    required this.isPin,
    required this.isStarred,
    required this.isBlock,
    required this.count,
    required this.isNotification,
    required this.isReminder,
    this.onCLick,
    this.onProfileCLick,
    required this.firstName,
    required this.lastName,
    required this.isOnline,
    required this.messageType,
  });

  @override
  Widget build(BuildContext context) {
    final secondaryColor = Theme.of(context).textTheme.bodySmall?.color;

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
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AvatarColorGenerator.getColor(firstName),
                    ),
                    child: NetworkImageWidget(
                      imageUrl: image,
                      firstName: firstName,
                      lastName: lastName,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      textSize: 22.0,
                    ),
                  ),
                  Positioned(
                    right: 1,
                    bottom: 1,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          width: 1.5,
                        ),
                        shape: BoxShape.circle,
                        color: isOnline
                            ? AppColors.greenColor
                            : AppColors.grayLightIconColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),



            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    text: name,
                    textSize: 15.0,
                    lineHeight: 1.3,
                    maxlines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.title,
                  ),
                  const SizedBox(height: 4),
                  getMessage(messageType, context),
                ],
              ),
            ),

            const SizedBox(width: 8),

           Column(
             crossAxisAlignment: CrossAxisAlignment.end,
             mainAxisAlignment: MainAxisAlignment.end,  // ✅ CHANGED: end instead of spaceEvenly
             mainAxisSize: MainAxisSize.min,
             children: [
               if (lastActivity != null)
                 AppText(
                   text: formatDateSmart(lastActivity!),
                   style: AppTextStyle.regular,
                   color: secondaryColor,
                   textSize: 12.0,
                   maxlines: 1,
                   overflow: TextOverflow.ellipsis,
                 ),

               const SizedBox(height: 6),

               Wrap(
                 alignment: WrapAlignment.end,
                 spacing: 2,
                 children: [
                   if (isNotification)
                     SvgPicture.asset(
                       AssetsImage.AddreminderSVG,
                       color: secondaryColor,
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
                         color: Theme.of(context)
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
                       color: secondaryColor,
                     ),

                   if (isMuted)
                     SvgPicture.asset(
                       AssetsImage.muteSvg,
                       color: secondaryColor,
                       width: 17,
                       height: 17,
                     ),

                   if (isPin)
                     SvgPicture.asset(
                       AssetsImage.pinSvg,
                       color: secondaryColor,
                       width: 17,
                       height: 17,
                     ),

                   if (isBlock)
                     SvgPicture.asset(
                       AssetsImage.blockSvg,
                       color: secondaryColor,
                       width: 17,
                       height: 17,
                     ),
                 ],
               ),
             ],
           ),
          ],
        ),
      ),
    );
  }

  Widget getMessage(String messageModel, BuildContext context) {
    switch (messageModel.toLowerCase()) {
      case "image":
        return _previewRow(context, Icons.photo, "Photo");

      case "video":
        return _previewRow(context, Icons.videocam_outlined, "Video");

      case "audio":
        return _previewRow(context, Icons.audiotrack, "Audio");

      case "call":
        try {
          final Map<String, dynamic> callData =
          jsonDecode(message) as Map<String, dynamic>;
          final isAudio = callData["call_type"] == "audio";
          return _previewRow(
            context,
            isAudio ? Icons.phone : Icons.videocam_outlined,
            isAudio ? "Call" : "Video",
          );
        } catch (_) {
          return _previewRow(context, Icons.phone, "Call");
        }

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
        return _previewRow(context, Icons.people, "Share contact");

      case "request_documents":
      case "document":
        return _previewRow(context, Icons.upload_file_outlined, "Document");

      case "link":
        return _previewRow(context, Icons.link, "Link");

      case "property_detail":
        return _previewRow(context, Icons.home_filled, "Share Property");

      default:
        return AppText(
          text: "No Message Yet",
          textSize: 14.0,
          lineHeight: 1.4,
          style: AppTextStyle.regular,
          maxlines: 1,
          overflow: TextOverflow.ellipsis,
        );
    }
  }

  Widget _previewRow(BuildContext context, IconData icon, String label) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).iconTheme.color,
        ),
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
}