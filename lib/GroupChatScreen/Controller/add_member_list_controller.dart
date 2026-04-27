import '../../AppUtils/app_export_file.dart';

import '../../RepositoryApi/chat_api_provider.dart';

class AddMemberListController extends ChangeNotifier {
  bool _loading = false, _pagination = false;

  bool get loading => _loading;

  bool get pagination => _pagination;
  final _myRepo = ChatProviderAPI();

  final List<ChatModel> _chatList = [];

  int _pageNo = 1;

  List<ChatModel> get chatList => _chatList;

  final List<ChatModel> _selectMember = [];

  List<ChatModel> get selectMember => _selectMember;

  var scrollController = ScrollController();

  int get pageNo => _pageNo;
  int itemCount = 0;

  AddMemberListController(List<ChatModel> selectMember) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Display dialog after UI has rerendered

      saveLocal(selectMember);
      setScrollListener();
    });
  }

  Future<void> saveLocal(List<ChatModel> selectMember) async {
    ChatResponseModel? savedData = await PrefUtils().getMemberList();
    if (savedData != null && savedData.data.isNotEmpty) {
      print("User list count: ${savedData.data.length}");
      itemCount = savedData.totalRecords;
      chatList.addAll(savedData.data);
    } else {
      chat();
      print("No saved data found.");
    }
    _selectMember.addAll(selectMember);
    final selectedIds = _selectMember.map((e) => e.id).toSet();

    for (var element in chatList) {
      if (selectedIds.contains(element.id)) {
        element.isSelect = true;
      }
    }
  }

  ///_____________________Login Api____________________///
  Future<void> chat() async {
    if (!_pagination) {
      _loading = true;
      _chatList.clear();
      _pageNo = 1;
    }
    ApiResponse<ChatResponseModel?> response = await _myRepo.chatUserList(
      _pageNo,
      "",
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var chatUserModel = response.data!.data;
      _chatList.addAll(chatUserModel);
      printLog("_chatList", _chatList.length.toString());
      itemCount = response.data!.totalRecords;
    }
    _pagination = false;
    _loading = false;

    notifyListeners();
  }

  void setScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
          scrollController.position.pixels) {
        _pagination = true;
        notifyListeners();
        if (_pagination) {
          _pageNo += 1;
        }

        if (_chatList.length < itemCount) {
          chat();
        } else {
          _pagination = false;
          notifyListeners();
        }

        // Perform event when user reach at the end of list (e.g. do Api call)
      }
    });
    notifyListeners();
  }

  void setValueMember(int i) {
    if (chatList[i].isSelect == false) {
      chatList[i].isSelect = true;
      selectMember.add(chatList[i]);
    } else {
      chatList[i].isSelect = false;
      selectMember.remove(chatList[i]);
    }

    notifyListeners();
  }

  void deleteMember(int index) {
    selectMember[index].isSelect = false;

    selectMember.removeAt(index);
    notifyListeners();
  }
}
