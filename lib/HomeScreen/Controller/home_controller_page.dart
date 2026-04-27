import '../../Model/NotificationModel/notification_count_model.dart';

import '../../AppUtils/app_export_file.dart';
import '../../BuildingOnMapScreen/Controller/full_map_building_controller.dart';
import '../../BuildingOnMapScreen/full_map_building_page.dart';

class HomePageController extends ChangeNotifier {
  String bottomNavigation = "Home";
  final _myRepo = AuthProviderAPI();
  int count = 0;

  /// set Value Bottom Navigation
  void setValueBottomNavigation(String value) {
    print(bottomNavigation);

    bottomNavigation = value;
    CHAT_PAGE_OPEN = false;
    notifyListeners();
  }

  HomePageController(value) {
    if (value != null) {
      bottomNavigation = value;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notificationCount();
    });
  }

  Widget openPage(String selectValueNavigation) {
    switch (selectValueNavigation) {
      case "Home":
        return ChangeNotifierProvider(
          create: (_) => DashBoardController(),
          child: DashboardPage(),
        );
      case "Add":
        return RequestedCallPage();

      case "Chat":
        return ChangeNotifierProvider(
          create: (_) => ChatProvider(),
          child: ChatListPage(count: count),
        );
      case "Profile":
        return ChangeNotifierProvider(
          create: (_) => SettingController(),
          child: SettingPage(),
        );

      default:
        return ChangeNotifierProvider(
          create: (_) => FullMapBuildingController(),
          child: FullMapBuildingPage(),
        );
    }
  }

  ///_____________________Read Notification  Api____________________///
  Future<void> notificationCount() async {
    ApiResponse<NotificationCount?> response =
        await _myRepo.notificationCountAPI();

    if (response.success != false) {
      count = response.data?.unreadCount ?? 0;
    }

    notifyListeners();
  }
}
