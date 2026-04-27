import '../../../AppUtils/app_export_file.dart';
import '../../../Listeners/chat_listeners.dart';
import '../../../Model/ChatModel/chat_member_list_model.dart';
import '../../../Model/reminder_response_model.dart';
import '../../../RepositoryApi/chat_api_provider.dart';
import '../../../SocketService/socket_service.dart';

class ArchivedController extends ChangeNotifier implements ChatListeners {
  final _myRepo = ChatProviderAPI();

  bool _pagination = false, _loading = false;

  bool get pagination => _pagination;
  final List<ChatMemberModel> _archiveList = [];
  SocketService? _socketService;

  List<ChatMemberModel> get archiveList => _archiveList;

  bool get loading => _loading;
  int _page = 1, isPined = 0;

  ArchivedController() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      archivedList(false);
      _socketService =
          navigatorGlobalKey.currentState!.context.read<SocketService>();

      if (!_socketService!.isConnected) {
        _socketService!.connect();
      }
      _socketService!.enableChatListener(this);
    });
  }

  Future<void> archivedList(bool pagination) async {
    if (!_pagination) {
      _loading = true;
      notifyListeners();
      _archiveList.clear();
    }

    ApiResponse<ChatMemberListModel?> response = await _myRepo.chatUser(
      _page,
      "archived",
      pagination,
      "",
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var chatUserModel = response.data!.data;
      _archiveList.addAll(chatUserModel);
      isPined = response.data!.pinnedCount;
    }
    _loading = false;
    notifyListeners();
  }

  void removeChat(String chatId, int index) {
    _socketService!.chatDeleteRoom(chatId: chatId);
    _archiveList.removeAt(index);
    notifyListeners();
  }

  void setMuteEvent(bool? isMute, String chatId, int index) {
    if (archiveList[index].userPreferences!.isMuted!) {
      archiveList[index].userPreferences!.isMuted = false;
    } else {
      archiveList[index].userPreferences!.isMuted = true;
    }
    _socketService!.muteChat(chatId: chatId);
    sortPinnedChatsFast();
    notifyListeners();
  }

  void setArchiveEvent(bool isArchived, String chatId, int i) {
    archiveList[i].userPreferences!.isArchived = false;

    archiveList.removeAt(i);

    _socketService!.archiveChat(chatId: chatId);

    notifyListeners();
    sortPinnedChatsFast();
  }

  void setStarChatEvent(String chatId, int index) {
    if (archiveList[index].userPreferences!.starred!) {
      archiveList[index].userPreferences!.starred = false;
    } else {
      archiveList[index].userPreferences!.starred = true;
    }

    _socketService!.starChat(chatId: chatId);
    sortPinnedChatsFast();
    notifyListeners();
  }

  void setPinEvent(bool bool, String chatId, int i) {
    if (archiveList[i].userPreferences!.pinned!) {
      archiveList[i].userPreferences!.pinned = false;
      _socketService!.pinChat(chatId: chatId);
    } else {
      if (isPined < 4) {
        archiveList[i].userPreferences!.pinned = true;
        _socketService!.pinChat(chatId: chatId);
      } else {
        getFailedMessage("You can pin at most 3 chats.");
      }
    }
    sortPinnedChatsFast();
    notifyListeners();
  }

  void setBlockChat(String chatId, int i) {
    if (archiveList[i].userPreferences!.isBlocked == true) {
      archiveList[i].userPreferences!.isBlocked = false;
    } else {
      archiveList[i].userPreferences!.isBlocked = true;
    }
    _socketService!.blockChat(chatId: chatId);
    Navigator.pop(navigatorGlobalKey.currentState!.context);
    notifyListeners();
  }

  @override
  void addReactionChat(value) {
    // TODO: implement addReactionChat
  }

  @override
  @override
  void chatOnlyMSG(data) {

    final chatId = int.parse(data["chat_id"].toString());

    Message message = Message.fromJson(data);

    if (data["group"] == null) {
      final int chatIndex = _archiveList.indexWhere(
        (chat) => chat.messages.any((m) => m.chatId == chatId),
      );

      if (chatIndex != -1) {
        final messages = _archiveList[chatIndex].messages;
        _archiveList[chatIndex].unreadCount =
            _archiveList[chatIndex].unreadCount! + 1;
        final int msgIndex = messages.indexWhere((m) => m.chatId == chatId);
        _archiveList[chatIndex].messages.insert(0, message);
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
        _archiveList.insert(0, chatMemberModel);
      }
    } else {
      // Extract chatId from data (adjust key if different, e.g., data["id"] or data["chat_id"])
      final int chatId = data["chat_id"] ?? data["id"] ?? 0;
      if (chatId == 0) {

        return;
      }

      final int chatIndex = _archiveList.indexWhere(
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
        final ChatMemberModel existingChat = _archiveList[chatIndex];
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
        _archiveList.insert(0, chatMemberModel);
      }
    }

    sortPinnedChatsFast();
    notifyListeners();
  }

  @override
  void connectedStatusChat(value) {
    // TODO: implement connectedStatusChat
  }

  @override
  void deleteMSGOnly(data) {
    // TODO: implement deleteMSGOnly
  }

  @override
  void editMSG(value) {
    // TODO: implement editMSG
  }

  @override
  void errorMSG(data) {
    // TODO: implement errorMSG
  }

  @override
  void forwardMSG(value) {
    // TODO: implement forwardMSG
  }

  @override
  void reJoinRoom(data) {
    // TODO: implement reJoinRoom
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
  void replyMSG(value) {
    // TODO: implement replyMSG
  }

  @override
  void uploadDocumentMSG(data) {
    // TODO: implement uploadDocumentMSG
  }

  void sortPinnedChatsFast() {
    archiveList.sort((a, b) => _compareChats(a, b));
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

    // 4️⃣ Last activity
    final aActivity = a.lastActivity ?? DateTime(1970);
    final bActivity = b.lastActivity ?? DateTime(1970);
    return bActivity.compareTo(aActivity);
  }

  void setReminderValue(result) {
    if (result != null) {
      // ✅ Properly typed result

      if (result is String) {
        final chatIndex = archiveList.indexWhere(
          (c) => c.id.toString() == result.toString(),
        );
        if (chatIndex != -1) {
          archiveList[chatIndex]
            ..isReminder = 0
            ..isEditReminder = 0
            ..nextReminderAt = null;
        }
      } else {
        if (result != null && result is ReminderResponseModel) {
          // Update your ChatMemberModel.isReminder and nextReminderAt
          final reminder = result.data; // Single reminder
          final chatIndex = archiveList.indexWhere(
            (c) => c.id == reminder.chatId,
          );
          if (chatIndex != -1) {
            archiveList[chatIndex]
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

  @override
  void documentStatus(data) {
    // TODO: implement documentStatus
  }

  @override
  void groupCreate(data) {
    print("Group Create: ${data.toString()}");

    // Extract chatId from data (adjust key if different, e.g., data["id"] or data["chat_id"])
    final int chatId = data["chat_id"] ?? data["id"] ?? 0;
    if (chatId == 0) {
      print("Error: No chat_id in data");
      return;
    }

    final int chatIndex = _archiveList.indexWhere(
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
      final ChatMemberModel existingChat = _archiveList[chatIndex];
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
      _archiveList.insert(0, chatMemberModel);
    }
    sortPinnedChatsFast();
    notifyListeners();
  }

  @override
  void activePinStatus(data) {
    // TODO: implement activePinStatus
  }

  @override
  void onCallAcceptSuccess(data) {
    // TODO: implement onCallAcceptSuccess
  }

  @override
  void onCallAccepted(data) {
    // TODO: implement onCallAccepted
  }

  @override
  void onCallDeclined(data) {
    // TODO: implement onCallDeclined
  }

  @override
  void onCallEnded(data) {
    // TODO: implement onCallEnded
  }

  @override
  void onCallIncoming(data) {
    // TODO: implement onCallIncoming
  }

  @override
  void onCallInitiated(data) {
    // TODO: implement onCallInitiated
  }

  @override
  void onCallMissed(data) {
    // TODO: implement onCallMissed
  }

  @override
  void onCallParticipantAdded(data) {
    // TODO: implement onCallParticipantAdded
  }

  @override
  void onCallParticipantLeft(data) {
    // TODO: implement onCallParticipantLeft
  }
}
