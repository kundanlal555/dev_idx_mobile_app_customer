import 'package:flutter/cupertino.dart';
import 'package:idx_client_app/AppUtils/app_export_file.dart';

import '../../CommonWidget/common_loading.dart';
import '../../Model/ChatModel/chat_member_list_model.dart';
import '../../Model/call_history_response.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/chat_api_provider.dart';
import 'chat_message_controller.dart';

class CallController extends ChangeNotifier {
  bool _loading = false, _pagination = false;

  bool get loading => _loading;

  bool get pagination => _pagination;
  int _page = 1;
  int count = 0;
  bool _hasMore = false;

  bool get hasMore => _hasMore;

  final _myRepo = ChatProviderAPI();
  final List<CallHistoryModel> _chatList = [];

  List<CallHistoryModel> get chatList => _chatList;
  ScrollController scrollController = ScrollController();

  CallController() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatMessageController = navigatorGlobalKey.currentContext!.read<ChatMessageController>();
      chatMessageController.searchControllerText.text="";
      callHistory(false);
      setScrollListener();
    });
  }

  ///_____________________Login Api____________________///
  Future<void> callHistory(bool pagination) async {
    if (!_pagination) {
      _loading = true;
      _hasMore = false;
      _page=1;
      _chatList.clear();
    } else {
      _pagination = true;
    }
    notifyListeners();
    ApiResponse<CallHistoryResponse?> response = await _myRepo.callHistoryAPI(
      _page,
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var chatUserModel = response.data!.data;
      _chatList.addAll(chatUserModel);
      count = response.data!.meta.total;

      if (_chatList.length < count) {
        _hasMore = true;
      } else {
        _hasMore = false;
      }
    }
    _loading = false;
    _pagination = false;
    notifyListeners();
  }

  void setScrollListener() {
    scrollController.addListener(() {
      if (!scrollController.hasClients || _loading || _pagination) return;

      final position = scrollController.position;
      final currentScroll = position.pixels;
      final maxScroll = position.maxScrollExtent;

      if (maxScroll <= 0) return;

      final triggerScroll = maxScroll * 0.8;

      if (currentScroll >= triggerScroll && _chatList.length < count) {
        _pagination=true;
        _page++;
        notifyListeners();
        callHistory(true);
      }
    });
  }
}
