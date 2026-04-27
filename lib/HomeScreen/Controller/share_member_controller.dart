import 'dart:math';

import 'package:appcheck/appcheck.dart';
import 'package:appcheck/appcheck.dart';
import '../../AppUtils/app_export_file.dart';
import '../../Model/gernerate_link_model.dart';
import '../../Model/share_member_list.dart';

class ShareMemberController extends ChangeNotifier {
  final _myRepo = PropertyProviderAPI();
  final _myRepoAuth = AuthProviderAPI();
  bool _loading = false;
  final AppCheck _appCheck = AppCheck();

  bool get loading => _loading;
  bool loadingShare = false;
  List<ShareMemberModel> shareMemberList = [];
  List<ShareMemberModel> selectMemberList = [];
  TextEditingController searchControllerText = TextEditingController();
  String mlmNumber;
  int propertyId;
  String encryptedUrl = "";

  // ✅ Fixed: Make it nullable and initialize properly
  bool? _hasWhatsApp;
  bool? _hasFaceBookApp;

  // ✅ Getter with lazy initialization
  bool get hasWhatsApp => _hasWhatsApp ?? false;

  bool get hasFaceBookApp => _hasFaceBookApp ?? false;
  // ✅ Track selected IDs, not only list of models
  final Set<int> _selectedIds = {}; // assumes id is int; adjust if needed

  ShareMemberController(this.mlmNumber, this.propertyId) {
    initPropertySharing("");
    _initializeAppCheck();
  }

  // ✅ Async initialization for AppCheck
  Future<void> _initializeAppCheck() async {
    try {
      // ✅ Use class-level instance, not local
      _hasWhatsApp = await _appCheck.isAppInstalled('whatsapp://');
      _hasFaceBookApp = await _appCheck.isAppInstalled('fb://');
      notifyListeners();
    } catch (e) {
      _hasWhatsApp = false;
      _hasFaceBookApp = false;
      debugPrint('AppCheck error: $e');
    }
    print(_hasFaceBookApp);
  }

  void setSelectValue(ShareMemberModel member) {
    final id = member.userId;
    if (id == null) return;

    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
      member.isCheck = false;
      selectMemberList.remove(member);
    } else {
      _selectedIds.add(id);
      member.isCheck = true;
      selectMemberList.add(member);
    }

    notifyListeners();
  }

  void resetSearch() {
    searchControllerText.text = "";
    getPropertyAPI("");
    notifyListeners();
  }

  Future<void> sendLinkProperty() async {
    loadingShare = true;
    notifyListeners();
    List<String> chatId = [], userId = [];
    for (var element in selectMemberList) {
      if (element.id != null && element.type == "group") {
        chatId.add(element.id.toString());
      } else {
        userId.add(element.userId.toString());
      }
    }

    ApiResponse<Response?> response = await _myRepo.sendLinkProperty({
      "property_ids": [propertyId],
      "user_ids": userId,
      "chat_ids": chatId,
    });

    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () {
          sendLinkProperty();
        },
      );
    } else {
      Navigator.pop(navigatorGlobalKey.currentState!.context);
      selectMemberList.clear();
      for (var element in shareMemberList) {
        element.isCheck = false;
      }
    }
    loadingShare = false;

    notifyListeners();
  }

  Future<void> generateInviteLinks() async {
    final response = await _myRepoAuth.generateInviteLink(
      "property",
      mlmNumber,
    );

    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () {
          generateInviteLinks();
        },
      );
    } else {
      encryptedUrl = response.data?.data.encryptedUrl ?? "";
    }

    notifyListeners();
  }

  Future<void> getPropertyAPI(String search) async {
    ApiResponse<ShareMemberModelList?> response = await _myRepo
        .getShareMemberAPI(search);
    shareMemberList.clear();
    selectMemberList.clear();
    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () {
          getPropertyAPI(search);
        },
      );
    } else {
      shareMemberList.addAll(response.data!.data.take(13));
      // Assuming elements have an 'id' field (common in your projects); adjust if using direct equality
      final selectedIds = selectMemberList
          .map((e) => e.userId)
          .where((id) => id != null)
          .toSet();
     printLog("dlkladsklaksd", selectedIds.toString());
     printLog("dlkladsklaksd", shareMemberList.toString());
      shareMemberList.forEach((element) {
        if (_selectedIds.contains(element.userId)) {
          element.isCheck =
              true; // Use meaningful property name like your past code

          selectMemberList.add(element);
        }
      });
    }

    notifyListeners();
  }

  Future<void> initPropertySharing(String search) async {
    _loading = true;

    shareMemberList.clear();
    notifyListeners();

    final results = await Future.wait([
      _myRepoAuth.generateInviteLink("property", mlmNumber),
      _myRepo.getShareMemberAPI(search),
    ]);

    final inviteResponse = results[0] as ApiResponse<GenerateLinkResponseModel>;
    final memberResponse = results[1] as ApiResponse<ShareMemberModelList?>;

    if (!inviteResponse.success) {
      showValidationDialog(inviteResponse.message);
    } else {
      encryptedUrl = inviteResponse.data?.data.encryptedUrl ?? "";
    }

    shareMemberList.clear();
    if (memberResponse.success == false) {
      showValidationDialog(
        memberResponse.message,
        onClick: () {
          initPropertySharing(search);
        },
      );
    } else {
      shareMemberList.addAll(memberResponse.data?.data.take(13) ?? []);
    }

    _loading = false;
    notifyListeners();
  }
}
