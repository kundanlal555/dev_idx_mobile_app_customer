import 'package:flutter/cupertino.dart';

import '../../AppUtils/app_constant.dart';
import '../../AppUtils/shared_preferences.dart';
import '../../CommonWidget/common_loading.dart';
import '../../Model/ChatModel/chat_list_response.dart';
import '../../Model/ChatModel/chat_model.dart';
import '../../Model/ChatModel/single_chat_profile_response_model.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/chat_api_provider.dart';

class ParticipateMemberController extends ChangeNotifier {
  bool _loading = false, _pagination = false;

  bool get loading => _loading;

  bool get pagination => _pagination;
  final _myRepo = ChatProviderAPI();
  List<int> selectId = [];

  int _pageNo = 1;
  TextEditingController searchController = TextEditingController();

  var scrollController = ScrollController();

  List<GroupMember> _allMembers = [];
  List<GroupMember> _filteredMembers = [];

  List<GroupMember> get filteredMembers => _filteredMembers;

  int get pageNo => _pageNo;
  int itemCount = 0;
  String searchType = "";
  int chatId;

  ParticipateMemberController(this.chatId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      chat();
    });
  }

  ///_____________________Login Api____________________///
  Future<void> chat() async {
    if (!_pagination || searchType != "") {
      _loading = true;

      _pageNo = 1;
      notifyListeners();
    }
    ApiResponse<SingleChatProfileResponse?> response = await _myRepo
        .singleChatProfileAPI(chatId.toString(), "");

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var chatUserModel = response.data!.data;
      final singleChatProfileResponse = response.data;
      _allMembers = List<GroupMember>.from(
        singleChatProfileResponse?.groupMembers ?? [],
      );
      _filteredMembers = List<GroupMember>.from(_allMembers);
    }
    selectAll();
    _pagination = false;
    _loading = false;

    notifyListeners();
  }

  void setScrollListener() {}

  void setValueContactList(int i) {
    if (filteredMembers[i].isSelect == false) {
      filteredMembers[i].isSelect = true;
      selectId.add(filteredMembers[i].id);
    } else {
      filteredMembers[i].isSelect = false;
      selectId.remove(filteredMembers[i].id);
    }
    printLog(
      "singleChatProfileResponse?.groupMembers![i]",
      filteredMembers[i].isSelect.toString(),
    );
    notifyListeners();
  }

  void setSearch(String value) {
    searchType = value.trim().toLowerCase();

    if (searchType.isEmpty) {
      _filteredMembers = List<GroupMember>.from(_allMembers);
    } else {
      _filteredMembers.clear();
      _filteredMembers =
          _allMembers.where((member) {
            final firstName = (member.firstName ?? "").toLowerCase();
            final lastName = (member.lastName ?? "").toLowerCase();
            final fullName = "$firstName $lastName".trim();
            return firstName.contains(searchType) ||
                fullName.contains(searchType);
          }).toList();
    }
    printLog("_filteredMembers", _filteredMembers.length.toString());
    notifyListeners();
  }

  void resetSearch() {
    searchType = "";
    searchController.clear();
    _filteredMembers = List<GroupMember>.from(_allMembers);
    notifyListeners();
  }

  bool get isAllSelected {
    final selectable = _filteredMembers.where(
      (m) => m.id != PrefUtils().getUserModel()?.profile?.id,
    );
    if (selectable.isEmpty) return false;
    return selectable.every((m) => m.isSelect == true);
  }

  void selectAll() {
    final currentUserId = PrefUtils().getUserModel()?.profile?.id;
    for (final member in _filteredMembers) {
      if (member.id == currentUserId) continue;
      if (member.isSelect != true) {
        member.isSelect = true;
        if (!selectId.contains(member.id)) selectId.add(member.id);
      }
    }
    notifyListeners();
  }

  void clearSelection() {
    for (final member in _allMembers) {
      member.isSelect = false;
    }
    selectId.clear();
    notifyListeners();
  }
}
