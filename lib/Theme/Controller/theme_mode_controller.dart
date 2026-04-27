import '../../AppUtils/app_export_file.dart';

class ThemeModeController extends ChangeNotifier {
  int index = -1; // Default to light mode
  final List<String> themeTitles = ['Light Mode', 'Dark Mode', 'System Mode'];
  final List<IconData> themeIcons = [
    Icons.light_mode_outlined,
    Icons.nightlight_outlined,
    Icons.settings_outlined,
  ];

  ThemeModeController() {
    setIndexValue();
  }

  void setIndexValue() {
    int? themeMode = PrefUtils().getThemeSystemMode();

    index = themeMode ?? 2;
    notifyListeners();
  }

  void refresh() {
    notifyListeners();
  }

  void setTheme(int newIndex) {
    index = newIndex;
    PrefUtils().saveThemeSystemMode(index);

    notifyListeners();
  }

  void setIndex(int index) {
    this.index = index;
    PrefUtils().saveThemeSystemMode(index);
    notifyListeners();
  }
}
