import '../../AppUtils/app_export_file.dart';
import '../../NotificationListScreen/Controller/notification_controller.dart';
import '../../NotificationListScreen/notification_list_page.dart';
import '../FavouriteListScreen/favourite_page.dart';
import 'call_controller.dart';

class ChatProvider extends ChangeNotifier {
  int selectIndex = 1;

  int count = 0;

  ChatProvider() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      selectIndex = 1;
      notifyListeners();
    });
  }

  void setSelectIndexPage(int page) {
    selectIndex = page;
    CHAT_PAGE_OPEN = false;
    notifyListeners();
  }

  Widget openPage(int index, BuildContext context) {

    switch (index) {
      case 0:
        return FavouritePage();

      case 1:
        return MessagePage();

      case 2:
        return ChangeNotifierProvider(
          create: (_) => CallController(),
          child: ChatCallPage(),
        );

      case 3:
        return ChangeNotifierProvider(
          create: (_) => NotificationListController(),
          child: NotificationListPage(),
        );
      case 4:
        return ChatNotificationPage();
      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> setNavigatorPage(String value) {
    var chatController =
        navigatorGlobalKey.currentState!.context.read<ChatMessageController>();
    String type = selectIndex == 1 ? "" : "starred";
    navigatorGlobalKey.currentState!.context
        .read<ChatMessageController>()
        .resetSearch();
    switch (value.toLowerCase()) {
      case "new chat":
        return Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          memberListRoute,
        ).then((Value) {
          chatController.reset();
          chatController.intCall(type);
          // chatMemberList();
        });
      case "invite user":
        return Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          inviteMemberRoute,
        ).then((Value) {
          chatController.reset();
          chatController.intCall(type);
        });
      case "archive":
        return Navigator.pushNamed(
          navigatorGlobalKey.currentState!.context,
          archivedRoute,
        ).then((Value) {
          chatController.reset();
          chatController.intCall(type);
        });
    }
    return Future.value();
  }
}
