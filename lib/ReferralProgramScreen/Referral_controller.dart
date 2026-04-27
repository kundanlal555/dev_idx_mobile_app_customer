import 'package:idx_client_app/Model/referral_code_response.dart';

import '../AppUtils/app_export_file.dart';

class ReferralController extends ChangeNotifier {
  final _myRepo = AuthProviderAPI();
  final _myRepoAuth = AuthProviderAPI();
  String notificationEnable = "", encryptedUrl = "";

  ReferralController() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadReferralAndNotifications();
    });
  }

  Future<void> loadReferralAndNotifications() async {
    try {
      print('🔄 Loading referral...');
      await getReferralCode(); // 1️⃣ FIRST

      print('✅ Referral: $notificationEnable');
      print('🔄 Generating invite link...');
      await generateInviteLinks(); //

      notifyListeners(); // Single notify after both complete
    } catch (e) {
      // Handle errors
      debugPrint('Error loading data: $e');
    }
  }

  ///_____________________get notification Api____________________///
  Future<void> getReferralCode() async {
    ApiResponse<ReferralCodeResponseModel?> response =
        await _myRepo.getReferralCode();

    if (response.success == false) {
    } else {
      var userModel = response.data;

      notificationEnable = userModel?.data.referralCode ?? "";
    }
    // _loading = false;
    notifyListeners();
  }

  Future<void> generateInviteLinks() async {
    final response = await _myRepoAuth.generateInviteLink("", "");

    if (response.success == false) {
    } else {
      showLoadingClose();
      String referralPart = "&referralCode=$notificationEnable";
      encryptedUrl = "${response.data?.data.encryptedUrl}$referralPart";
      print("referralPart");
      print(referralPart);
    }

    notifyListeners();
  }
}
