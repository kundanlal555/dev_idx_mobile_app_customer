import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/chat_member_list_model.dart';
import '../../Model/ChatModel/start_model_response.dart';
import '../../RepositoryApi/chat_api_provider.dart';

import '../../Model/ChatModel/single_chat_profile_response_model.dart';
import '../../SocketService/socket_service.dart';

class ChatProfileController extends ChangeNotifier {
  SocketService? _socketService;
  final _myRepo = ChatProviderAPI();
  SingleChatProfileModel? singleChatProfileModel;
  SingleChatProfileResponse? singleChatProfileResponse;
  String chatId = "", otherUserId = "";
  bool isMessagePage = true;

  ChatProfileController(this.chatId, this.otherUserId, this.isMessagePage) {
    print("sdkljjsdjklsakjldjks${chatId.runtimeType}");
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (chatId == -1 || chatId == 0 ||chatId == "null"  ||chatId == null) {

        await  getChatId();
      } else {
        await  chatProfileResponse();
      }
    });
  }

  Future<void> getChatId() async {
    ApiResponse<StartChatModelResponse?> response = await _myRepo
        .getChatIdResponse(int.parse(otherUserId));

    if (response.success == false) {
      getFailedMessage(response.message);
    } else {
      print(response.data.toString());
      var messageChat = response.data!.data;
      chatId = messageChat.chatId.toString();
    }

    // Trigger profile fetch after chat ID is set
    await chatProfileResponse();
  }

  Future<void> chatProfileResponse() async {
    ApiResponse<SingleChatProfileResponse?> response = await _myRepo
        .singleChatProfileAPI(chatId, otherUserId);
    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      singleChatProfileModel = response.data!.data;
      singleChatProfileResponse = response.data;
    }

    _listenToIncomingMessages();
    notifyListeners();
  }

  void _listenToIncomingMessages() {
    _socketService =
        navigatorGlobalKey.currentState!.context.read<SocketService>();
  }

  void removeMember(
    String groupId,
    int index,
    String memberId,
    ChatMemberModel chatMemberModel,
  ) {
    _socketService!.removeMemberRoom(memberId: memberId, groupId: groupId);
    chatMemberModel.group!.members.removeAt(index);
    notifyListeners();
  }

  void leaveGroup(String groupId) {
    _socketService!.leaveGroupRoom(groupId: groupId);
    Navigator.pushNamedAndRemoveUntil(
      navigatorGlobalKey.currentState!.context,
      arguments: {"selectTable": "Chat"},
      HomeRoute,
      (Route<dynamic> route) => false,
    );
    //
    // Navigator.pop(navigatorGlo
  }

  void block(String groupId) {
    // _socketService!.( groupId: groupId);
    // Navigator.pop( navigatorGlobalKey.currentState!.context);
    notifyListeners();
  }

  bool _isLoading = false;

  Future<void> setTimeStampEvent() async {
    bool value = singleChatProfileResponse!.isTimestampAllowed;
    singleChatProfileResponse!.isTimestampAllowed =
        !singleChatProfileResponse!.isTimestampAllowed;
    _isLoading = true;
    notifyListeners();
    ApiResponse<Response?> response = await _myRepo.timeStampChatAPI(chatId);
    if (!response.success) {
      singleChatProfileResponse!.isTimestampAllowed = value;
      showValidationDialog(response.message);
    } else {}
    _isLoading = false;
    notifyListeners();
  }

  void setMuteChat(String chatId) {
    if (singleChatProfileResponse!.chatUserPreference.isMuted) {
      singleChatProfileResponse!.chatUserPreference.isMuted = false;
    } else {
      singleChatProfileResponse!.chatUserPreference.isMuted = true;
    }

    _socketService!.muteChat(chatId: chatId);
    notifyListeners();
  }

  void setFavouriteChat(String chatId) {
    if (singleChatProfileResponse!.chatUserPreference.starred) {
      singleChatProfileResponse!.chatUserPreference.starred = false;
    } else {
      singleChatProfileResponse!.chatUserPreference.starred = true;
    }
    _socketService!.starChat(chatId: chatId);
    notifyListeners();
  }

  void setFavouriteGroupChat(String chatId, String groupId) {
    if (singleChatProfileResponse!.chatUserPreference.starred) {
      singleChatProfileResponse!.chatUserPreference.starred = false;
    } else {
      singleChatProfileResponse!.chatUserPreference.starred = true;
    }

    _socketService!.starGroupChat(chatId: chatId, groupId: groupId);
    notifyListeners();
  }

  void setBlockChat(String chatId) {
    if (singleChatProfileResponse!.chatUserPreference.is_blocked) {
      singleChatProfileResponse!.chatUserPreference.is_blocked = false;
    } else {
      singleChatProfileResponse!.chatUserPreference.is_blocked = true;
    }

    _socketService!.blockChat(chatId: chatId);
    Navigator.pop(navigatorGlobalKey.currentState!.context, chatId);
    notifyListeners();
  }
}
