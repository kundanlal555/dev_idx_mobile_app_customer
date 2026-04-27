import '../../AppUtils/app_export_file.dart';
import '../../helper/avatar_color_generator.dart';
import '../vcard_service.dart';

class ContactMessageComponent extends StatefulWidget {
  final String name, image, email, phone;
  final bool isSender,reaction;

  /// Optional full vCard string. When provided, the "save to contacts" tap
  /// action uses it directly (preserves all fields the sender included —
  /// multiple phones/emails, addresses, etc.). When null, a minimal vCard
  /// is synthesised from [name] / [phone] / [email] at tap time — so the
  /// save action works even if the server payload only has structured
  /// `{name, phone, email}` (no vCard round-trip yet).
  final String? vcard;

  const ContactMessageComponent({
    super.key,
    required this.name,
    required this.image,
    required this.email,
    required this.phone,
    required this.isSender,
    required this.reaction,
    this.vcard,
  });

  @override
  State<ContactMessageComponent> createState() =>
      _ContactMessageComponentState();
}

class _ContactMessageComponentState extends State<ContactMessageComponent> {
  /// null  = check pending / permission not granted (show save action
  ///         so the user can still tap it and grant permission inline)
  /// true  = phone already in Contacts → hide save action
  /// false = not in Contacts → show save action
  bool? _alreadySaved;

  @override
  void initState() {
    super.initState();
    _checkSavedStatus();
  }

  @override
  void didUpdateWidget(covariant ContactMessageComponent oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Re-check if the phone changed (e.g., component reused for a new
    // message in a ListView recycling scenario).
    if (widget.phone != oldWidget.phone) {
      _alreadySaved = null;
      _checkSavedStatus();
    }
  }

  /// Non-prompting check at render time — we do NOT want to pop a
  /// system "IDX Client wants to access your Contacts" dialog just to
  /// decide whether to show a trailing icon. If permission isn't
  /// granted, the check returns false → we default to showing the
  /// save icon so the user can still tap and grant permission then.
  Future<void> _checkSavedStatus() async {
    if (widget.phone.trim().isEmpty) return;
    final saved = await VCardService.isContactAlreadySaved(
      phone: widget.phone,
      promptIfNeeded: false,
    );
    if (mounted) setState(() => _alreadySaved = saved);
  }

  Future<void> _onTap(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);

    // Request contacts permission BEFORE attempting to save — this is
    // the user-initiated path, so prompting now is expected (and is
    // needed before we can run the duplicate check below). If the
    // user denies, `isContactAlreadySaved` returns false silently and
    // we still proceed to `saveVcardToPhone` which uses the OS
    // Add-Contact sheet (no permission required for that specific
    // call). If they grant, the duplicate check runs — if the phone
    // is already in Contacts we short-circuit instead of opening a
    // redundant sheet.
    if (widget.phone.trim().isNotEmpty) {
      final alreadySaved = await VCardService.isContactAlreadySaved(
        phone: widget.phone,
        promptIfNeeded: true,
      );
      if (alreadySaved) {
        if (mounted) setState(() => _alreadySaved = true);
        if (messenger != null) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Contact already saved in your Contacts.'),
            ),
          );
        }
        return;
      }
    }

    final toSave = widget.vcard ??
        VCardService.buildMinimalVcard(
          name: widget.name,
          phone: widget.phone,
          email: widget.email,
        );
    final ok = await VCardService.saveVcardToPhone(toSave);
    if (!ok && messenger != null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Unable to save contact.')),
      );
    }

    // Re-check after the user returns from the Add-Contact sheet —
    // if they committed the save, the icon should disappear next build.
    if (mounted) _checkSavedStatus();
  }

  @override
  Widget build(BuildContext context) {
    // Show the save action only when:
    //   * the message was RECEIVED (not own-side),
    //   * the phone isn't already in Contacts (_alreadySaved != true).
    // `_alreadySaved == null` (check pending / permission unknown)
    // still shows the action so the user can opt in.
    final showSave = !widget.isSender && _alreadySaved != true;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: ListTile(
        onTap: showSave ? () => _onTap(context) : null,
        leading: Container(
          width: 60,
          height: 60,
          clipBehavior: Clip.antiAliasWithSaveLayer,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AvatarColorGenerator.getColor(widget.name),
          ),
          child: NetworkImageWidget(
            imageUrl: "",
            lastName: "",
            firstName: widget.name,
            fit: BoxFit.cover,
            textSize: 35.0,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            commonVerticalSpace(0.01),
            AppText(
              text: widget.name,
              style: AppTextStyle.title,
              textSize: 15.0,
              lineHeight: 1.5,
              color: widget.isSender && widget.reaction==false ? AppColors.whiteColor : null,
            ),
            widget.email.isEmpty
                ? const SizedBox.shrink()
                : AppText(
                    text: widget.email,
                    style: AppTextStyle.regular,
                    textSize: 14.0,
                    lineHeight: 1.5,
                    color: widget.isSender && widget.reaction==false  ? AppColors.whiteColor : null,
                  ),
            AppText(
              text: widget.phone,
              style: AppTextStyle.medium,
              textSize: 14.0,
              lineHeight: 1.5,
              color:widget.isSender && widget.reaction==false ? AppColors.whiteColor : null,
            ),
          ],
        ),
        trailing: showSave
            ? Icon(
                Icons.person_add_alt_1_outlined,
                size: 22,
                color: Theme.of(context).iconTheme.color,
              )
            : null,
      ),
    );
  }
}




//class ContactMessageComponent extends StatelessWidget {
//   final String name, image, email, phone;
//   final bool isSender;
//
//   const ContactMessageComponent({
//     super.key,
//     required this.name,
//     required this.image,
//     required this.email,
//     required this.phone,
//     required this.isSender,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10.0),
//       child: ListTile(
//         leading: InkWell(
//           onTap: () {
//             // Navigator.pushNamed(
//             //   context,
//             //   chatProfileRoute,
//             //   arguments: {
//             //     "chatList":
//             //         controller.chatList[i],
//             //     "isGroup":
//             //         controller
//             //             .chatList[i]
//             //             .isGroup,
//             //   },
//             // );
//           },
//           child: Container(
//             width: 60,
//             height: 60,
//             clipBehavior: Clip.antiAliasWithSaveLayer,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: AvatarColorGenerator.getColor(name),
//             ),
//             child: NetworkImageWidget(
//               imageUrl: "",
//               lastName: "",
//               firstName: name,
//               fit: BoxFit.cover,
//               textSize: 35.0,
//             ),
//           ),
//         ),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             commonVerticalSpace(0.01),
//             AppText(
//               text: name,
//               style: AppTextStyle.title,
//               textSize: 15.0,
//               lineHeight: 1.5,
//               color: isSender ? AppColors.whiteColor : null,
//             ),
//
//             email.isEmpty
//                 ? SizedBox.shrink()
//                 : AppText(
//                   text: email,
//                   style: AppTextStyle.regular,
//                   textSize: 14.0,
//                   lineHeight: 1.5,
//                   color: isSender ? AppColors.whiteColor : null,
//                 ),
//
//             AppText(
//               text: phone,
//               style: AppTextStyle.medium,
//               textSize: 14.0,
//               lineHeight: 1.5,
//               color: isSender ? AppColors.whiteColor : null,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }