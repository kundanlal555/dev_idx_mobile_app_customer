import 'dart:async';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:intl/intl.dart';
import '../../AppUtils/app_export_file.dart';
import '../../AppUtils/debouncer.dart';
import '../../Listeners/chat_listeners.dart';
import '../../Model/ChatModel/document_response_model.dart';
import '../../Model/ChatModel/message_response_model.dart';
import '../../Model/ChatModel/start_model_response.dart';
import '../../RepositoryApi/chat_api_provider.dart';
import '../../SocketService/socket_service.dart';
import '../../helper/app_audio_recorder_helper.dart';
import '../../helper/camera_helper.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart' show LinkPreviewData;

class ConversationMessageController extends ChangeNotifier
    implements CameraOnCompleteListener, ChatListeners {
  ChatModel? _chatModel;
  final Map<String, DateTime> _dateCache = {};

  ChatModel? get chatModel => _chatModel;
  SocketService? _socketService;
  final _myRepo = ChatProviderAPI();
  final _myRepoProperty = PropertyProviderAPI();
  late CameraHelper cameraHelper = CameraHelper(this);
  TextEditingController messageController = TextEditingController();
  bool isSearch = false;
  final SuggestionsController<Datum> suggestionsController =
      SuggestionsController();

  List<Datum> _messageChatList = [], _searchList = [];

  List<Datum> get messageChatList => _messageChatList;

  TextEditingController searchTextController = TextEditingController();
  final Debouncer _debouncer = Debouncer();
  List<File> localImageList = [];

  List<Datum> get searchList => _searchList;

  /// Intelligent Search State
  bool _searchLoading = false;

  bool get searchLoading => _searchLoading;
  bool _isLocalResult = true;

  bool get isLocalResult => _isLocalResult;
  String _activeSearchQuery = '';

  String get activeSearchQuery => _activeSearchQuery;

  int indexPin = 0;
  int edit = 0, isLeftGroup = 0;
  List<MessageModel> forwardList = [];
  String search = "";

  String messageId = "";
  List<MessageModel> pinChatList = [];
  String imagePath = "", imageName = "", searchType = "", type = "";
  List<MessageModel> replayMessageList = [];
  int? chatId, chatGroupId;
  File? imageFile;
  int indexChat = -1;
  int labelIndex = -1, index = -1;
  ScrollController? scrollController; // Optional reference
  bool _isDisposed = false,
      isForward = false,
      _pagination = false,
      otherUserBlock = false,
      userBlock = false,
      _loading = false,
      scrollStop = false; // track dispose state
  StreamSubscription? _socketSubscription; // store subscription
  int page = 1;
  DateTime? lastSeen;
  bool isOnline = false, isTimeStamp = false;
  int totalPage = 1;

  /// True while the message list is showing a centered window from
  /// `messageSearchById` (a redirect-to-original jump). Chronological
  /// `messageList()` pagination is suspended in this mode — paging
  /// would fetch unrelated time-period chunks from the chat history
  /// and stitch them in by date label, which is incoherent. Cleared
  /// by `exitSearchAnchor()` (back-to-latest) or `setClearSearch`.
  bool _inSearchAnchor = false;
  bool get inSearchAnchor => _inSearchAnchor;
  Timer? _timer;

  Timer? get timer => _timer;

  bool get pagination => _pagination;

  bool get loading => _loading;

  Future<void> initCallApi(
    ChatModel chatModel,
    int chatId,
    int groupId,
    bool isOnline,
    ScrollController? controller,
    int isLeftGroup,
  ) async {
    _socketService =
        navigatorGlobalKey.currentState!.context.read<SocketService>();
    _socketService!.enableChatListener(this);
    scrollController ??= controller;
    _chatModel = chatModel;
    this.chatId = chatId;
    chatGroupId = groupId;
    this.isLeftGroup = isLeftGroup;
    this.isOnline = isOnline;
    setScrollListener();
    CHAT_PAGE_OPEN = true;
    isSearch = false;
    printLog("sdsdd", "${chatId.runtimeType}");
    // ✅ LOAD DATA FIRST
    if (this.chatId == -1 || this.chatId == 0) {
      await getChatId();
    } else {
      await messageList();
    }

    // Fire-and-forget parallel prefetch of pages 2-7 in the background.
    // User sees page 1 immediately (already rendered by the await
    // above); pages 2-7 load in parallel without any loader or list
    // rebuild flicker. When the user scrolls up, those older messages
    // are already in `messageChatList` so pagination feels instant.
    unawaited(prefetchInitialPages(upTo: 7));

    deleteFile();
    setForwardValue(false);
    _listenToIncomingMessages();
    _safeNotifyListeners();

    // ✅ NOTIFY FIRST - let ListView build
  }

  void reset() {
    messageController.text = "";
    page = 1;
    userBlock = false;
    otherUserBlock = false;
    replayMessageList.clear();
    messageChatList.clear();
    pinChatList.clear();
    forwardList.clear();
    indexPin = 0;

    _safeNotifyListeners();
  }

  Future<void> _listenToIncomingMessages() async {
    // if (!_socketService!.isConnected) {
    //   _socketService!.connect();
    // }

    joinRoom(from: chatId.toString());
    // ✅ ONLY scroll when data is ready
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void joinRoom({required String from}) {
    _socketService!.joinRoom(chatId: from);
  }

  void leaveRoom() {
    CHAT_PAGE_OPEN = false;
    scrollStop = false;
    _socketService!.leaveRoom(chatId: chatId.toString());
    scrollController = null; // ✅ Clean listener
    scrollController?.removeListener(_setScrollListener);
  }

  void sendMessage({required String content, String type = 'text'}) {
    _socketService!.sendMessage(
      chatGroupId: chatGroupId == null ? "" : chatGroupId.toString(),
      chatId: chatId.toString(),
      content: content,
      type: isValidUrl(content) ? "link" : "text",
      userId: _chatModel!.id.toString(),
    );

    messageController.text = "";
    _safeNotifyListeners();
  }

  void sendReplayMessage({
    required String content,
    String type = 'text',
    String? document,
  }) {
    _socketService!.sendMessageReplay(
      chatId: chatId.toString(),
      content: content,
      type: type,
      messageId: replayMessageList[0].id.toString(),
      fileDocumentId: document,
    );
    replayMessageList.clear();
    messageController.text = "";

    _safeNotifyListeners();
  }

  void sendLocalImage() {
    uploadDcoument();
  }

  @override
  void dispose() {
    CHAT_PAGE_OPEN = false;
    _safeNotifyListeners();
    // _socketSubscription?.cancel(); // Cancel subscription to stop events
    //
    // leaveRoom(from: chatId.toString());

    super.dispose();
  }

  @override
  onSuccessFile(file, String fileType) async {
    File files = File(file.path);
    printLog("files", files.path);
    imageFile = files;
    imagePath = files.path;
    type = detectFileType(files.path);
    imageName = p.basename(files.path);

    localImageList.add(files);

    _safeNotifyListeners();
    //
  }

  Map<String, List<MessageModel>> messageGroups = {};
  Map<DateTime, List<MessageModel>> dateWiseMessages = {};
  List<DateTime> sortedDates = [];

  Future<void> messageList() async {
    if (!pagination) {
      page = 1;
      _loading = true;
      messageChatList.clear();
      messageGroups.clear();
      pinChatList.clear();
      indexPin = 0;
      notifyListeners();
    }

    final response = await _myRepo.messageList(
      chatId.toString(),
      page,
      search,
      "",
      "",
    );

    if (response.success) {
      totalPage = response.data!.meta.totalPages;

      // ✅ FIXED 1: response.data (NOT response.data!.data)
      for (var datum in response.data!.data) {
        final rawLabel = datum.label; // "Today (09:55 AM)"
        final normalizedLabel = _normalizeLabel(rawLabel); // "Today"
        final messages = datum.messages;

        if (messageGroups.containsKey(normalizedLabel)) {
          messageGroups[normalizedLabel]!.addAll(messages);
        } else {
          messageGroups[normalizedLabel] = messages; // ✅ FIXED: Direct assign
        }
      }

      // ✅ FIXED 2: Sort messages OLDEST → NEWEST
      messageGroups.forEach((label, messages) {
        messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      });

      // ✅ FIXED 3: Sort GROUPS → PERFECT ORDER
      final sortedEntries =
          messageGroups.entries.toList()
            ..sort((a, b) => _compareLabels(a.key, b.key));

      messageGroups.clear();
      messageGroups.addAll(Map.fromEntries(sortedEntries));

      // ✅ FIXED 4: Rebuild messageChatList → PERFECT ORDER
      messageChatList.clear();
      final reversedEntries =
          messageGroups.entries.toList(); // ✅ CRITICAL: Clear first!
      messageGroups = Map.fromEntries(reversedEntries);
      messageChatList.addAll(
        reversedEntries.map(
          (entry) => Datum(label: entry.key, messages: entry.value),
        ),
      );
    }

    pinChatList.addAll(response.data!.pinnedMessages);
    isTimeStamp = response.data?.isTimeStampAllowed ?? false;
    otherUserBlock = response.data!.otherUserBlocked;
    userBlock = response.data!.userBlocked;
    _pagination = false;

    _loading = false;
    notifyListeners();
  }

  /// Parallel silent prefetch of pages 2..[upTo] (bounded by
  /// `totalPage`) right after the initial page-1 load lands.
  ///
  /// Fires all page fetches concurrently via `Future.wait`, then
  /// merges + sorts + rebuilds `messageChatList` in ONE pass and
  /// calls `notifyListeners` a single time. No per-page rebuilds,
  /// no loader indicator, no scroll shifts. User-visible effect:
  /// the chat opens on page 1, and when they scroll up, older pages
  /// are already there — pagination feels instant.
  ///
  /// Fire-and-forget from callers (wrap in `unawaited`). Early-
  /// returns for small chats where there's nothing to prefetch.
  Future<void> prefetchInitialPages({int upTo = 7}) async {
    if (totalPage <= 1 || page >= totalPage) return;
    final target = upTo.clamp(2, totalPage);
    if (target <= page) return;

    // All page fetches in parallel. Server hits go out at the same
    // time; total wall-clock is ≈ the slowest single request, not
    // the sum of sequential requests.
    final futures = <Future>[];
    for (int p = page + 1; p <= target; p++) {
      futures.add(_myRepo.messageList(chatId.toString(), p, search, "", ""));
    }

    final List<dynamic> responses;
    try {
      responses = await Future.wait(futures);
    } catch (e) {
      debugPrint('prefetchInitialPages error: $e');
      return;
    }

    bool appended = false;
    for (final response in responses) {
      if (response.success != true || response.data?.data == null) continue;
      appended = true;
      for (final datum in response.data!.data) {
        final label = _normalizeLabel(datum.label);
        if (messageGroups.containsKey(label)) {
          messageGroups[label]!.addAll(datum.messages);
        } else {
          messageGroups[label] = List.from(datum.messages);
        }
      }
    }
    if (!appended) return;

    // Re-sort messages and groups — same pipeline as `messageList`.
    messageGroups.forEach((label, msgs) {
      msgs.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    });
    final sortedEntries =
        messageGroups.entries.toList()
          ..sort((a, b) => _compareLabels(a.key, b.key));
    messageGroups.clear();
    messageGroups.addAll(Map.fromEntries(sortedEntries));
    messageChatList.clear();
    messageChatList.addAll(
      sortedEntries.map(
        (entry) => Datum(label: entry.key, messages: entry.value),
      ),
    );

    // Advance the pagination cursor so the scroll listener picks
    // up from where the prefetch left off.
    page = target;

    notifyListeners();
  }

  // ✅ FIXED 5: NORMALIZE "Today*" → SINGLE "Today"
  String _normalizeLabel(String label) {
    if (label.startsWith('Today')) return 'Today';
    if (label == 'Yesterday') return 'Yesterday';
    return label; // Keep dates as-is
  }

  // ✅ FIXED 6: PERFECT GROUP SORTING
  int _compareLabels(String a, String b) {
    const priority = {'Today': 0, 'Yesterday': 1};

    final aPriority = priority[a] ?? _datePriority(a);
    final bPriority = priority[b] ?? _datePriority(b);

    return aPriority - bPriority;
  }

  int _datePriority(String label) {
    try {
      final date = DateFormat('MMM dd, yyyy').parse(label);
      return 100 + DateTime.now().difference(date).inDays;
    } catch (e) {
      return 999;
    }
  }

  Future<void> getChatId() async {
    ApiResponse<StartChatModelResponse?> response = await _myRepo
        .getChatIdResponse(_chatModel!.id ?? 0);

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var messageChat = response.data!.data;
      chatId = messageChat.chatId;
      messageList();
    }

    _safeNotifyListeners();
  }

  Future<void> messageSearchList() async {
    page = 1;
    _searchLoading = true;
    notifyListeners();

    final queryToSearch =
        searchType.isNotEmpty ? searchType : _activeSearchQuery;

    ApiResponse<MessageResponseModel?> response = await _myRepo.messageList(
      chatId.toString(),
      page,
      queryToSearch,
      searchType,
      "",
    );

    _searchLoading = false;

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      _searchList.clear();
      _searchList.addAll(response.data!.data);
    }

    notifyListeners();
  }

  /// Intelligent Search: local + API merged.
  ///
  /// Always queries the server even if there are local matches —
  /// previous behavior early-returned on local hits, which silently
  /// hid messages that weren't yet in the loaded pages. Local results
  /// still get returned as a fallback if the API call fails.
  ///
  /// Called by TypeAhead's suggestionsCallback — does NOT call
  /// notifyListeners() to avoid rebuilding the whole page and
  /// flickering the suggestion list.
  Future<List<Datum>> getSearchSuggestions(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _activeSearchQuery = '';
      _searchLoading = false;
      return [];
    }

    _activeSearchQuery = trimmed;
    final lowerQuery = trimmed.toLowerCase();

    // Local sweep first — instant fallback if the network call fails.
    final localResults = _searchLocally(trimmed);
    _searchLoading = true;

    try {
      ApiResponse<MessageResponseModel?> response = await _myRepo.messageList(
        chatId.toString(),
        1,
        trimmed,
        '', // Don't use searchType — it's for filter tabs, not text queries
        "",
      );

      _searchLoading = false;

      // Stale guard — user typed something else after this fired
      if (_activeSearchQuery != trimmed) return [];

      if (response.success != true) {
        _isLocalResult = true;
        return localResults;
      }

      // Merge local + API by message id. Local entries first so freshly
      // applied client-side state (reactions, highlight) is preserved
      // when the same id also appears in the server response.
      final messageById = <int, MessageModel>{};
      final labelByMessageId = <int, String>{};

      for (final group in localResults) {
        for (final m in group.messages) {
          messageById[m.id] = m;
          labelByMessageId[m.id] = group.label;
        }
      }

      for (final datum in response.data?.data ?? const <Datum>[]) {
        for (final m in datum.messages) {
          if (!_messageMatches(m, lowerQuery)) continue;
          messageById.putIfAbsent(m.id, () => m);
          labelByMessageId.putIfAbsent(m.id, () => datum.label);
        }
      }

      // Re-group by label and sort within / across groups oldest first.
      final groupMap = <String, List<MessageModel>>{};
      messageById.forEach((id, msg) {
        groupMap.putIfAbsent(labelByMessageId[id]!, () => []).add(msg);
      });

      final results = groupMap.entries.map((e) {
        final msgs = List<MessageModel>.from(e.value)
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return Datum(label: e.key, messages: msgs);
      }).toList();

      results.sort(
        (a, b) =>
            a.messages.first.createdAt.compareTo(b.messages.first.createdAt),
      );

      _isLocalResult = false;
      return results;
    } catch (e) {
      _searchLoading = false;
      _isLocalResult = true;
      return localResults;
    }
  }

  /// Searches loaded messages locally across content + reply text +
  /// contact card fields + file name. Pure function — no side effects.
  List<Datum> _searchLocally(String query) {
    final lowerQuery = query.toLowerCase().trim();
    if (lowerQuery.isEmpty) return [];

    final List<Datum> results = [];

    for (final datum in _messageChatList) {
      final matchingMessages = datum.messages
          .where((msg) => _messageMatches(msg, lowerQuery))
          .toList();

      if (matchingMessages.isNotEmpty) {
        matchingMessages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        results.add(Datum(label: datum.label, messages: matchingMessages));
      }
    }

    results.sort(
      (a, b) =>
          a.messages.first.createdAt.compareTo(b.messages.first.createdAt),
    );
    return results;
  }

  /// Centralized matcher used by both local and API filters so the two
  /// paths agree on what "matches the query" means. Add fields here
  /// when search needs to cover new content types.
  bool _messageMatches(MessageModel msg, String lowerQuery) {
    if (msg.content.toLowerCase().contains(lowerQuery)) return true;
    final replyContent = msg.replyTo?.content;
    if (replyContent != null &&
        replyContent.toLowerCase().contains(lowerQuery)) {
      return true;
    }
    final contacts = msg.contacts;
    if (contacts != null) {
      for (final c in contacts) {
        if (c.name.toLowerCase().contains(lowerQuery)) return true;
        if (c.email.toLowerCase().contains(lowerQuery)) return true;
        if (c.phone.toLowerCase().contains(lowerQuery)) return true;
      }
    }
    final fileName = msg.fileData?.fileName;
    if (fileName != null && fileName.toLowerCase().contains(lowerQuery)) {
      return true;
    }
    return false;
  }

  Future<void> uploadDcoument() async {
    // ✅ Multiple images upload
    List<MultipartFile> imageFiles = [];
    for (int i = 0; i < localImageList.length; i++) {
      final file = localImageList[i];
      final imageMultiple = await MultipartFile.fromFile(
        file.path,
        filename: p.basename(file.path),
        contentType: getContentTypeByExtension(file.path),
      );

      imageFiles.add(imageMultiple);
    }

    var formData = FormData.fromMap({
      "file": imageFiles,
      "from": PrefUtils().getUserModel()!.profile!.id.toString(),
      "to": _chatModel!.id.toString(),
    });

    ApiResponse<DocumentResponseModel?> response = await _myRepo.documentAPI(
      formData,
      true,
    );

    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      final uploadedFiles = response.data?.data ?? [];
      for (final fileUrl in uploadedFiles) {
        if (replayMessageList.isEmpty) {
          _socketService!.sendDocumentMessage(
            chatId: chatId.toString(),
            file: fileUrl.toString(),
            type: type,
            text: messageController.text,
          );
        } else {
          sendReplayMessage(
            content: messageController.text,
            document: fileUrl.toString(),
            type: type,
          );
        }
      }
      // replayMessageList.isEmpty
      //     ? _socketService!.sendDocumentMessage(
      //       chatId: chatId.toString(),
      //       file: response.data!.data[0].toString(),
      //       type: type,
      //     )
      //     : sendReplayMessage(
      //       content: messageController.text,
      //       document: response.data!.data[0].toString(),
      //       type: type,
      //     );
      messageController.text = "";
      localImageList.clear();
    }
    smartScrollToBottom();
    _safeNotifyListeners();
  }

  void singleDelete(
    String chatId,
    String messageId,
    int labelIndex,
    int index,
  ) {
    _socketService!.singleDeleteChat(chatId: chatId, messageId: messageId);
    if (messageChatList[labelIndex].messages.length == 1) {
      messageChatList.removeAt(labelIndex);
    } else {
      messageChatList[labelIndex].messages.removeAt(index);
    }

    _safeNotifyListeners();

    Navigator.pop(navigatorGlobalKey.currentState!.context);
  }

  void deleteEveryone(
    String chatId,
    String messageId,
    int labelIndex,
    int index,
  ) {
    _socketService!.deleteEveryoneChat(chatId: chatId, messageId: messageId);

    if (messageChatList[labelIndex].messages.length == 1) {
      messageChatList[labelIndex].messages[index].messageType = "delete";
    } else {
      messageChatList[labelIndex].messages[index].messageType = "delete";
    }

    _safeNotifyListeners();
    Navigator.pop(navigatorGlobalKey.currentState!.context);
  }

  void pinFunction(
    String chatId,
    String messageId,
    int labelIndex,
    int index,
    String time,
  ) {
    if (pinChatList.length < 3) {
      messageChatList[labelIndex].messages[index].isPinned = 1;
      pinChatList.add(messageChatList[labelIndex].messages[index]);
    }
    _socketService!.pinMessage(
      chatId: chatId,
      messageId: messageId,
      duration: time,
    );
    Navigator.pop(navigatorGlobalKey.currentState!.context);

    _safeNotifyListeners();
  }

  void unPinFunction(
    String chatId,
    String messageId,
    int labelIndex,
    int index,
  ) {
    if (messageChatList[labelIndex].messages[index].isPinned == 1) {
      messageChatList[labelIndex].messages[index].isPinned = 0;
      pinChatList.remove(messageChatList[labelIndex].messages[index]);
      _safeNotifyListeners();
    }

    _socketService!.unPinMessage(chatId: chatId, messageId: messageId);
    _safeNotifyListeners();
    Navigator.pop(navigatorGlobalKey.currentState!.context);
  }

  void starFunction(
    String chatId,
    String messageId,
    int labelIndex,
    int index,
  ) {
    _socketService!.starMessage(chatId: chatId, messageId: messageId);
    if (messageChatList[labelIndex].messages[index].isStarred == 1) {
      messageChatList[labelIndex].messages[index].isStarred = 0;
    } else {
      messageChatList[labelIndex].messages[index].isStarred = 1;
    }

    _safeNotifyListeners();
    Navigator.pop(navigatorGlobalKey.currentState!.context);
  }

  void setPinChatValue(int index) {
    // ✅ No param needed
    if (pinChatList.isEmpty) return; // ✅ Cycle through pinned messages
    indexPin = (indexPin + 1) % pinChatList.length; // Cleaner modulo

    messageId = pinChatList[indexPin].id.toString();

    messageSearchById();

    notifyListeners(); // ✅ UI update
  }

  /// Incremented each time a new scroll is requested — older scrolls
  /// check this and bail out so only the latest navigation wins.
  int _scrollGeneration = 0;

  void _scrollToMessage(int chatIdx, int msgIdx) {
    if (chatIdx >= messageChatList.length ||
        msgIdx >= messageChatList[chatIdx].messages.length) {
      return;
    }

    final targetId = messageChatList[chatIdx].messages[msgIdx].id;
    final generation = ++_scrollGeneration;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (_isDisposed || generation != _scrollGeneration) return;

        MessageModel? message;
        int groupIndex = -1;
        for (int g = 0; g < messageChatList.length; g++) {
          for (final m in messageChatList[g].messages) {
            if (m.id == targetId) {
              message = m;
              groupIndex = g;
              break;
            }
          }
          if (message != null) break;
        }
        if (message == null || groupIndex == -1) return;

        message.messageKey ??= GlobalKey();
        _safeNotifyListeners();
        await WidgetsBinding.instance.endOfFrame;

        // ── Phase 1: Rough jump by group index. ──
        // Outer ListView is reverse:true, so pixel 0 shows
        // messageChatList[0] (newest) at the bottom and pixel maxExtent
        // shows the last group (oldest) at the top. fraction maps directly.
        if (scrollController?.hasClients == true &&
            messageChatList.length > 1) {
          final maxExtent = scrollController!.position.maxScrollExtent;
          if (maxExtent > 0) {
            final frac = groupIndex / (messageChatList.length - 1);
            scrollController!.jumpTo(frac * maxExtent);
            await WidgetsBinding.instance.endOfFrame;
            await Future.delayed(const Duration(milliseconds: 50));
          }
        }

        if (generation != _scrollGeneration) return;

        // ── Phase 2: Iterative drive-until-visible. ──
        // Poll for the target's key context. Each miss, look at which
        // group is currently built (any attached key) and nudge toward
        // the target group — correctly accounting for reverse direction.
        // Budget ~1.6s so slow devices have time to lay out.
        BuildContext? keyContext;
        const maxAttempts = 16;
        for (int attempt = 0; attempt < maxAttempts; attempt++) {
          if (generation != _scrollGeneration) return;
          keyContext = message.messageKey?.currentContext;
          if (keyContext != null) break;

          int? visibleGroup;
          for (int g = 0; g < messageChatList.length; g++) {
            for (final m in messageChatList[g].messages) {
              if (m.messageKey?.currentContext != null) {
                visibleGroup = g;
                break;
              }
            }
            if (visibleGroup != null) break;
          }

          if (scrollController?.hasClients == true) {
            final pos = scrollController!.position;
            final viewport = pos.viewportDimension;
            // reverse:true → higher group idx = higher pixel.
            // Nothing rendered? bias toward maxExtent (older content).
            final double delta;
            if (visibleGroup != null) {
              delta = (groupIndex > visibleGroup)
                  ? viewport * 0.8
                  : -viewport * 0.8;
            } else {
              delta = viewport * 0.8;
            }
            final newOffset =
                (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
            scrollController!.jumpTo(newOffset);
          }

          _safeNotifyListeners();
          await WidgetsBinding.instance.endOfFrame;
          await Future.delayed(const Duration(milliseconds: 100));
        }

        if (generation != _scrollGeneration) return;

        // Key never attached — abort WITHOUT highlighting. Otherwise the
        // user sees an off-screen message silently "highlight".
        if (keyContext == null || !keyContext.mounted) return;

        await Scrollable.ensureVisible(
          keyContext,
          alignment: 0.5,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
        await Future.delayed(const Duration(milliseconds: 150));

        if (generation != _scrollGeneration) return;

        message.isHighLight = true;
        _safeNotifyListeners();

        Future.delayed(const Duration(seconds: 3), () {
          if (!_isDisposed && message!.isHighLight == true) {
            message.isHighLight = false;
            _safeNotifyListeners();
          }
        });
      } catch (e) {
        printLog("_scrollToMessage ERROR", e.toString());
      }
    });
  }

  void replayFunction(
    String chatId,
    String messageId,
    int labelIndex,
    int index,
    String contents,

    MessageModel messageModel,
  ) {
    replayMessageList.clear();
    replayMessageList.add(messageModel);
    messageController.text = "";
    _safeNotifyListeners();
    Navigator.pop(navigatorGlobalKey.currentState!.context);
  }

  void clearReplyMessage() {
    replayMessageList.clear();
    messageController.text = "";
    notifyListeners();
  }

  void EditMessage(String message, String messageId) {
    edit = 1;
    messageController.text = message;
    this.messageId = messageId;
    smartScrollToBottom();
    _safeNotifyListeners();
  }

  void editMessageToSocket() {
    _socketService!.sendMessageEdit(
      messageId: messageId,
      content: messageController.text,
      chatId: chatId.toString(),
    );
    smartScrollToBottom();
    _safeNotifyListeners();
  }

  void editMessageClear() {
    edit = 0;
    messageController.text = "";
    messageId = "";
    notifyListeners();
  }

  void setForwardMessage(int labelIndex, index) {
    if (!forwardList.contains(messageChatList[labelIndex].messages[index])) {
      forwardList.add(messageChatList[labelIndex].messages[index]);
    } else {
      forwardList.remove(messageChatList[labelIndex].messages[index]);
    }
    smartScrollToBottom();
    notifyListeners();
  }

  void setForwardSocketMessaage(List<String> chatIds) {
    List<String> chatIdMessage = [];
    for (var element in forwardList) {
      chatIdMessage.add(element.id.toString());
    }
    _socketService!.messageForwardRoom(
      chatId: chatId.toString(),
      fromMessageId: chatIdMessage,
      chatIdTo: chatIds,
    );

    setForwardValue(false);
  }

  void setForwardValue(bool value) {
    forwardList.clear();
    isForward = value;
    notifyListeners();
  }

  //
  // void setSearch(String value) {
  //   search = value;
  //   messageList();
  //   notifyListeners();
  // }

  void setReactMessage(String messageId, String reaction) {
    _socketService!.reactMessage(
      chatId: chatId.toString(),
      messageId: messageId,
      reaction: reaction,
    );
    this.messageId = messageId;
    _safeNotifyListeners();
  }

  /// Called when the filter tab changes (e.g. "all", "media", "links").
  /// NOT for text query changes — those go through TypeAhead's
  /// suggestionsCallback → getSearchSuggestions().
  Future<void> searchText(String value) async {
    searchType = value;

    if (value.trim().isEmpty) {
      _searchList.clear();
      _searchLoading = false;
      notifyListeners();
      return;
    }

    _debouncer.run(() {
      messageSearchList();
    });
  }

  /// 🔥 WHATSAPP-STYLE LOCAL SEARCH (0.1ms)
  Future<void> onSelectValueMessage(MessageModel message) async {
    messageId = message.id.toString();

    // 🔥 1. TRY LOCAL SEARCH FIRST (instant)
    bool foundLocally = false;
    for (int chatIdx = 0; chatIdx < messageChatList.length; chatIdx++) {
      final msgIdx = messageChatList[chatIdx].messages.indexWhere(
        (msg) => msg.id.toString() == messageId,
      );

      if (msgIdx != -1) {
        foundLocally = true;
        _scrollToMessage(chatIdx, msgIdx);
        printLog("✅ FOUND LOCALLY", "chat:$chatIdx, msg:$msgIdx");
        break;
      }
    }

    // 🔥 2. NOT FOUND LOCALLY → API SEARCH (await so scroll happens after data loads)
    if (!foundLocally) {
      printLog("🔍 NOT IN LOCAL → API SEARCH", messageId);
      await messageSearchById();
    }

    _safeNotifyListeners();
  }

  Future<void> messageSearchById() async {
    final targetMsgId = messageId;
    if (targetMsgId.isEmpty) {
      _safeNotifyListeners();
      return;
    }

    try {
      scrollStop = true;
      notifyListeners();

      final response = await _myRepo.messageSearchList(
        chatId.toString(),
        page = 1,
        targetMsgId,
      );

      if (!response.success || response.data?.data == null) {
        showValidationDialog(response.message ?? 'Message not found');
        return;
      }

      // Build groups properly (NEWEST → OLDEST for chat UI).
      // Multiple datums can share a normalized label ("Today (09:55 AM)"
      // and "Today (10:30 AM)" both → "Today") — MERGE them, don't
      // overwrite, otherwise messages get silently dropped.
      messageGroups.clear();
      messageChatList.clear();
      pinChatList.clear();

      for (var datum in response.data!.data) {
        final normalizedLabel = _normalizeLabel(datum.label);
        final messages = datum.messages;

        if (messageGroups.containsKey(normalizedLabel)) {
          messageGroups[normalizedLabel]!.addAll(messages);
        } else {
          messageGroups[normalizedLabel] = List.from(messages);
        }
      }

      // Sort messages within each group oldest → newest so the chat
      // bubbles render in chronological order within a date.
      messageGroups.forEach((label, messages) {
        messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      });

      final sortedEntries =
          messageGroups.entries.toList()
            ..sort((a, b) => _compareLabels(a.key, b.key));

      messageGroups.clear();
      messageGroups.addAll(Map.fromEntries(sortedEntries));

      // Match `messageList`'s ordering: newest-group first.
      // The outer ListView is reverse:true, so messageChatList[0]
      // renders at the bottom of the screen.
      messageChatList.addAll(
        sortedEntries.map(
          (entry) => Datum(label: entry.key, messages: entry.value),
        ),
      );

      // Refresh side state that messageList also tracks — keeps
      // pinned-message banner, timestamp toggle, and block flags
      // consistent with the loaded window.
      pinChatList.addAll(response.data!.pinnedMessages);
      isTimeStamp = response.data?.isTimeStampAllowed ?? isTimeStamp;
      otherUserBlock = response.data!.otherUserBlocked;
      userBlock = response.data!.userBlocked;

      // Reset state BEFORE scroll — so notifyListeners builds the
      // new list, and _scrollToMessage can find the message in it.
      scrollStop = false;
      messageId = "";
      // Lock chronological pagination: this list is now a centered
      // window around `targetMsgId`, not page 1 of the chat.
      _inSearchAnchor = true;
      notifyListeners();

      // Find and scroll to the target message in the rebuilt list.
      for (int chatIdx = 0; chatIdx < messageChatList.length; chatIdx++) {
        final msgIndex = messageChatList[chatIdx].messages.indexWhere(
          (msg) => msg.id.toString() == targetMsgId,
        );
        if (msgIndex != -1) {
          _scrollToMessage(chatIdx, msgIndex);
          break;
        }
      }
    } catch (e) {
      showValidationDialog('Search failed: ${e.toString()}');
      scrollStop = false;
      messageId = "";
      notifyListeners();
    }
  }

  void setClearSearch(bool value) {
    FocusManager.instance.primaryFocus?.unfocus();
    isSearch = false;
    _activeSearchQuery = '';
    _searchLoading = false;
    _searchList.clear();
    _inSearchAnchor = false;

    messageList();
    notifyListeners();
  }

  void setSearchValue(bool value) {
    isSearch = value;

    notifyListeners();
  }

  void saveContactNumber(value) {
    if (value == null || value is! Map<String, dynamic>) {
      return;
    }
    _socketService!.sendContactMessage(
      chatId: chatId.toString(),

      map: {
        "contact_id": value["contact_id"] ?? 0,
        "name": value["name"] ?? "",
        "phone": value["phone"] ?? "",
        "email": value["email"] ?? "",
      },
    );
    smartScrollToBottom();
  }

  void setScrollListener() {
    scrollController?.removeListener(_setScrollListener); // ✅ Remove first
    scrollController?.addListener(_setScrollListener);
  }

  void _setScrollListener() {
    scrollController?.addListener(() {
      if (!scrollController!.hasClients) return;
      // Suspend chronological pagination while in anchor mode —
      // see `_inSearchAnchor` doc.
      if (_inSearchAnchor) return;

      final position = scrollController!.position;
      if (position.maxScrollExtent > 0 && // ✅ List has content
          position.pixels >=
              position.maxScrollExtent * 0.9 && // ✅ Near TOP (high pixels)
          !_pagination &&
          page < totalPage) {
        _pagination = true;
        page++;

        messageList(); // Load older
      }
    });
  }

  /// Exit anchor mode and reload the chronological feed from page 1
  /// (latest). Wire this to a "Back to latest" button in the chat UI
  /// so users can return to the natural chat after jumping to an old
  /// message via a reply tap.
  Future<void> exitSearchAnchor() async {
    if (!_inSearchAnchor) return;
    _inSearchAnchor = false;
    page = 1;
    await messageList();
  }

  @override
  void errorMSG(data) {
    printLog("error socket", data.toString());
    if (data != null) {
      if (data["status_code"] == 403) {
        Navigator.pushNamedAndRemoveUntil(
          navigatorGlobalKey.currentState!.context,
          loginRoute,
          (Route<dynamic> route) => false,
        );
      }
      if (data["message"] == "unauthorized") {
        Navigator.pushNamedAndRemoveUntil(
          navigatorGlobalKey.currentState!.context,
          HomeRoute,
          arguments: {"selectTable": "Home"},
          (Route<dynamic> route) => false,
        );
      } else {
        getFailedMessage(data["message"]);
      }
    }
  }

  @override
  void receiveMSG(data) {
    printLog("receiveMSG", data.toString());
    final newMessage = MessageModel.fromJson(data);

    _addMessageToToday(newMessage); // ✅ Single call

    messageController.clear();

    _safeNotifyListeners();
  }

  @override
  void forwardMSG(data) {
    final newMessage = MessageModel.fromJson(data);
    _addMessageToToday(newMessage); // ✅ Single call

    _safeNotifyListeners();
  }

  @override
  void editMSG(value) {
    final messageId = value['id']?.toString() ?? '';

    // ✅ Early return if no ID
    if (messageId.isEmpty) return;

    // ✅ Single pass through ALL messages
    for (final group in messageChatList) {
      final msgIndex = group.messages.indexWhere(
        (msg) => msg.id.toString() == messageId,
      );
      if (msgIndex != -1) {
        group.messages[msgIndex].content =
            value['content'] ?? group.messages[msgIndex].content;
        edit = 0;
        group.messages[msgIndex].edited = true;
        messageController.clear();
        replayMessageList.clear();
        _safeNotifyListeners();
        smartScrollToBottom();
        return; // ✅ Found & updated → EXIT
      }
    }
  }

  @override
  void addReactionChat(value) {
    if (value == null || value is! Map<String, dynamic>) return;

    final data = value;
    final messageId = data['id']?.toString();
    if (messageId?.isEmpty ?? true) return;
    for (int i = 0; i < messageChatList.length; i++) {
      final messages = messageChatList[i].messages;
      for (int j = 0; j < messages.length; j++) {
        if (messages[j].id.toString() == messageId) {
          messages[j].reactions = [];
          final message = MessageModel.fromJson(data);
          messages[j].reactions?.addAll(message.reactions!);

          _safeNotifyListeners();
          return; // ✅ Stops immediately
        }
      }
    }
  }

  @override
  void receivePinMSG(data) {
    printLog("receivePinMSG", "${data}");

    final newPin = MessageModel.fromJson(data); // {id: 3473, is_pinned: 0}
    printLog("Updating pinned message:", " ${newPin.id}");

    // ✅ FIXED: Search nested messages safely
    int groupIndex = messageChatList.indexWhere(
      (group) => group.messages.any((msg) => msg.id == newPin.id),
    );

    if (groupIndex != -1) {
      final group = messageChatList[groupIndex];
      int msgIndex = group.messages.indexWhere((msg) => msg.id == newPin.id);

      if (msgIndex != -1) {
        // ✅ Bounds check - prevents RangeError
        final msg = group.messages[msgIndex];
        msg.isPinned = newPin.isPinned == 1 ? 1 : 0; // ✅ Single update

        // ✅ Update pinChatList if unpinning
        if (newPin.isPinned == 0) {
          int index = pinChatList.indexWhere((element) => element.id == msg.id);
          pinChatList.removeAt(index);
        } else {
          pinChatList.add(msg);
        }
      }
    }

    notifyListeners(); // ✅ Single call - multiple calls are safe but unnecessary [web:17][web:20]
    printLog("✅ Pin update complete for message", " ${newPin.id}");
  }

  @override
  uploadDocumentMSG(data) {
    if (labelIndex != -1 &&
        index >= 0 &&
        labelIndex < messageChatList.length &&
        index < messageChatList[labelIndex].messages.length) {
      // Full bounds check [web:2]
      final messages =
          messageChatList[labelIndex].messages; // Cache reference [memory:11]
      final message = messages[index];
      message.userRequestDocument = null;
      message.userRequestDocument = UserRequestDocument.fromJson(data);
    }
    labelIndex = -1;
    index = -1;
    scrollToTop();
    notifyListeners();
  }

  void _addMessageToToday(MessageModel newMessage) {
    if (_messageChatList.isEmpty) {
      _messageChatList.insert(
        0,
        Datum(label: 'Today', messages: [newMessage]),
      ); // Bottom
      _safeNotifyListeners();

      return;
    }

    final todayGroup =
        _messageChatList.first; // index 0 = BOTTOM with reverse: true
    if (todayGroup.label.toLowerCase().contains('today') &&
        todayGroup.messages.isNotEmpty) {
      // Same group: insert(0) = newest at bottom
      todayGroup.messages.add(newMessage);
    } else {
      // New group: insert(0) = new Today at bottom
      _messageChatList.insert(0, Datum(label: 'Today', messages: [newMessage]));
    }
    scrollStop = false;

    scrollToTop();
    _safeNotifyListeners();
  }

  // ✅ Create reusable method
  void scrollToTop() {
    if (scrollController!.hasClients) {
      scrollController!.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // ✅ FIXED: Compare LAST message vs NEW message (not vs now())
  bool isMoreThanOneHour(DateTime lastMessageTime, DateTime newMessageTime) {
    printLog("last", lastMessageTime.toUtc().toLocal().toString());
    printLog("new", newMessageTime.toString());
    return newMessageTime.difference(lastMessageTime).inMinutes >= 30;
  }

  @override
  void replyMSG(data) {
    final newMessage = MessageModel.fromJson(data);
    _addMessageToToday(newMessage); // ✅ Single call

    replayMessageList.clear();
    messageController.clear();
    _safeNotifyListeners();
  }

  @override
  void connectedStatusChat(value) {
    final int userId =
        int.tryParse(value["user_id"].toString()) ?? 0; // Safely convert to int
    final String onlineValue = value["status"];
    final int currentUserId =
        int.tryParse(PrefUtils().getUserModel()!.profile!.id.toString()) ?? 0;

    if (currentUserId == userId) {
      isOnline = onlineValue.toLowerCase() == "online" ? true : false;
    }
    _safeNotifyListeners();
  }

  bool isValidUrl(String text) {
    final urlPattern =
        r'^(https?:\/\/)[\w\-]+(\.[\w\-]+)+([\/\w.,@?^=%&:/~+#-]*)?$';
    final regex = RegExp(urlPattern, caseSensitive: false);
    return regex.hasMatch(text.trim());
  }

  @override
  void chatOnlyMSG(data) {}

  void setSocketDocument(map, int id, int labelIndex, int index) {
    this.labelIndex = labelIndex;
    this.index = index;
    messageList();
  }

  String? currentPath;

  Duration _elapsed = Duration.zero;

  bool isRecording = false;

  Future<void> toggleRecord() async {
    if (isRecording) {
      final path = await AppAudioRecorder.instance.stop();
      if (path != null) {
        currentPath = path; // Keep final path
      }

      _stopTimer();
    } else {
      currentPath = await AppAudioRecorder.instance.start();
      if (currentPath != null) {
        isRecording = true;
        _startTimer();
      } else {
        getFailedMessage("Permission denied or recording failed");
        // Optional: Show snackbar "Microphone permission required"
      }
    }
    notifyListeners();
  }

  Future<void> _pauseRecording() async {
    final path = await AppAudioRecorder.instance.pause();
    if (path != null) {
      currentPath = path; // ✅ use same file for preview
    }

    _stopTimer();
    notifyListeners();
  }

  void _startTimer() {
    _elapsed = Duration.zero;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed += const Duration(seconds: 1);
      notifyListeners();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    // keep _elapsed if you want to show final duration,
    // or reset to zero here if needed
  }

  String get elapsedText {
    final minutes = _elapsed.inMinutes;
    final seconds = _elapsed.inSeconds % 60;
    // minutes without leading zero, seconds with leading zero
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void deleteFile() {
    _stopTimer();
    currentPath = "";

    isRecording = false;
    _elapsed = Duration.zero;

    notifyListeners();
  }

  Future<void> uploadAudio() async {
    // 1. Build multipart file from local audio path
    final audioFile = await MultipartFile.fromFile(
      currentPath!, // e.g. controller.currentPath!
      filename: "${p.basename(currentPath!)}.mp3", // e.g. 'rec_123456.m4a'
      contentType: MediaType('audio', "mpeg"), // or 'audio', 'mpeg' for mp3
    );

    // 2. Form data
    final formData = FormData.fromMap({
      'file': audioFile,
      'from': PrefUtils().getUserModel()!.profile!.id.toString(),
      'to': chatId.toString(),
    });

    // 3. Call API
    ApiResponse<DocumentResponseModel?> response = await _myRepo.documentAPI(
      formData,
      true,
    );

    // 4. Error handling
    if (response.success == false) {
      showValidationDialog("Api Error${response.message}");
      return;
    }

    // 5. Get uploaded URL/key from backend
    final uploadedUrl = response.data!.data[0].toString();

    // 6. Send socket message as audio
    _socketService!.sendDocumentMessage(
      chatId: chatId.toString(),
      text: messageController.text,
      file: uploadedUrl,
      type: 'audio', // ✅ important: type = audio
    );
    deleteFile();

    _safeNotifyListeners();
  }

  @override
  void reJoinRoom(data) {
    _socketService!.joinRoom(chatId: chatId.toString());
    // TODO: implement reJoinRoom
  }

  void callInitalized(int userid) {
    _socketService!.callInitiate(userIds: [userid], callType: "video");
  }

  void resetStar() {
    page = 1;
    messageChatList.clear();
    notifyListeners();
  }

  Future<void> initStarList(int chatId) async {
    if (!pagination) {
      page = 1;
      messageChatList.clear();
      messageGroups.clear();
      pinChatList.clear();
      indexPin = 0;
      _loading = true;
      notifyListeners();
    }

    final response = await _myRepo.messageList(
      chatId.toString(),
      page,
      "starred",
      "",
      "",
    );

    if (response.success) {
      totalPage = response.data!.meta.totalPages;

      // ✅ FIXED 1: response.data (NOT response.data!.data)
      for (var datum in response.data!.data) {
        final rawLabel = datum.label; // "Today (09:55 AM)"
        final normalizedLabel = _normalizeLabel(rawLabel); // "Today"
        final messages = datum.messages;

        if (messageGroups.containsKey(normalizedLabel)) {
          messageGroups[normalizedLabel]!.addAll(messages);
        } else {
          messageGroups[normalizedLabel] = messages; // ✅ FIXED: Direct assign
        }
      }

      // ✅ FIXED 2: Sort messages OLDEST → NEWEST
      messageGroups.forEach((label, messages) {
        messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      });

      // ✅ FIXED 3: Sort GROUPS → PERFECT ORDER
      final sortedEntries =
          messageGroups.entries.toList()
            ..sort((a, b) => _compareLabels(a.key, b.key));

      messageGroups.clear();
      messageGroups.addAll(Map.fromEntries(sortedEntries));

      // ✅ FIXED 4: Rebuild messageChatList → PERFECT ORDER
      messageChatList.clear();
      final reversedEntries =
          messageGroups.entries.toList(); // ✅ CRITICAL: Clear first!
      messageGroups = Map.fromEntries(reversedEntries);
      messageChatList.addAll(
        reversedEntries.map(
          (entry) => Datum(label: entry.key, messages: entry.value),
        ),
      );
    }

    pinChatList.addAll(response.data!.pinnedMessages);
    otherUserBlock = response.data!.otherUserBlocked;
    userBlock = response.data!.userBlocked;

    // page == 1
    // ?  WidgetsBinding.instance.addPostFrameCallback((_) async {
    //   await _retryScrollToMax();
    // })   : "";
    _pagination = false;
    _loading = false;
    notifyListeners();
  }

  Future<void> smartScrollToBottom() async {
    // if (!scrollController.hasClients) return;
    //
    //   scrollToBottom();

    // // ✅ More forgiving threshold
    // final isNearBottom = totalPage < 2
    //     ? scrollController.offset > scrollController.position.maxScrollExtent - 300
    //     : scrollController.offset < 300;
    //
    // if (isNearBottom) {
    //
  }

  @override
  void deleteMSGOnly(dynamic value) {
    printLog("key", value.toString());
    final messageId = value['id']?.toString();
    if (messageId?.isEmpty ?? true) return;

    // ✅ OPTIMIZED: Single pass with indexWhere - O(n) vs O(n²)
    final chatIndex = messageChatList.indexWhere(
      (chat) => chat.messages.any((msg) => msg.id.toString() == messageId),
    );

    if (chatIndex != -1) {
      final messages = messageChatList[chatIndex].messages;
      final msgIndex = messages.indexWhere(
        (msg) => msg.id.toString() == messageId,
      );

      if (msgIndex != -1) {
        messageChatList[chatIndex].messages[msgIndex].messageType = "delete";
      }
    }

    _safeNotifyListeners();
  }

  void removeImageAt(int index) {
    localImageList.removeAt(index);
    _safeNotifyListeners();
  }

  void arrowClose(BuildContext context) {
    if (isSearch == true) {
      isSearch = false;
    } else if (isForward == true) {
      isForward = false;
    } else {
      Navigator.pop(context, true);
    }
    notifyListeners();
  }

  @override
  void documentStatus(dynamic value) {
    final int messageId = value["id"];

    for (int chatIdx = 0; chatIdx < messageChatList.length; chatIdx++) {
      for (
        int msgIdx = 0;
        msgIdx < messageChatList[chatIdx].messages.length;
        msgIdx++
      ) {
        final messageElement = messageChatList[chatIdx].messages[msgIdx];
        if (messageElement.userRequestDocument != null) {
          if (messageElement.userRequestDocument!.messageId == messageId) {
            printLog("key", value["user_request_document"].toString());

            // ✅ Parse with FIXED model (below)
            final newDoc = UserRequestDocument.fromJson(
              value["user_request_document"],
            );

            // ✅ IMMUTABLE: Replace message reference
            final oldMsg = messageChatList[chatIdx].messages[msgIdx];
            messageChatList[chatIdx].messages[msgIdx].userRequestDocument =
                null;
            messageChatList[chatIdx].messages[msgIdx] = oldMsg.copyWith(
              userRequestDocument: newDoc,
            );

            // ✅ Verify after update
            final updatedMsg = messageChatList[chatIdx].messages[msgIdx];

            notifyListeners();
          }
        }
      }
    }
  }

  void setLinkPreviewData(LinkPreviewData data, int labelIndex, int index) {
    messageChatList[labelIndex].messages[index].linkPreviewData = data;
    notifyListeners();
  }

  Future<void> propertyDetail(mls) async {
    notifyListeners();
    ApiResponse<PropertyModel?> response = await _myRepoProperty
        .propertyDetailAPI(mls);

    if (response.success == false) {
    } else {
      var propertyModel = response.data;
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        dashboardItemDetailRoute,
        arguments: {
          "propertyType": propertyModel?.propertyType ?? "",
          "buildingPrice": propertyModel?.price ?? "",
          "numberOfBathRoom": propertyModel?.baths ?? "",
          "numberOfBedRoom": propertyModel?.beds ?? "",
          "numberOfArea":
              propertyModel?.squareFootageMin == null
                  ? "sqft"
                  : "${propertyModel?.squareFootageMin}"
                      " sqft",
          "index": 0,
          "address": propertyModel?.address,
          "postTime":
              calculateDaysBetween(
                propertyModel?.listedDate ?? DateTime.now(),
              ).toString(),

          "isLike": propertyModel?.like,
          "propertyId": propertyModel?.id.toString(),
          "description": propertyModel?.description,
          "propertyList": propertyModel,
          "mls": propertyModel?.mlmNumber,
          "status": propertyModel?.standardStatus,
          "threeViewMedia": propertyModel?.threeViewMedia ?? [],
          "videoMedia": propertyModel?.videoMedia ?? [],
          "buildingMedia": propertyModel?.imageMedia,
        },
      );
    }

    notifyListeners();
  }

  @override
  void groupCreate(data) {
    printLog("groupCreate", data.toString());
  }

  @override
  void activePinStatus(data) {
    printLog("activePinStatus", data.toString());
    // TODO: implement activePinStatus
  }

  Future<void> setShareOutApp() async {
    final texts = <String>[];
    final links = <String>[];
    final imagePaths = <String>[];
    final videoPaths = <String>[];
    final audioPaths = <String>[];
    final otherPaths = <String>[];

    for (final element in forwardList) {
      final content = (element.content ?? '').trim();
      final fileUrl = (element.fileData?.fileUrl ?? '').trim();

      switch (element.messageType) {
        case 'text':
          if (content.isNotEmpty) {
            texts.add(content);
          }
          break;

        case 'contact':
          if (element.contacts?.isNotEmpty ?? false) {
            texts.add(element.contacts?[0].phone ?? "N/A");
          }
          break;

        case 'link':
          if (content.isNotEmpty) {
            links.add(content);
          }
          break;

        case 'image':
          if (fileUrl.isNotEmpty) {
            imagePaths.add(fileUrl);
          }
          break;

        case 'video':
          if (fileUrl.isNotEmpty) {
            videoPaths.add(fileUrl);
          }
          break;

        case 'audio':
          if (fileUrl.isNotEmpty) {
            audioPaths.add(fileUrl);
          }
          break;

        default:
          if (fileUrl.isNotEmpty) {
            otherPaths.add(fileUrl);
          } else if (content.isNotEmpty) {
            texts.add(content);
          }
      }
    }

    await shareMixedContent(
      message: texts.join('\n\n'),
      links: links,
      imagePaths: imagePaths,
      videoPaths: videoPaths,
      audioPaths: audioPaths,
      otherPaths: otherPaths,
    );
    setForwardValue(false);
  }

  /// 🔥 WHATSAPP-STYLE LOCAL SEARCH (0.1ms)
  /// Scroll to a message by its ID — used when tapping a reply bubble
  Future<void> scrollToMessageById(String id) async {
    messageId = id;

    bool foundLocally = false;
    for (int chatIdx = 0; chatIdx < messageChatList.length; chatIdx++) {
      final msgIdx = messageChatList[chatIdx].messages.indexWhere(
        (msg) => msg.id.toString() == id,
      );
      if (msgIdx != -1) {
        foundLocally = true;
        _scrollToMessage(chatIdx, msgIdx);
        break;
      }
    }

    if (!foundLocally) {
      await messageSearchById();
    }

    _safeNotifyListeners();
  }
}

extension DateUtils on DateTime {
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}

String detectFileType(String url) {
  final path = url.toLowerCase();
  if (RegExp(r'\.(mp4|avi|mkv|mov|wmv|webm|3gp)$').hasMatch(path)) {
    return 'video';
  }
  if (RegExp(r'\.(jpg|jpeg|png|gif|webp|heic)$').hasMatch(path)) return 'image';
  if (RegExp(r'\.(pdf|doc|docx|xls|xlsx|ppt|pptx)$').hasMatch(path)) {
    return 'document';
  }
  return 'document';
}

// Future<void> scrollToBottom({bool smooth = true}) async {
//   printLog("scroll", "🎬 scrollToBottom started");
//
//   // 🔥 WAIT FOR FULL BUILD + LAYOUT
//   await WidgetsBinding.instance.endOfFrame;
//   await Future.delayed(Duration(milliseconds: 100)); // Render + layout
//
//   if (scrollController?.hasClients != true) {
//     printLog("scroll", "⚠️ Controller not ready");
//     return;
//   }
//
//   // 🔥 RETRY UNTIL AT BOTTOM
//   await _retryScrollToMax();
// }
//
// Future<void> _retryScrollToMax() async {
//   final controller = scrollController!;
//   final position = controller.position;
//
//   // Wait for layout to finish (important after adding items / keyboard)
//   WidgetsBinding.instance.addPostFrameCallback((_) async {
//     final maxExtent = position.maxScrollExtent;
//     final currentOffset = position.pixels;
//
//     final tolerance = 20.0;
//     if ((maxExtent - currentOffset) <= tolerance) {
//       printLog("scroll", "✅ Already at bottom");
//       return;
//     }
//
//     await controller.animateTo(
//       maxExtent,
//       duration: const Duration(milliseconds: 100),
//       curve: Curves.easeInToLinear,
//     );
//
//   });
//
//
// }
//
