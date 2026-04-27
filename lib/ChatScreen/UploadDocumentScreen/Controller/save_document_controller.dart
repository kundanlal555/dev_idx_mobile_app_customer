import 'dart:async';

import 'package:idx_client_app/AppUtils/app_export_file.dart';

import '../../../Model/ChatModel/message_response_model.dart';
import '../../../RepositoryApi/chat_api_provider.dart';

class SaveDocumentController extends ChangeNotifier {
  final _myRepo = ChatProviderAPI();

  bool _loading = false, _pagination = false;
  final TextEditingController searchControllerText = TextEditingController();

  bool get loading => _loading;

  List<UserRequestDocumentItem> userRequestDocument = [];
  int pageNo = 1;
  String chatId = "";
  int selectValue = -1;
  String label;

  Timer? _debounce;

  SaveDocumentController(this.chatId, this.label) {
    requestedDocumentAPI();
  }

  Future<void> requestedDocumentAPI({bool isSearch = false}) async {
    if (!_pagination) {
      _loading = true;

      if (isSearch || pageNo == 1) {
        userRequestDocument.clear();
        selectValue = -1;
      }

      notifyListeners();
    }

    ApiResponse<MessageResponseModel?> response = await _myRepo.messageList(
      chatId.toString(),
      pageNo,
      "request_document",
      searchControllerText.text.trim(),
      label,
    );

    if (response.success == false) {
      _loading = false;
      notifyListeners();

      showValidationDialog(
        response.message,
        onClick: () {
          requestedDocumentAPI(isSearch: isSearch);
        },
      );
      return;
    }

    userRequestDocument.clear();

    var messageChat = response.data?.data ?? [];

    for (var element in messageChat) {
      for (var message in element.messages) {
        userRequestDocument.addAll(
          message.userRequestDocument?.userRequestDocumentItems ?? [],
        );
      }
    }

    _loading = false;
    notifyListeners();
  }

  void onSearchChanged(String value) {
    requestedDocumentAPI(isSearch: true);
  }

  void clearSearch() {
    searchControllerText.clear();
    pageNo = 1;
    requestedDocumentAPI(isSearch: true);
  }

  void setSelectValue(int index) {
    if (selectValue != index) {
      selectValue = index;
    } else {
      selectValue = -1;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchControllerText.dispose();
    super.dispose();
  }
}