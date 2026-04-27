import '../../../AppUtils/app_export_file.dart';
import '../../../RepositoryApi/chat_api_provider.dart';

class MemberController extends ChangeNotifier {
  bool _loading = false, _pagination = false;

  bool get loading => _loading;

  bool get pagination => _pagination;
  final _myRepo = ChatProviderAPI();
  final List<ChatModel> _chatList = [];

  int _pageNo = 1;
  TextEditingController searchController = TextEditingController();
  List<ChatModel> get chatList => _chatList;
  var scrollController = ScrollController();

  int get pageNo => _pageNo;
  int itemCount = 0;
  String searchType = "";

  MemberController() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Display dialog after UI has rerendered
      chat();
      setScrollListener();
    });
  }

  ///_____________________Login Api____________________///
  Future<void> chat() async {
    if (!_pagination ||searchType!="") {
      _loading = true;
      _chatList.clear();
      _pageNo = 1;
      notifyListeners();
    }
    ApiResponse<ChatResponseModel?> response = await _myRepo.chatUserList(
      _pageNo,
      searchType,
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
      if (!scrollController.hasClients) return;

      final position = scrollController.position;
      final screenTrigger = position.viewportDimension * 0.2; // 20% of visible screen
      final remainingScroll = position.maxScrollExtent - position.pixels;

      if (remainingScroll <= screenTrigger) {
        if (chatList.length < itemCount && pagination == false) {
          _pageNo += 1;
          _pagination = true;
          notifyListeners();

          chat().then((_) {
            _pagination = false;
            notifyListeners();
          }).catchError((error) {
            _pageNo -= 1;
            _pagination = false;
            notifyListeners();
          });
        }
      }
    });
  }
  // void setScrollListener() {
  //   scrollController.addListener(() {
  //     // ✅ Check if at bottom (with threshold) + NOT already loading
  //     if (scrollController.position.pixels >=
  //         scrollController.position.maxScrollExtent * 0.9) {
  //
  //       if (chatList.length <itemCount && pagination==false) {
  //         _pageNo += 1;
  //         _pagination = true;
  //         notifyListeners();
  //         // Load next page
  //         chat().then((_) {
  //           _pagination = false;
  //           notifyListeners();
  //         }).catchError((error) {
  //           _pageNo -= 1; // Rollback on error
  //           _pagination = false;
  //           notifyListeners();
  //         });
  //       }
  //     }
  //   });
  // }


  void setSearch(String value) {
    searchType = value;
    chat();
    notifyListeners();
  }

  void resetSearch() {
    searchType="";
    searchController.text="";

    chat();
    notifyListeners();
  }
}
