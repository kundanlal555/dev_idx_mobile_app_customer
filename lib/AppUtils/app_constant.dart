import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:geocoding/geocoding.dart';
import 'package:bottom_sheet/bottom_sheet.dart';
import 'package:device_info_plus/device_info_plus.dart' show DeviceInfoPlugin;
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../AppUtils/app_export_file.dart';
import 'dart:developer';

import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../payload_notification_model.dart';

const String fontfamily = "Poppins";
GlobalKey<NavigatorState> navigatorGlobalKey = GlobalKey<NavigatorState>();
bool isInitialized = false;
var deviceToken = "";
int notificationCount = 0;

/// print log
void printLog(String key, String message) {
  log("$key 👉 $message");
}
bool isImageFile(String ext) {
  return [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
    'bmp',
    'wbmp',
    'svg',
    'avif',
    'heic',
    'heif',
    'tif',
    'tiff',
  ].contains(ext);
}
// int calculateDaysBetween(DateTime startDate) {
//   return DateTime.now().difference(startDate).inDays;
// }
String calculateDaysBetween(DateTime uploadDate) {
  DateTime now = DateTime.now().toUtc();
  DateTime today = DateTime(now.year, now.month, now.day);
  DateTime uploadDay = DateTime(
    uploadDate.year,
    uploadDate.month,
    uploadDate.day,
  );

  if (uploadDay == today) {
    // Same day: show hours and minutes if hours > 0
    Duration diff = now.difference(uploadDate);
    int hours = diff.inHours;
    int minutes = diff.inMinutes % 60;

    if (hours > 0) {
      return '$hours Hours ago';
    } else if (hours == 0) {
      return '$hours Hour ago';
    } else if (minutes > 0) {
      return '$minutes Minutes ago';
    } else {
      return 'Just now';
    }
  } else {
    // Different day: show days difference
    int days = today.difference(uploadDay).inDays;
    return '$days Day ago';
  }
}

Column displayShowText(String heading, String value) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppText(
              text: heading,
              textSize: 14.0,
              fontWeight: FontWeight.w500,
              // color: Color(0xFF6B6B6B),
              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).textTheme.headlineMedium!.color,
              lineHeight: 1.2,
            ),
          ),

          Expanded(
            child: AppText(
              text: value,
              textSize: 14.0,
              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).textTheme.headlineMedium!.color,
              fontWeight: FontWeight.w500,
              lineHeight: 1.4,
            ),
          ),
        ],
      ),
    ],
  );
}

Column displayHeading(String heading) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        text: heading,
        textSize: 16.0,
        fontWeight: FontWeight.w500,
        lineHeight: 1.2,
      ),
      Divider(
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).dividerTheme.color,
        //AppColors.charcoalGrayColor.withAlpha(30)
        thickness: 2.0,
      ),
    ],
  );
}

Map<String, dynamic> cleanPropertyData(Map<String, dynamic> input) {
  final Map<String, dynamic> propertyBuildingElement = {};

  input.forEach((key, value) {
    if (value is List) {
      List cleanedList = [];

      for (var item in value) {
        if (item is Map) {
          Map<String, dynamic> cleanedMap = {};

          item.forEach((k, v) {
            if (v != null &&
                v.toString().trim().isNotEmpty &&
                v != "" &&
                v.toString() != "0") {
              cleanedMap[k] = v;
            }
          });

          if (cleanedMap.isNotEmpty) {
            cleanedList.add(cleanedMap);
          }
        }
      }

      if (cleanedList.isNotEmpty) {
        propertyBuildingElement[key] = cleanedList;
      }
    }
  });

  return propertyBuildingElement;
}

Widget checkIcon(String value) {
  if (value != "") {
    return Icon(Icons.check, color: AppColors.darkGreen);
  } else {
    return SizedBox();
  }
}

InputDecoration customInputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,

    suffixIconColor: AppColors.grayLightTextColor,
    hintStyle: TextStyle(color: AppColors.outLineGrayColor400),
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    fillColor: Color(0xffC3C3C3).withAlpha(50),
    filled: true,
  );
}

PreferredSizeWidget customAppBar({required String title}) {
  return PreferredSize(
    preferredSize: Size.fromHeight(kToolbarHeight),
    child: Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).appBarTheme.backgroundColor,
        // boxShadow: [
        //   BoxShadow(
        //     color: AppColors.charcoalGrayColor.withAlpha(35),
        //     offset: Offset(0, 4),
        //     blurRadius: 4.0,
        //   ),
        // ],
      ),

      child: Padding(
        padding: const EdgeInsets.only(left: 15),
        child: AppBar(
          backgroundColor:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).appBarTheme.backgroundColor,
          centerTitle: true,
          leadingWidth: 35,

          leading: GestureDetector(
            onTap: () {
              Navigator.pop(navigatorGlobalKey.currentState!.context, false);
            },
            child: CircleAvatar(
              minRadius: 35,

              backgroundColor:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).scaffoldBackgroundColor,
              child: Padding(
                padding: EdgeInsets.only(left: 5),
                child: Icon(
                  Icons.arrow_back_ios,
                  color:
                      Theme.of(
                        navigatorGlobalKey.currentState!.context,
                      ).iconTheme.color,
                  size: 15,
                ),
              ),
            ),
          ),

          // leading: GestureDetector(
          //   onTap: () {
          //
          //   },
          //   child: CircleAvatar(
          //     minRadius: 35,
          //
          //     backgroundColor:
          //         Theme.of(
          //           navigatorGlobalKey.currentState!.context,
          //         ).scaffoldBackgroundColor,
          //     child: Padding(
          //       padding: EdgeInsets.only(left: 5),
          //       child: Icon(
          //         Icons.arrow_back_ios,
          //         color:
          //             Theme.of(
          //               navigatorGlobalKey.currentState!.context,
          //             ).iconTheme.color,
          //         size: 15,
          //       ),
          //     ),
          //   ),
          // ),
          elevation: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: 15),
            child: AppText(
              text: title,
              style: AppTextStyle.medium,
              textSize: 18.0,
              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).appBarTheme.titleTextStyle!.color,
            ),
          ),
        ),
      ),
    ),
  );
}

PreferredSizeWidget customAppBarCallBack({
  required String title,
  required VoidCallback click,
  required String postTime,
}) {
  return PreferredSize(
    preferredSize: Size.fromHeight(kToolbarHeight),
    child: Container(
      decoration: BoxDecoration(
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).appBarTheme.backgroundColor,
        // boxShadow: [
        // BoxShadow(
        //   color: AppColors.charcoalGrayColor.withAlpha(35),
        //   offset: Offset(0, 4),
        //   blurRadius: 4.0,
        // ),
        // ],
      ),

      child: Padding(
        padding: const EdgeInsets.only(left: 15),
        child: AppBar(
          backgroundColor:
              Theme.of(
                navigatorGlobalKey.currentState!.context,
              ).appBarTheme.backgroundColor,
          leadingWidth: 35,
          leading: GestureDetector(
            onTap: click,
            child: CircleAvatar(
              minRadius: 35,

              backgroundColor:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).scaffoldBackgroundColor,
              child: Padding(
                padding: EdgeInsets.only(left: 5),
                child: Icon(
                  Icons.arrow_back_ios,
                  color:
                      Theme.of(
                        navigatorGlobalKey.currentState!.context,
                      ).iconTheme.color,
                  size: 15,
                ),
              ),
            ),
          ),
          centerTitle: true,
          elevation: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: AppText(
              text: title,
              style: AppTextStyle.medium,
              textSize: 18.0,
              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).appBarTheme.titleTextStyle!.color,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: AppText(
                text: postTime,
                style: AppTextStyle.medium,
                textSize: 13.0,
                lineHeight: 1.5,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

PreferredSizeWidget customAppBarBoxDecoration({
  required Widget appBarChild,
  double? height,
}) {
  return PreferredSize(
    preferredSize: Size.fromHeight(height ?? kToolbarHeight),
    child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color:
            Theme.of(
              navigatorGlobalKey.currentState!.context,
            ).appBarTheme.backgroundColor,
        // boxShadow: [
        // BoxShadow(
        //   color: AppColors.charcoalGrayColor.withAlpha(35),
        //   offset: Offset(0, 4),
        //   blurRadius: 4.0,
        // ),
        // ],
      ),

      child: appBarChild,
    ),
  );
}

Widget iconArrowButton(BuildContext context, VoidCallback onclick) {
  return IconButton(
    style: IconButton.styleFrom(
      shape: const CircleBorder(),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      // Allows smaller size
      padding: EdgeInsets.only(left: 5), // Remove conflicting padding
    ),

    constraints: const BoxConstraints(
      minWidth: 35,
      minHeight: 35,
      maxWidth: 35,
      maxHeight: 35,
    ),
    icon: Icon(
      Icons.arrow_back_ios,
      size: 18, // Smaller icon
      color: Theme.of(context).iconTheme.color,
    ),
    onPressed: () {
      onclick();
    },
  );
}

Container circleCheck(bool value) {
  return Container(
    width: 24,
    height: 24,
    padding: EdgeInsets.all(2),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: value ? Colors.black : null,
      border: Border.all(color: AppColors.gray20Color),
    ),
    child:
        value
            ? Icon(
              Icons.check,
              size: 16,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.bold,
            )
            : SizedBox.shrink(),
  );
}

void showDynamicBottomSheet(
  BuildContext context,
  Widget content,
  double minHeight,
) {
  showFlexibleBottomSheet(
    minHeight: minHeight,
    initHeight: minHeight + 0.1,
    maxHeight: 1,

    bottomSheetColor: AppColors.transparentColor,
    context: context,
    builder: (context, scrollController, offset) {
      return content;
    },
    anchors: [0, 0.5, 1],
  );
}

List<String> propertyTypeList = [
  "Any",
  "Residential",
  "Vacant Land",
  "Recreational",
  "Condo/Strara",
  "Multi-family",
  "Agriculture",
  "Parking",
];

List<String> buildingTypeList = [
  "Any",
  "House",
  "Row/Townhouse",
  "Apartment",
  "duplex",
  "Triplex",
  "Fourplex",
  "Garden home",
  "Mobile Home",
  "Manufactured Home/Mobile",
  "Special purpose",
  "residential commercial mix",
  "Manufactured Home",
  "commercial apartment",
  "Two apartment House",
  "Park model mobile home",
  "Floathome",
];

String formatPhoneNumberRemove(String phoneNumber) {
  // Remove all non-numeric characters
  String cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
  return cleanedNumber;
}

Future<String?> getDeviceId() async {
  final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.id; // This is a unique hardware ID
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    return iosInfo.identifierForVendor; // UUID that changes on reinstall
  }

  return null;
}

Future<String?> getAddressFromLatLng(double latitude, double longitude) async {
  try {
    List<Placemark> placemarks = await placemarkFromCoordinates(
      latitude,
      longitude,
    );

    if (placemarks.isNotEmpty) {
      Placemark place = placemarks[0];

      // ✅ FULL ADDRESS for better UX
      String address = [
        place.street,
        place.subLocality,
        place.locality,
        place.postalCode,
        place.country,
      ].where((part) => part != null && part.isNotEmpty).join(', ');

      printLog("location", "Full address: $address");

      // ✅ SAVE COMPLETE LOCATION DATA
      PrefUtils().saveSelectedPlace(
        SelectedPlace(
          description: address,
          placeId: "25",
          propertyType: PrefUtils().getLocationPerson()?.propertyType ?? "",
          lat: latitude,
          lng: longitude,
        ),
      );

      return address.isNotEmpty ? address : "Current location";
    }
  } catch (e) {
    printLog("location", "Address geocoding error: $e");
  }
  return null;
}

String formatDateSmart(DateTime inputDate) {
  printLog("lastActivity", inputDate.toString());
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final input = DateTime(inputDate.year, inputDate.month, inputDate.day);
  final difference = today.difference(input).inDays;
  printLog("difference", difference.toString());
  if (difference == 0) {
    return 'Today';
  } else if (difference == 1) {
    return 'Yesterday';
  } else if (difference < 7) {
    return DateFormat('EEE').format(input); // Mon, Tue
  } else {
    return DateFormat('d MMM').format(input);
  }
}

String formatProperty(String name) {
  return name.replaceAll(RegExp(r'[^\d]'), '');
}

String getMeetType(String name) {
  switch (name) {
    case "in_person":
      return "In Person";
    case "video":
      return "Video";
    case "voice":
      return "Voice";
    default:
      return "";
  }
}

String getTimeLeftDisplay(DateTime eventTime) {
  DateTime now = DateTime.now();
  Duration diff = eventTime.difference(now);

  if (diff.isNegative) {
    return "started";
  }

  int totalDays = diff.inDays;
  int totalHours = diff.inHours;
  int totalMinutes = diff.inMinutes;

  if (totalMinutes < 1) {
    return "start soon";
  } else if (totalHours < 1) {
    return "$totalMinutes minute left";
  } else if (totalDays < 1) {
    int hours = totalHours % 24;
    return "$hours hour left";
  } else if (totalDays < 7) {
    return "$totalDays days left";
  } else {
    int weeks = totalDays ~/ 7;
    return "$weeks week left";
  }
}

String formatPrice(int price) {
  if (price >= 1000000) {
    // One million or more: use 'M' (preferred) or 'MM' for accounting
    return '${(price / 1000000).toStringAsFixed(1)} M+';
    // For formal financial documents, you may use:
    // return '${(price / 1000000).toStringAsFixed(1)} MM';
  } else if (price >= 10000000) {
    // One million or more: use 'M' (preferred) or 'MM' for accounting
    return '${(price / 10000000).toStringAsFixed(1)} MM+';
    // For formal financial documents, you may use:
    // return '${(price / 1000000).toStringAsFixed(1)} MM';
  } else if (price >= 1000) {
    return '${(price / 1000).toStringAsFixed(1)} K';
  } else {
    return price.toString();
  }
}

double parsePriceString(String priceStr) {
  String clean = priceStr.replaceAll(',', '').trim();
  return double.tryParse(clean) ?? 0.0;
}

String formatPriceDouble(String prices) {
  double price = parsePriceString(prices).abs();

  if (price >= 1000000) {
    double millions = price / 1000000;
    int whole = millions.floor();
    int remainder =
        ((millions - whole) * 10).round(); // Keep .round() for remainder
    return '${whole}.${remainder}M';
  } else if (price >= 1000) {
    int thousands = (price / 1000).round();
    return '${thousands}K';
  } else {
    return price.round().toStringAsFixed(0);
  }
}

String buildRepeatedQuery(String key, List<String> values) {
  return values.map((value) => '$key=$value').join('&');
}

String getPropertyTypeIcon(String name) {
  switch (name.toString().toLowerCase()) {
    case "residential":
      return AssetsImage.apartmentIcons;
    case "singlefamily":
      return AssetsImage.singleFamilyIcons;
    case "office":
      return AssetsImage.officeIcons;
    case "vacantland":
      return AssetsImage.vacantLandIcons;
    case "business":
      return AssetsImage.businessIcons;
    case "retail":
      return AssetsImage.retailIcons;
    case "hospitality":
      return AssetsImage.hospitalityIcons;
    case "parking":
      return AssetsImage.parkingIcons;
    case "industrial":
      return AssetsImage.industrialIcons;
    case "institutional":
      return AssetsImage.institutionalIcons;
    case "agriculture":
      return AssetsImage.agricultureIcons;
    case "multifamily":
      return AssetsImage.multiFamily;
    case "apartment":
      return AssetsImage.apartmentIcons;
    default:
      return AssetsImage.apartmentIcons;
  }
}

Future<void> openLink(String urlString) async {
  final Uri url = Uri.parse(urlString);
  if (!await launchUrl(url)) {
    throw Exception('Could not launch $url');
  }
}

String generateCustomDeepLink(String productId) {
  // Web URL style deep link
  return '${ApiConstants.deepLinkUrl}type=share_property/propertyId=$productId';
}

MediaType? getContentTypeByExtension(String filePath) {
  final extension = filePath.split('.').last.toLowerCase();
  return switch (extension) {
    'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
    'png' => MediaType('image', 'png'),
    'pdf' => MediaType('application', 'pdf'),
    'doc' => MediaType('application', 'msword'),
    'docx' => MediaType(
      'application',
      'vnd.openxmlformats-officedocument.wordprocessingml.document',
    ),
    _ => null,
  };
}

/// Success Message
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> getSuccessMessage(
  String? message,
) {
  ScaffoldMessenger.of(
    navigatorGlobalKey.currentState!.context,
  ).clearSnackBars();
  return ScaffoldMessenger.of(
    navigatorGlobalKey.currentState!.context,
  ).showSnackBar(
    SnackBar(
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.lightGreen,
            child: Icon(Icons.check, color: AppColors.whiteColor, size: 14),
          ),
          commonHorizontalSpace(0.02),
          Expanded(
            child: AppText(
              text: message.toString(),
              textSize: 16.0,
              fontWeight: FontWeight.w600,
              color: AppColors.whiteColor,
              lineHeight: 1.5,
            ),
          ),
        ],
      ),
      duration: const Duration(seconds: 2),
      padding: const EdgeInsets.all(15),
      backgroundColor: AppColors.greenColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
    ),
  );
}

/// Failed Message
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> getFailedMessage(
  String? message,
) {
  ScaffoldMessenger.of(
    navigatorGlobalKey.currentState!.context,
  ).clearSnackBars();
  return ScaffoldMessenger.of(
    navigatorGlobalKey.currentState!.context,
  ).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(Icons.error, color: AppColors.whiteColor, size: 18),
          commonHorizontalSpace(0.02),
          Expanded(
            child: AppText(
              text: message.toString(),
              textSize: 16.0,
              fontWeight: FontWeight.w600,
              lineHeight: 1.5,
              color: AppColors.whiteColor,
            ),
          ),
        ],
      ),
      duration: const Duration(seconds: 2),
      padding: const EdgeInsets.all(15),
      backgroundColor: Colors.red,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
    ),
  );
}

bool isEditable(DateTime createdAt) {
  final now = DateTime.now().toUtc();
  final cutoff = now.subtract(const Duration(hours: 24));
  return createdAt.isAfter(cutoff);
}

Map<String, double> boundsFromCircle(
  double centerLat,
  double centerLng,
  double radiusKm,
) {
  const earthRadius = 6371.0;
  final radLat = deg2rad(centerLat);
  final radDist = radiusKm / earthRadius;

  var minLat = radLat - radDist;
  var maxLat = radLat + radDist;

  double minLng, maxLng;
  if (minLat > -math.pi / 2 && maxLat < math.pi / 2) {
    final deltaLng = math.asin(math.sin(radDist) / math.cos(radLat));
    minLng = deg2rad(centerLng) - deltaLng;
    maxLng = deg2rad(centerLng) + deltaLng;
  } else {
    minLat = math.max(minLat, -math.pi / 2);
    maxLat = math.min(maxLat, math.pi / 2);
    minLng = -math.pi;
    maxLng = math.pi;
  }

  return {
    'lat_min': rad2deg(minLat),
    'lat_max': rad2deg(maxLat),
    'lng_min': rad2deg(minLng),
    'lng_max': rad2deg(maxLng),
  };
}

Map<String, double> getBoundsFromCenter(
  double centerLat,
  double centerLng,
  double zoomLevel,
) {
  final latDelta = 360.0 / math.pow(2, 10 + 8);
  final lngDelta = latDelta / math.cos(centerLat * math.pi / 180);

  return {
    'lat_min': (centerLat - latDelta / 2).clamp(-90.0, 90.0), // double ✅
    'lat_max': (centerLat + latDelta / 2).clamp(-90.0, 90.0), // double ✅
    'lng_min': (centerLng - lngDelta / 2).clamp(-180.0, 180.0), // double ✅
    'lng_max': (centerLng + lngDelta / 2).clamp(-180.0, 180.0), // double ✅
  };
}

String generateIdxUrl(LatLng center, double zoom, {String type = 'sale'}) {
  final worldSize = 256.0 * math.pow(2, 10);
  final latSpan = 360.0 / worldSize;
  final lngSpan = latSpan / math.cos(center.latitude * math.pi / 180);

  final latDelta = latSpan / 2;
  final lngDelta = lngSpan / 2;

  return '?type=$type&zoom_level=${zoom.toInt()}'
      '&lat_min=${(center.latitude - latDelta).toStringAsFixed(2)}'
      '&lat_max=${(center.latitude + latDelta).toStringAsFixed(2)}'
      '&lng_min=${(center.longitude - lngDelta).toStringAsFixed(2)}'
      '&lng_max=${(center.longitude + lngDelta).toStringAsFixed(2)}'
      '&center_lat=${center.latitude.toStringAsFixed(2)}'
      '&center_lng=${center.longitude.toStringAsFixed(2)}';
}

double deg2rad(double deg) => deg * (math.pi / 180);

double rad2deg(double rad) => rad * (180 / math.pi);

// Method to copy text and show success message
Future<void> copyToClipboard({
  required BuildContext context,
  required String text,
  String? message,
}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    getSuccessMessage(message);
  }
}

const JsonDecoder _decoder = JsonDecoder();
const JsonEncoder _encoder = JsonEncoder.withIndent('  ');

String convertNotificationEntityToString(Map<String, dynamic> data) {
  String value = _encoder.convert(data);
  return value;
}

bool CHAT_PAGE_OPEN = false;

NotificationEntity? convertStringToNotificationEntity(String? value) {
  if (value == null) {
    return null;
  }
  Map<String, dynamic> map = _decoder.convert(value);
  return NotificationEntity.fromJson(map);
}

Future<void> shareMixedContent({
  String message = '',
  List<String> links = const [],
  List<String> imagePaths = const [],
  List<String> videoPaths = const [],
  List<String> audioPaths = const [],
  List<String> otherPaths = const [],
}) async {
  final allUrls = [
    ...imagePaths,
    ...videoPaths,
    ...audioPaths,
    ...otherPaths,
  ].where((e) => e.trim().isNotEmpty).toList();

  // Convert URLs/paths to local XFiles for sharing
  final allFiles = <XFile>[];
  if (allUrls.isNotEmpty) {
    final tempDir = await Directory.systemTemp.createTemp('share_');
    final client = HttpClient();
    for (final path in allUrls) {
      try {
        if (path.startsWith('http://') || path.startsWith('https://')) {
          // Remote URL → download to temp file
          final uri = Uri.parse(path);
          final fileName = uri.pathSegments.isNotEmpty
              ? uri.pathSegments.last
              : 'file_${allFiles.length}';
          final request = await client.getUrl(uri);
          final response = await request.close();
          final file = File('${tempDir.path}/$fileName');
          await response.pipe(file.openWrite());
          allFiles.add(XFile(file.path));
        } else if (File(path).existsSync()) {
          // Local file path → use directly
          allFiles.add(XFile(path));
        }
      } catch (e) {
        printLog('shareMixedContent', 'Failed to process $path: $e');
      }
    }
    client.close();
  }

  final fullTextParts = <String>[
    if (message.trim().isNotEmpty) message.trim(),
    ...links.where((e) => e.trim().isNotEmpty),
  ];

  final params = ShareParams(
    text: fullTextParts.isEmpty ? null : fullTextParts.join('\n'),
    files: allFiles.isEmpty ? null : allFiles,
  );

  final result = await SharePlus.instance.share(params);

  if (result.status == ShareResultStatus.dismissed) {
    printLog('', 'Share dismissed');
  }
}

// Future<bool> isSessionExpired() async {
//   final expiryDate = await PrefUtils().getSessionExpiry();
//   final userModel = PrefUtils().getUserModel();
//
//   // Session expired if EITHER is missing
//   if (expiryDate == null ) {
//
//     return
//
//    userModel == null?
//       false:true; // No session/user = expired
//   }
//
//
//   final expired = DateTime.now().isAfter(expiryDate);
//   final hoursLeft = expiryDate.difference(DateTime.now()).inHours;
//
//
//   return expired; // ✅ Returns true if time expired OR missing data
// }
