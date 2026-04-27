import 'dart:convert';
import 'dart:ui';

class AvatarColorGenerator {
  static const List<Color> _colorPalette = [
    Color(0xFFE57373), Color(0xFF64B5F6), Color(0xFFFFB74D), Color(0xFF81C784),
    Color(0xFFBA68C8), Color(0xFFFF8A65), Color(0xFF4DD0E1), Color(0xFF9575CD),
    Color(0xFFFFD54F), Color(0xFF66BB6A), Color(0xFFEF5350), Color(0xFF42A5F5),
    Color(0xFFFFCA28), Color(0xFF26C6DA), Color(0xFFAB47BC), Color(0xFF5C6BC0),
    Color(0xFFFF7043), Color(0xFF26A69A), Color(0xFFEC407A), Color(0xFF78909C),
    Color(0xFF9CCC65), Color(0xFFFFEE58), Color(0xFF00BCD4), Color(0xFF7E57C2),
    Color(0xFF80DEEA), Color(0xFFFF8A80), Color(0xFFB39DDB), Color(0xFFFFD180),
    Color(0xFF4DB6AC), Color(0xFFFFCCBC),
  ];

  /// ✅ BY NAME ONLY: Always same color for same name
  static Color getColor(String name) {

    // ✅ PERFECT HASH: Name → Same color EVERYWHERE
    final bytes = utf8.encode(name.toLowerCase().trim());
    final hash = bytes.fold(5381, (p, c) => ((p << 5) + p + c) & 0xFFFFFFFF);
    final index = (hash % _colorPalette.length).abs();
    return _colorPalette[index];
  }
}
