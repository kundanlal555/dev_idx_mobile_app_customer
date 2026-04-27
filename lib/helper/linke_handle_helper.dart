import 'package:url_launcher/url_launcher.dart';

class LinkHandler {
  // Launch URL with WhatsApp-style behavior
  static Future<void> openLaunchUrl(String url) async {
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, // Opens in browser/app
      );
    } else {
      throw 'Could not launch $url';
    }
  }

  // Check if URL can be launched
  static Future<bool> canLaunch(String url) async {
    final uri = Uri.parse(url);
    return await canLaunchUrl(uri);
  }
}
