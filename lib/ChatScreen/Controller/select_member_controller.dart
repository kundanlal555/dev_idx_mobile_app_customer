import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/chat_member_list_model.dart';
import '../../Model/forword_member_response.dart';
import '../../RepositoryApi/chat_api_provider.dart';

class SelectMemberController extends ChangeNotifier {
  final _myRepo = ChatProviderAPI();
  bool _loading = false;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  bool get loading => _loading;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  final List<Datum> _chatList = [];
  int _page = 1;
  int _pageSize = 20;
  List<Datum> get chatList => _chatList;
  final List<String> selectMemberList = [];
  var scrollController = ScrollController();

  SelectMemberController() {
    WidgetsBinding.instance.addPostFrameCallback((_) {

      _setupScrollListener();
    });
  }

  Future<void> chat({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _chatList.clear();
      _hasMore = true;
    }

    if (!_hasMore && !refresh) return;

    if (refresh) {
      _loading = true;
    } else {
      _isLoadingMore = true;
    }
    notifyListeners();

    ApiResponse<ForwardMemberResponse?> response =
    await _myRepo.chatList(_page, false, "");  // Assume _pagination=false for load more

    if (response.success == false) {
      showValidationDialog(response.message, onClick: () => chat(refresh: refresh));
    } else {
      final newItems = response.data?.data ?? [];
      _chatList.addAll(newItems);

      // Update pageSize from meta if available; fallback to 20
      // _pageSize = response.data?.meta?.perPage ?? 20;  // Adjust based on your model

      _hasMore = newItems.isNotEmpty && newItems.length == _pageSize;
      if (_hasMore) _page++;
    }

    _loading = false;

    notifyListeners();
  }

  void setValueMember(int index) {
    if (index >= chatList.length) return;

    if (!chatList[index].isSelectMember) {
      chatList[index].isSelectMember = true;
      selectMemberList.add(chatList[index].id.toString());
    } else {
      chatList[index].isSelectMember = false;
      selectMemberList.remove(chatList[index].id.toString());
    }
    notifyListeners();
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent * 0.9) {
        if (!_isLoadingMore && _hasMore) {
          loadMore();
        }
      }
    });
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    await chat();
  }

  void refresh() => chat(refresh: true);
}
