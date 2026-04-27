import '../AppUtils/app_export_file.dart';
import '../Model/ChatModel/chat_member_list_model.dart';
import '../Model/more_option_model.dart';

class MoreOptionPage extends StatelessWidget {
  final String displayName;
  final Function(String) onclick;
  final List<MoreOptionModel> chatItemList;
  final UserPreferences userPreferences;
  final int isEditReminder;

  const MoreOptionPage({
    required this.displayName,
    required this.onclick,
    required this.userPreferences,
    required this.chatItemList,
    required this.isEditReminder,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 15),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(),

              SizedBox(
                width: MediaQuery.of(context).size.width / 1.5,
                child: Padding(
                  padding: EdgeInsets.only(left: 40),
                  child: Center(
                    child: AppText(
                      text: displayName,
                      style: AppTextStyle.title,
                      textSize: 18.0,
                      maxlines: 1,
                      lineHeight: 1.5,
                    ),
                  ),
                ),
              ),
              CircleAvatar(
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.close,
                    color: Theme.of(context).iconTheme.color,
                  ),
                ),
              ),
            ],
          ),

          CommonBoxShadowWidget(
            cPadding: EdgeInsets.only(left: 15, right: 15, bottom: 10, top: 10),
            cMargin: EdgeInsets.only(top: 5, bottom: 15),
            color: Theme.of(context).bottomSheetTheme.surfaceTintColor!,
            child: ListView.separated(
              itemCount: chatItemList.length,
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(left: 10, right: 10),
                  child: SizedBox(
                    height: 30,
                    child: InkWell(
                      onTap: () => onclick(chatItemList[index].type),
                      child: infoRow(
                        icon: _getDynamicIcon(chatItemList[index].type),
                        label: _getDynamicLabel(chatItemList[index].type),
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) {
                return Divider(indent: 50);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget infoRow({required String icon, required String label}) {
    return Row(
      children: [
        SvgPicture.asset(
          width: 24,
          height: 24,
          icon,
          color:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).textTheme.titleMedium!.color,
        ),
        commonHorizontalSpace(0.04),
        AppText(text: label, textSize: 16.0),
      ],
    );
  }

  String _getDynamicIcon(String type) {
    final prefs = userPreferences;

    switch (type) {
      case 'star':
        return (prefs.starred! ? AssetsImage.unStarSvg : AssetsImage.starSvg);
      case 'reminder':
        return AssetsImage.AddreminderSVG;
      case 'pin':
        return AssetsImage.pinSvg;
      case 'archive':
        return AssetsImage.archiveSvg;
      case 'block':
        return AssetsImage.blockSvg;
      default:
        return "Error"; // Fallback to model name
    }
  }

  String _getDynamicLabel(String type) {
    final prefs = userPreferences;

    switch (type) {
      case 'star':
        return (prefs.starred! ? "Remove from favorites" : "Add to favorites");
      case 'reminder':
        return isEditReminder == 1 ? "Edit Reminder" : "Add Reminder";
      case 'pin':
        return (prefs.pinned! ? "Unpin" : "Pin");
      case 'archive':
        return (prefs.isArchived! ? "Unarchive" : "Archive");
      case 'block':
        return prefs.isBlocked == true ? "Unblock" : "Block";
      default:
        return "Error"; // Fallback to model name
    }
  }
}
