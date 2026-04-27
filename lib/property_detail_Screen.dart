import 'AppUtils/app_export_file.dart';

class PropertyDetailScreen extends StatefulWidget {
  final String propertyId;
  final String inviteToken;

  const PropertyDetailScreen({
    required this.propertyId,
    required this.inviteToken,
    super.key,
  });

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProperty(); // ✅ Load AFTER screen renders
    });
  }

  Future<void> _loadProperty() async {
    try {
      final response = await PropertyProviderAPI().propertyDetailAPI(
        widget.propertyId,
      );
      if (response.success && response.data != null) {
        // ✅ Navigate to detail with data

        var propertyModel = response.data;
        PrefUtils().clearDeepLinkUrl();
        Navigator.pushReplacementNamed(
          context,
          dashboardItemDetailRoute,
          arguments: {
            "propertyType": propertyModel?.propertyType ?? "",
            "buildingPrice": propertyModel?.price ?? "",
            "numberOfBathRoom": propertyModel?.baths ?? "",
            "numberOfBedRoom": propertyModel?.beds ?? "",
            "numberOfArea":
                propertyModel?.squareFootageMin == null
                    ? "sqft"
                    : "${propertyModel?.squareFootageMin}"
                        " sqft",
            "index": 0,
            "address": propertyModel?.address,
            "postTime":
                calculateDaysBetween(
                  propertyModel?.listedDate ?? DateTime.now(),
                ).toString(),
            "isLike": propertyModel?.like,
            "propertyId": propertyModel?.id.toString(),
            "description": propertyModel?.description,
            "propertyList": propertyModel,
            "mls": propertyModel?.mlmNumber,

            "status": propertyModel?.standardStatus,
            "threeViewMedia": propertyModel?.threeViewMedia ?? [],
            "videoMedia": propertyModel?.videoMedia ?? [],
            "buildingMedia": propertyModel?.imageMedia,
          },
        );
      }
    } catch (e) {
      printLog("❌ Property load failed:", " $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator()), // ✅ Show loading
    );
  }
}
