

import '../../AppUtils/app_export_file.dart';
import '../../Model/reminder_response_model.dart';
import '../../RepositoryApi/chat_api_provider.dart';

import '../../AppUtils/shared_preferences.dart';
import '../../Listeners/chat_listeners.dart';
import '../../Model/ChatModel/chat_member_list_model.dart' ;
import '../../SocketService/socket_service.dart';
import '../../Model/ChatModel/chat_member_list_model.dart'as page ;
import '../../VideoCallScreen/call_helper.dart';

class ChatMessageController extends ChangeNotifier implements ChatListeners {
  bool _loading = false, _pagination = false;

  bool get loading => _loading;

  bool get pagination => _pagination;
  int _page = 1, isPined = 0;
  int count = 0;
  bool isArchivedChats = false;
  SocketService? _socketService;
  bool isValue = false;

  SocketService? get socketService => _socketService;
  final _myRepo = ChatProviderAPI();
  List<ChatMemberModel> _chatList = [];
  String type = "";
  TextEditingController searchControllerText = TextEditingController();

  List<ChatMemberModel> get chatList => _chatList;
  ScrollController scrollController = ScrollController();

  void reset() {
    searchControllerText.text="";
    _page = 1;
    _chatList = [];
    _pagination = false;
    count = 0;
    notifyListeners();
  }

  void intCall(String type) {
    reset();
    _pagination = false;
    chatList.clear();
    this.type = type;
    _page = 1;
    _socketService =
        navigatorGlobalKey.currentState!.context.read<SocketService>();

    if (!_socketService!.isConnected) {
      _socketService!.connect();
    }
    _socketService!.enableChatListener(this);

    // 1. Load local data
    // 2. If local data exists and is not empty → use it, skip API
    // 3. Else → call API, save response to local, update UI
    chat(false);
    setScrollListener();
  }




  ///_____________________Login Api____________________///
  Future<void> chat(bool pagination) async {
    if (!_pagination) {
      _loading = true;
      isPined = 0;
      searchControllerText.text="";
      isArchivedChats = false;
      _page = 1;
      _chatList.clear();

    }
    notifyListeners();

    ApiResponse<ChatMemberListModel?> response = await _myRepo.chatUser(
      _page,
      type,
      pagination,
      "",
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var chatUserModel = response.data!.data;
      _chatList.addAll(chatUserModel);
      count =
          chatUserModel.isEmpty ? _chatList.length : response.data!.page!.count;
      isPined = response.data!.pinnedCount;
      isArchivedChats = response.data!.hasArchivedChats == 0 ? false : true;
      List<String> chatIds =
          _chatList
              .map(
                (element) =>
                    element.senderId != null
                        ? element.sender!.id ==
                                PrefUtils().getUserModel()!.profile!.id
                            ? element.receiver!.id.toString()
                            : element.sender!.id.toString()
                        : "",
              )
              .toList();

      _chatList
          .expand((chat) => chat.messages ?? [])
          .forEach((message) => message.count = 0);

      notifyListeners();
      _listenToIncomingMessages(chatIds);

      // // Save API response to local
      // if (response.data != null) {
      //   final fullData = ChatMemberListModel(
      //     status: response.data!.status,
      //     statusCode: response.data!.statusCode,
      //     message: response.data!.message,
      //     data: List<ChatMemberModel>.from(_chatList),
      //     page: response.data!.page,
      //     hasArchivedChats: response.data!.hasArchivedChats,
      //     pinnedCount: response.data!.pinnedCount,
      //   );
      //   if (type == "starred") {
      //     PrefUtils().clearChat(0);
      //     PrefUtils().saveFavourite(ApiResponse(success: true, data: fullData, message: ''));
      //   } else {
      //     PrefUtils().clearChat(1);
      //     PrefUtils().saveChatListCache(ApiResponse(success: true, data: fullData, message: ''));
      //   }
      // }
    }
    _pagination = false;
    _loading = false;

    notifyListeners();
  }

  void setScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent * 0.9) {
        if (_pagination) return; // Block concurrent requests
        if (_chatList.length >= count) return; // No more data

        _pagination = true;
        _page++;
        chat(_pagination);
      }
    });
  }

  void _listenToIncomingMessages(List<String> chatIds) {
    _socketService!.offLineOnlineRoom(chatId: chatIds);
  }

  void removeChat(String chatId, int index) {
    _socketService!.chatDeleteRoom(chatId: chatId);
    _chatList.removeAt(index);
    notifyListeners();
  }

  void setMuteEvent(bool? isMute, String chatId, int index) {
    if (chatList[index].userPreferences!.isMuted!) {
      chatList[index].userPreferences!.isMuted = false;
    } else {
      chatList[index].userPreferences!.isMuted = true;
    }
    _socketService!.muteChat(chatId: chatId);

    notifyListeners();
  }

  void setArchiveEvent(bool isArchived, String chatId, int index) {
    if (chatList[index].userPreferences!.isArchived!) {
      chatList[index].userPreferences!.isArchived = false;
    } else {
      chatList[index].userPreferences!.isArchived = true;
      if (chatList[index].userPreferences!.pinned = true) {
        chatList[index].userPreferences!.pinned = false;
        isPined = isPined - 1;
        _socketService!.pinChat(chatId: chatId);
      }
    }
    _socketService!.archiveChat(chatId: chatId);
    chatList.removeAt(index);

    notifyListeners();
  }

  void setStarChatEvent(String chatId, int index, bool value) {
    if (chatList[index].userPreferences!.starred!) {
      chatList[index].userPreferences!.starred = false;
      value ? chatList.removeAt(index) : "";
    } else {
      chatList[index].userPreferences!.starred = true;
    }
    _socketService!.starChat(chatId: chatId);
    notifyListeners();
  }

  void setStarGroupChatEvent(String chatId, int index, bool value) {
    if (chatList[index].userPreferences!.starred!) {
      chatList[index].userPreferences!.starred = false;
      value ? chatList.removeAt(index) : "";
    } else {
      chatList[index].userPreferences!.starred = true;
    }
    _socketService!.starGroupChat(
      chatId: chatId,
      groupId: chatList[index].chatGroupId.toString(),
    );
    notifyListeners();
  }

  void setPinEvent(bool bool, String chatId, int i) {
    if (chatList[i].userPreferences!.pinned!) {
      chatList[i].userPreferences!.pinned = false;
      _socketService!.pinChat(chatId: chatId);
      isPined = isPined - 1;
    } else {
      if (isPined < 3) {
        chatList[i].userPreferences!.pinned = true;
        _socketService!.pinChat(chatId: chatId);
        isPined = isPined + 1;
      } else {
        getFailedMessage("You can pin at most 3 chats.");
      }
    }
    sortPinnedChatsFast();
  }

  void sortPinnedChatsFast() {
    chatList.sort((a, b) => _compareChats(a, b));
    _persistToLocal();
    notifyListeners();
  }

  // ✅ Named method for clarity
  int _compareChats(ChatMemberModel a, ChatMemberModel b) {
    // 1️⃣ Reminders first
    final aReminder = a.isReminder ?? 0;
    final bReminder = b.isReminder ?? 0;
    if (aReminder != bReminder) {
      return (bReminder == 1 ? 1 : 0) - (aReminder == 1 ? 1 : 0);
    }

    // 2️⃣ Reminder time
    final aTime = a.nextReminderAt;
    final bTime = b.nextReminderAt;
    if (aReminder == 1 && bReminder == 1) {
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return aTime.compareTo(bTime);
    }

    // 3️⃣ Pinned
    final aPinned = a.userPreferences?.pinned ?? false;
    final bPinned = b.userPreferences?.pinned ?? false;
    if (aPinned != bPinned) {
      return (bPinned ? 1 : 0) - (aPinned ? 1 : 0);
    }
    // 3️⃣ Unread messages first (higher count on top)
    final aUnread = a.unreadCount ?? 0;
    final bUnread = b.unreadCount ?? 0;
    if (aUnread != bUnread) {
      return bUnread.compareTo(aUnread); // Descending: higher unread first
    }
    // 4️⃣ Last activity
    final aActivity = a.lastActivity ?? DateTime(1970);
    final bActivity = b.lastActivity ?? DateTime(1970);
    return bActivity.compareTo(aActivity);
  }
  /// Persist current _chatList to local storage
  void _persistToLocal() {
    try {
      final fullData = ChatMemberListModel(
        status: 'success',
        statusCode: 200,
        message: '',
        data: List<ChatMemberModel>.from(_chatList),
        page:page.Page(limit: 20, offset: 0, count: count),
        hasArchivedChats: isArchivedChats ? 1 : 0,
        pinnedCount: isPined,
      );
      if (type == "starred") {
        PrefUtils().clearChat(0);
        PrefUtils().saveFavourite(ApiResponse(success: true, data: fullData, message: ''));
      } else {
        PrefUtils().clearChat(1);
        PrefUtils().saveFavourite(ApiResponse(success: true, data: fullData, message: ''));
      }
    } catch (e) {
      debugPrint('_persistToLocal error: $e');
    }
  }
  void setBlockChat(String chatId, int i) {
    if (chatList[i].userPreferences!.isBlocked == true) {
      chatList[i].userPreferences!.isBlocked = false;
    } else {
      chatList[i].userPreferences!.isBlocked = true;
    }
    _socketService!.blockChat(chatId: chatId);
    Navigator.pop(navigatorGlobalKey.currentState!.context);
    notifyListeners();
  }

  @override
  void errorMSG(data) {
    printLog("errorMSG", data.toString());
    // TODO: implement errorMSG
  }

  @override
  void receiveMSG(value) {
    // TODO: implement receiveMSG
  }

  @override
  void receivePinMSG(value) {
    // TODO: implement receivePinMSG
  }

  @override
  void forwardMSG(value) {
    // TODO: implement forwardMSG
  }

  @override
  void replyMSG(value) {
    // TODO: implement replyMSG
  }

  @override
  void connectedStatusChat(data) {
    final int userId =
        int.tryParse(data["user_id"].toString()) ?? 0; // Safely convert to int

    final int currentUserId =
        int.tryParse(PrefUtils().getUserModel()!.profile!.id.toString()) ?? 0;

    for (var element in chatList) {
      if (element.group == null) {
        final receiverId = element.receiver?.id;
        final senderId = element.sender?.id;

        if (receiverId != null && senderId != null) {
          if (receiverId != currentUserId && receiverId == userId) {
            element.receiver!.presenceStatus = "online";
          } else if (senderId != currentUserId && senderId == userId) {
            element.sender!.presenceStatus = "online";
          }
        }
      }
    }
  }

  @override
  void editMSG(value) {
    // TODO: implement editMSG
  }

  @override
  void addReactionChat(value) {
    // TODO: implement addReactionChat
  }

  void disableChatListener() {
    _socketService =
        navigatorGlobalKey.currentState!.context.read<SocketService>();

    _socketService!.disEnableChatListener();
  }

  @override
  void chatOnlyMSG(data) {
    final chatId = int.parse(data["chat_id"].toString());

    Message message = Message.fromJson(data);

    if (isUserArchived(data) == false) {
      if (data["group"] == null) {
        final int chatIndex = _chatList.indexWhere(
          (chat) => chat.messages.any((m) => m.chatId == chatId),
        );

        if (chatIndex != -1) {
          final messages = _chatList[chatIndex].messages;
          _chatList[chatIndex].unreadCount =
              _chatList[chatIndex].unreadCount! + 1;
          final int msgIndex = messages.indexWhere((m) => m.chatId == chatId);
          _chatList[chatIndex].messages.insert(0, message);
        } else {
          ChatMemberModel chatMemberModel = ChatMemberModel(
            chatGroupId: null,
            group: null,
            isGroup: false,
            lastActivity: DateTime.now(),
            messages: [message],
            receiver: data["receiver"],
            receiverId: data["receiver_id"],
            senderId: data["sender_id"],
            userPreferences: UserPreferences(
              isArchived: false,
              isBlocked: false,
              isMuted: false,
              pinned: false,
              starred: false,
            ),

            id: data["chat_id"],
            unreadCount: 1,
            sender: Receiver(
              id: data["sender"]["id"],
              firstName: data["sender"]["first_name"],
              lastName: data["sender"]["last_name"],
              username: data["sender"]["username"],
            ),
          );
          _chatList.insert(0, chatMemberModel);
        }
      } else {
        if (isUserArchived(data) == false) {
          // Extract chatId from data (adjust key if different, e.g., data["id"] or data["chat_id"])
          final int chatId = data["chat_id"] ?? data["id"] ?? 0;
          if (chatId == 0) {
            return;
          }

          final int chatIndex = _chatList.indexWhere(
            (chat) => chat.chatGroupId == data["group"]["id"],
          );

          final Message message = Message(
            id: data["id"],
            chatId: data["id"],
            senderId: 0,
            messageType: "",
            content: '',
            file: "",
            createdAt: DateTime.now(),
            fileData: null,
          );

          if (chatIndex != -1) {
            // Update existing chat: increment unread, add message at top
            final ChatMemberModel existingChat = _chatList[chatIndex];
            existingChat.unreadCount = (existingChat.unreadCount ?? 0) + 1;
            existingChat.messages.insert(0, message);
            existingChat.lastActivity = DateTime.now();
          } else {
            // Create new chat entry
            final ChatMemberModel chatMemberModel = ChatMemberModel(
              id: data["id"],
              chatGroupId: data["group"]["id"],
              isGroup: true,
              senderId: data["sender_id"],
              receiverId: data["receiver_id"],
              lastActivity: DateTime.now(),
              group:
                  data["group"] != null ? Group.fromJson(data["group"]) : null,
              sender:
                  data["sender"] != null
                      ? Receiver.fromJson(data["sender"])
                      : null,
              receiver:
                  data["receiver"] != null
                      ? Receiver.fromJson(data["receiver"])
                      : null,
              userPreferences: UserPreferences(
                isArchived: false,
                isBlocked: false,
                isMuted: false,
                pinned: false,
                starred: false,
              ),
              messages: [message],
              unreadCount: 1,
            );
            _chatList.insert(0, chatMemberModel);
          }
        }
      }
    } else {
      // Extract chatId from data (adjust key if different, e.g., data["id"] or data["chat_id"])
      final int chatId = data["chat_id"] ?? data["id"] ?? 0;
      if (chatId == 0) {
        return;
      }

      final int chatIndex = _chatList.indexWhere(
        (chat) => chat.chatGroupId == data["chat_group_id"],
      );

      final Message message = Message.fromJson(data);

      if (chatIndex != -1) {
        // Update existing chat: increment unread, add message at top
        final ChatMemberModel existingChat = _chatList[chatIndex];
        existingChat.unreadCount = (existingChat.unreadCount ?? 0) + 1;
        existingChat.messages.insert(0, message);
        existingChat.lastActivity = DateTime.now();
      } else {
        // Create new chat entry
        final ChatMemberModel chatMemberModel = ChatMemberModel(
          id: data["id"],
          chatGroupId: data["chat_group_id"],
          isGroup: true,
          senderId: data["sender_id"],
          receiverId: data["receiver_id"],
          lastActivity: DateTime.now(),
          group: data["group"] != null ? Group.fromJson(data["group"]) : null,
          sender:
              data["sender"] != null ? Receiver.fromJson(data["sender"]) : null,
          receiver:
              data["receiver"] != null
                  ? Receiver.fromJson(data["receiver"])
                  : null,
          userPreferences: UserPreferences(
            isArchived: false,
            isBlocked: false,
            isMuted: false,
            pinned: false,
            starred: false,
          ),
          messages: [message],
          unreadCount: 1,
        );
        _chatList.insert(0, chatMemberModel);
      }
    }

    sortPinnedChatsFast();
    notifyListeners();
  }

  bool isUserArchived(Map<String, dynamic> message) {
    final archivedPrefs = message['archived_preferences'] as List?;
    if (archivedPrefs == null) return false;

    return archivedPrefs.any((pref) {
      final userId = pref['user_id'] as int?;
      final isArchived = pref['is_archived'] as bool?;
      return userId == PrefUtils().getUserModel()?.profile?.id &&
          isArchived == true;
    });
  }

  @override
  void uploadDocumentMSG(data) {
    // TODO: implement uploadDocumentMSG
  }

  @override
  void reJoinRoom(data) {
    // TODO: implement reJoinRoom
  }

  void setReminderValue(result) {
    if (result != null) {
      // ✅ Properly typed result

      if (result is String) {
        final chatIndex = chatList.indexWhere(
          (c) => c.id.toString() == result.toString(),
        );
        if (chatIndex != -1) {
          chatList[chatIndex]
            ..isReminder = 0
            ..isEditReminder = 0
            ..nextReminderAt = null;
        }
      } else {
        if (result != null && result is ReminderResponseModel) {
          // Update your ChatMemberModel.isReminder and nextReminderAt
          final reminder = result.data; // Single reminder
          final chatIndex = chatList.indexWhere((c) => c.id == reminder.chatId);
          if (chatIndex != -1) {
            chatList[chatIndex]
              ..isReminder = 1
              ..isEditReminder = 1
              ..nextReminderAt = reminder.reminderAt;
          }
        }
      }
    }

    sortPinnedChatsFast();
    notifyListeners();
  }

  void setRemoveGroup(value) {
    final index = chatList.indexWhere((chat) => chat.chatGroupId == value);
    if (index != -1) {
      chatList.removeAt(index);
      getSuccessMessage('Group exited successfully');
    }

    notifyListeners();
  }

  @override
  void deleteMSGOnly(data) {
    printLog("Delete", data);
  }

  ///_____________________Login Api____________________///
  Future<void> searchChat(String value) async {
    _loading = true;

    _page = 1;

    notifyListeners();

    ApiResponse<ChatMemberListModel?> response = await _myRepo.chatUser(
      _page,
      type,
      true,
      value,
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      _chatList.clear();
      var chatUserModel = response.data!.data;
      _chatList.addAll(chatUserModel);
    }
    _loading = false;
    notifyListeners();
  }

  void resetSearch() {
    searchControllerText.text = "";
    searchChat("");
    notifyListeners();
  }

  @override
  void documentStatus(data) {
    // TODO: implement documentStatus
  }

  void setValue() {
    isValue = false;
    notifyListeners();
  }

  @override
  void groupCreate(data) {
    if (isUserArchived(data) == false) {
      // Extract chatId from data (adjust key if different, e.g., data["id"] or data["chat_id"])
      final int chatId = data["chat_id"] ?? data["id"] ?? 0;
      if (chatId == 0) {
        return;
      }

      final int chatIndex = _chatList.indexWhere(
        (chat) => chat.chatGroupId == data["chat_group_id"],
      );

      final Message message = Message(
        id: data["id"],
        chatId: data["id"],
        senderId: 0,
        messageType: "",
        content: '',
        file: "",
        createdAt: DateTime.now(),
        fileData: null,
      );

      if (chatIndex != -1) {
        // Update existing chat: increment unread, add message at top
        final ChatMemberModel existingChat = _chatList[chatIndex];
        existingChat.unreadCount = (existingChat.unreadCount ?? 0) + 1;
        existingChat.messages.insert(0, message);
        existingChat.lastActivity = DateTime.now();
      } else {
        // Create new chat entry
        final ChatMemberModel chatMemberModel = ChatMemberModel(
          id: data["id"],
          chatGroupId: data["chat_group_id"],
          isGroup: true,
          senderId: data["sender_id"],
          receiverId: data["receiver_id"],
          lastActivity: DateTime.now(),
          group: data["group"] != null ? Group.fromJson(data["group"]) : null,
          sender:
              data["sender"] != null ? Receiver.fromJson(data["sender"]) : null,
          receiver:
              data["receiver"] != null
                  ? Receiver.fromJson(data["receiver"])
                  : null,
          userPreferences: UserPreferences(
            isArchived: false,
            isBlocked: false,
            isMuted: false,
            pinned: false,
            starred: false,
          ),
          messages: [message],
          unreadCount: 1,
        );
        _chatList.insert(0, chatMemberModel);
      }
    }
    sortPinnedChatsFast();
    notifyListeners();
  }

  @override
  void activePinStatus(data) {
    // TODO: implement activePinStatus
  }
}
