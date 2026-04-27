import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';


import '../../Model/ChatModel/message_response_model.dart';
import '../../NetworkingScreen/generic_response.dart';
import '../../RepositoryApi/chat_api_provider.dart';

class StarController extends ChangeNotifier {
  final _myRepo = ChatProviderAPI();
  final List<Datum> _messageList = [];
  int chatId;
  int page = 1;
  Map<String, List<MessageModel>> messageGroups = {};

  List<Datum> get messageList => _messageList;

  StarController(this.chatId) {
    _messageList.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initStarList(chatId);
    });
  }

  Future<void> initStarList(int chatId) async {
    page = 1;
    _messageList.clear();

    notifyListeners();
    ApiResponse<MessageResponseModel?> response = await _myRepo.messageList(
      chatId.toString(),
      page,
      "starred",
      "",
      ""
    );

    if (response.success) {
      // ✅ FIXED 1: response.data (NOT response.data!.data)
      for (var datum in response.data!.data) {
        final rawLabel = datum.label; // "Today (09:55 AM)"
        final normalizedLabel = _normalizeLabel(rawLabel); // "Today"
        final messages = datum.messages;

        print('Raw: "$rawLabel" → Normalized: "$normalizedLabel"');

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
      _messageList.clear();
      final reversedEntries =
          messageGroups.entries
              .toList()
              .reversed
              .toList(); // ✅ CRITICAL: Clear first!
      messageGroups = Map.fromEntries(reversedEntries);
      _messageList.addAll(
        reversedEntries.map(
          (entry) => Datum(label: entry.key, messages: entry.value),
        ),
      );

      print('✅ FINAL ORDER: ${_messageList.map((d) => d.label).toList()}');
    }
    page == 1
        ? WidgetsBinding.instance.addPostFrameCallback((_) {
          smartScrollToBottom();
        })
        : "";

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

  void smartScrollToBottom() {
    // if (!scrollController.hasClients) return;

    // // ✅ More forgiving threshold
    // final isNearBottom = totalPage < 2
    //     ? scrollController.offset > scrollController.position.maxScrollExtent - 300
    //     : scrollController.offset < 300;
    //
    // if (isNearBottom) {
    //
  }
}
