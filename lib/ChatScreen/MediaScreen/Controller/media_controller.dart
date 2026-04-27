import 'package:flutter/material.dart';

import '../../../CommonWidget/common_loading.dart';
import '../../../Model/ChatModel/message_response_model.dart';
import '../../../NetworkingScreen/generic_response.dart';
import '../../../RepositoryApi/chat_api_provider.dart';
import '../Links_component_page.dart';
import '../document_component_page.dart';
import '../media_component_page.dart';
import '../requested_document_page.dart';

class MediaController extends ChangeNotifier {
  String taber = "Media";
  final _myRepo = ChatProviderAPI();
  final List<Datum> _messageChatList = [];
  List<UserRequestDocumentItem> userRequestDocument = [];


  List<Datum> get mediaChatList => _messageChatList;
  bool _loading = false;
  final bool _pagination = false;

  bool get loading => _loading;

  bool get pagination => _pagination;

  String? chatId;
  int pageNo = 1;

  MediaController(this.chatId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mediaTypeAPI();
    });
  }

  void setValueTab(String value) {
 if(!loading)
   {
     taber = value;

     if (taber.contains("Request")) {
       requestedDocumentAPI();
     } else {
       mediaTypeAPI();
     }
   }
    notifyListeners();
  }

  Widget openPage() {
    switch (taber) {
      case "Media":
        return MediaComponentPage(mediaChatList: _messageChatList, isLoading: _loading,);
      case "Link":
        return LinksComponentPage(linkChatList: _messageChatList,isLoading: _loading);
      case "Document":
        return DocumentComponentPage(documentChatList: _messageChatList,isLoading: _loading);
      case "Request Docs":
        return RequestedDocumentPage(documentChatList: userRequestDocument,isLoading: _loading);
    }
    return const SizedBox.shrink();
  }

  Future<void> mediaTypeAPI() async {
    if (!_pagination) {
      mediaChatList.clear();
      _loading=true;
      notifyListeners();
    }

    notifyListeners();
    ApiResponse<MessageResponseModel?> response = await _myRepo.messageList(
      chatId.toString(),
      pageNo,
      taber.contains("Request") ? "request_document" : taber.toLowerCase(),
      "",
      ""
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      userRequestDocument.clear();


      _messageChatList.addAll(response.data!.data);


    }

    _loading=false;
    notifyListeners();
  }

  Future<void> requestedDocumentAPI() async {
    if (!_pagination) {
      _loading=true;
      _messageChatList.clear();
      notifyListeners();

    }


    ApiResponse<MessageResponseModel?> response = await _myRepo.messageList(
      chatId.toString(),
      pageNo,
      "request_document",
      "",
        "",
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var messageChat = response.data!.data;

      for (var element in messageChat) {
        for (var elements in element.messages) {
          userRequestDocument.addAll(elements.userRequestDocument?.userRequestDocumentItems ?? []);
        }
      }
    }
    _loading=false;
    notifyListeners();
  }
}
