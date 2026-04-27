// // import 'dart:async';
// //
// // import 'package:flutter/material.dart';
// // import 'package:socket_io_client/socket_io_client.dart' as IO;
// // import '../NetworkingScreen/api_route.dart';
// //
// // class SocketService with ChangeNotifier, WidgetsBindingObserver {
// //   late IO.Socket _socket;
// //
// //   final _receiveMessageController =
// //       StreamController<Map<String, dynamic>>.broadcast();
// //
// //   Stream<Map<String, dynamic>> get onReceiveMessage =>
// //       _receiveMessageController.stream;
// //
// //   SocketService() {
// //     WidgetsBinding.instance.addObserver(this);
// //     _initConfig();
// //   }
// //
// //   void _initConfig() {
// //     _socket = IO.io(
// //       ApiConstants.socketUrl,
// //       IO.OptionBuilder()
// //           .setTransports(['websocket'])
// //           .enableReconnection()
// //           .setReconnectionDelay(500)
// //           .setReconnectionAttempts(5)
// //           .build(),
// //     );
// //
// //     _socket.onConnect((_) {
// //       notifyListeners();
// //       '✅ Connected to socket server');
// //     });
// //
// //     _socket.onDisconnect((_) {
// //       notifyListeners();
// //       '⚠️ Disconnected from socket server');
// //     });
// //
// //     _socket.on('receive_message', (data) {
// //       '📥 receive_message: $data');
// //       if (data is Map<String, dynamic>) {
// //         _receiveMessageController.add(data);
// //       } else if (data is Map) {
// //         _receiveMessageController.add(Map<String, dynamic>.from(data));
// //       }
// //     });
// //   }
// //
// //   // Status
// //   bool get isConnected => _socket.connected;
// //
// //   // Join Room
// //   void joinRoom({required String from, required String to}) {
// //     "Join Room");
// //     _emitEvent('join_room', {'from': from, 'to': to});
// //   }
// //
// //   // Leave Room
// //   void leaveRoom({required String from, required String to}) {
// //     _emitEvent('leave_room', {'from': from, 'to': to});
// //   }
// //
// //   // Send Message
// //   void sendMessage({
// //     required String from,
// //     required String to,
// //     required String content,
// //     String type = 'text',
// //   }) {
// //     _emitEvent('send_message', {
// //       'from': from,
// //       'to': to,
// //       'content': content,
// //       'type': type,
// //     });
// //   }
// //
// //   // Send Message
// //   void sendDocumentMessage({
// //     required String from,
// //     required String to,
// //     required String file,
// //     String type = 'image',
// //   }) {
// //     _emitEvent('send_message', {
// //       'from': from,
// //       'to': to,
// //       'content': "",
// //       'type': type,
// //       'file': file,
// //     });
// //   }
// //
// //   void _emitEvent(String event, Map<String, dynamic> data) {
// //     if (_socket.connected) {
// //       _socket.emit(event, data);
// //       '📤 Emitted $event: $data');
// //     } else {
// //       '⚠️ Cannot emit $event - socket not connected');
// //     }
// //   }
// //
// //   // Socket control
// //   void connect() {
// //     if (!_socket.connected) {
// //       _socket.connect();
// //     }
// //   }
// //
// //   void disconnect() {
// //     _socket.disconnect();
// //   }
// //
// //   // App lifecycle
// //   @override
// //   void didChangeAppLifecycleState(AppLifecycleState state) {
// //     if (state == AppLifecycleState.resumed) {
// //       '🔄 App resumed: reconnecting socket');
// //       connect();
// //     }
// //     // else if (state == AppLifecycleState.inactive) {
// //     //   '⏸ App paused: disconnecting socket');
// //     //   disconnect();
// //     // }
// //   }
// //
// //   @override
// //   void dispose() {
// //     WidgetsBinding.instance.removeObserver(this);
// //     _socket.dispose();
// //     _receiveMessageController.close();
// //     super.dispose();
// //   }
// // }
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:idx_client/AppUtils/app_export_file.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;
// import '../Listeners/chat_listeners.dart';
// import '../NetworkingScreen/api_route.dart';
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;
// import '../NetworkingScreen/api_route.dart';
//
// class SocketService with ChangeNotifier, WidgetsBindingObserver {
//   late IO.Socket _socket;
//
//   ChatListeners? _chatListeners;
//   final _receiveMessageController =
//       StreamController<Map<String, dynamic>>.broadcast();
//
//   Stream<Map<String, dynamic>> get onReceiveMessage =>
//       _receiveMessageController.stream;
//
//   final _pinMessageController =
//       StreamController<Map<String, dynamic>>.broadcast();
//
//   Stream<Map<String, dynamic>> get onPinMessage => _pinMessageController.stream;
//   final _replayMessageController =
//       StreamController<Map<String, dynamic>>.broadcast();
//
//   Stream<Map<String, dynamic>> get replayMessage =>
//       _replayMessageController.stream;
//   final _editMessageController =
//       StreamController<Map<String, dynamic>>.broadcast();
//
//   Stream<Map<String, dynamic>> get editMessage => _editMessageController.stream;
//
//   final _forwardMessageController =
//       StreamController<Map<String, dynamic>>.broadcast();
//
//   Stream<Map<String, dynamic>> get forwardMessage =>
//       _forwardMessageController.stream;
//
//   final _statusMessageController =
//       StreamController<Map<String, dynamic>>.broadcast();
//
//   Stream<Map<String, dynamic>> get statusMessage =>
//       _statusMessageController.stream;
//
//   final _groupCreateController =
//       StreamController<Map<String, dynamic>>.broadcast();
//
//   Stream<Map<String, dynamic>> get onGroupCreate =>
//       _groupCreateController.stream;
//
//   SocketService() {
//     WidgetsBinding.instance.addObserver(this);
//     _initializeSocket();
//   }
//
//   Future<void> _initializeSocket() async {
//     String? authToken = PrefUtils().getUserModel()?.token;
//     printLog("authauthauthauth", authToken.toString());
//     _socket = IO.io(
//       ApiConstants.socketUrl,
//       IO.OptionBuilder()
//           .setTransports([
//             'websocket',
//             'polling',
//           ]) // supports websocket and polling fallback
//           .enableReconnection()
//           .setReconnectionDelay(500)
//           .setReconnectionAttempts(5)
//           .setExtraHeaders({'auth': '$authToken', 'x-company-id': 1})
//           .build(),
//     );
//
//     _registerSocketListeners();
//   }
//
//   void _registerSocketListeners() {
//     _socket.onConnect((_) => _onConnect());
//     _socket.onConnectError((data) => 'Connection error: $data'));
//
//     _socket.on('message:receive', (data) {
//       if (_chatListeners != null) _chatListeners!.receiveMSG(data);
//     });
//     _socket.on('message:reaction_added', (data) {
//       if (_chatListeners != null) _chatListeners!.addReactionChat(data);
//     });
//     _socket.on('message:pinned', (data) {
//       if (_chatListeners != null) _chatListeners!.receivePinMSG(data);
//     });
//     _socket.on('message:pin', (data) {
//       if (_chatListeners != null) _chatListeners!.receivePinMSG(data);
//     });
//     _socket.on('message:unpin', (data) {
//       if (_chatListeners != null) _chatListeners!.receivePinMSG(data);
//     });
//     _socket.on('message:reply', (data) {
//       if (_chatListeners != null) _chatListeners!.replyMSG(data);
//     });
//     _socket.on('message:edit', (data) {
//       if (_chatListeners != null) _chatListeners!.editMSG(data);
//     });
//
//     _socket.on('chat:new_message', (data) {
//       if (_chatListeners != null) _chatListeners!.forwardMSG(data);
//     });
//
//     _socket.on('presence:status', (data) {
//       if (_chatListeners != null) _chatListeners!.connectedStatusChat(data);
//     });
//     _socket.on('error', (data) {
//       if (_chatListeners != null) _chatListeners!.errorMSG(data);
//     });
//     _socket.onError((err) {
//       if (_chatListeners != null) _chatListeners!.errorMSG(err);
//     });
//     _socket.on('document:upload', (data) {
//       if (_chatListeners != null) _chatListeners!.uploadDocumentMSG(data);
//     });
//
//     // _socket.on('chat:new_message', _handleForwardMessage);
//     // _socket.on("group:create", _handleCreateGroupMessage);
//     // _socket.on('message:reply', _handleReplayMessage);
//     // _socket.on('message:edit', _handleEditMessage);
//     // _socket.on('presence:status', _handlePresenceStatusMessage);
//
//     _socket.onError((err) => 'Socket error: $err'));
//     _socket.onReconnectAttempt(
//       (attempt) => 'Reconnect attempt $attempt'),
//     );
//
//     _socket.on('chat:receive', (data) {
//       if (_chatListeners != null) _chatListeners!.chatOnlyMSG(data);
//     });
//   }
//
//   void _onConnect() {
//     debug'✅ Socket connected');
//     notifyListeners();
//   }
//
//   void enableChatListener(ChatListeners _chatListeners) {
//     this._chatListeners = _chatListeners;
//   }
//
//   void onDisconnect() {
//     _socket.onDisconnect((_) => onDisconnect());
//     debug'⚠️ Socket disconnected${_socket.disconnected}');
//     notifyListeners();
//   }
//
//   void _handleReceiveMessage(dynamic data) {
//     debug'📥 Received message: $data');
//     if (data is Map<String, dynamic>) {
//       _receiveMessageController.add(data);
//     } else if (data is Map) {
//       _receiveMessageController.add(Map<String, dynamic>.from(data));
//     }
//   }
//
//   void _handlePinnedMessage(dynamic data) {
//     debug'📥 Received message: $data');
//     if (data is Map<String, dynamic>) {
//       _pinMessageController.add(data);
//     } else if (data is Map) {
//       debug'📥 Received message: $data');
//       _pinMessageController.add(Map<String, dynamic>.from(data));
//     }
//   }
//
//   void _handleCreateGroupMessage(dynamic data) {
//     debugPrint('📥 CreateGroupMessage Received message: $data');
//     if (data is Map<String, dynamic>) {
//       _groupCreateController.add(data);
//     } else if (data is Map) {
//       _groupCreateController.add(Map<String, dynamic>.from(data));
//     }
//   }
//
//   void _handleReplayMessage(dynamic data) {
//     debugPrint('📥 Received message: $data');
//     if (data is Map<String, dynamic>) {
//       _replayMessageController.add(data);
//     } else if (data is Map) {
//       _replayMessageController.add(Map<String, dynamic>.from(data));
//     }
//   }
//
//   void _handleEditMessage(dynamic data) {
//     debugPrint('📥 Received message: $data');
//     if (data is Map<String, dynamic>) {
//       _editMessageController.add(data);
//     } else if (data is Map) {
//       _editMessageController.add(Map<String, dynamic>.from(data));
//     }
//   }
//
//   void _handleForwardMessage(dynamic data) {
//     debugPrint('📥 Received message: $data');
//     if (data is Map<String, dynamic>) {
//       _forwardMessageController.add(data);
//     } else if (data is Map) {
//       _forwardMessageController.add(Map<String, dynamic>.from(data));
//     }
//   }
//
//   void _handlePresenceStatusMessage(dynamic data) {
//     debugPrint('📥 Received message: $data');
//     if (data is Map<String, dynamic>) {
//       _statusMessageController.add(data);
//     } else if (data is Map) {
//       _statusMessageController.add(Map<String, dynamic>.from(data));
//     }
//   }
//
//   void _emitEvent(String event, Map<String, dynamic> data) {
//     if (_socket.connected) {
//       _socket.emit(event, data);
//       debugPrint('📤 Emitted $event: $data');
//     } else {
//       debugPrint('⚠️ Emit failed ($event): Socket not connected');
//     }
//   }
//
//   bool get isConnected => _socket.connected;
//
//   void connect() {
//     if (!_socket.connected) _socket.connect();
//   }
//
//   void disconnect() {
//     _socket.disconnect();
//   }
//
//   /// Executes the provided [action] when the socket is connected.
//   /// If already connected, runs immediately.
//   /// Otherwise, waits for connection, runs once, then removes listener.
//   void runWhenConnected(Function action) {
//     if (isConnected) {
//       action();
//     } else {
//       void onConnectHandler(_) {
//         action();
//         _socket.off(
//           'connect',
//           onConnectHandler,
//         ); // Remove listener after running
//       }
//
//       _socket.on('connect', onConnectHandler);
//       connect(); // Ensure socket is connecting
//     }
//   }
//
//   /// Join Room:-
//   void joinRoom({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:join', {'chat_id': chatId});
//     });
//   }
//
//   /// Create Group Room:-
//   void createGroupRoom({
//     required List<String> memberId,
//     required String groupName,
//   }) {
//     runWhenConnected(() {
//       _emitEvent('group:create', {
//         'group_name': groupName,
//         "member_ids": memberId,
//       });
//     });
//   }
//
//   /// Add Member Room:-
//   void addMemberRoom({required String memberId, required String groupId}) {
//     runWhenConnected(() {
//       _emitEvent('group:add_member', {
//         'group_id': groupId,
//         "member_id": memberId,
//       });
//     });
//   }
//
//   /// Remove Member Room:-
//   void removeMemberRoom({required String memberId, required String groupId}) {
//     runWhenConnected(() {
//       _emitEvent('group:remove_member', {
//         'group_id': groupId,
//         "member_id": memberId,
//       });
//     });
//   }
//
//   /// Remove Member Room:-
//   void addIconGroupRoom({required String groupId, required String iconId}) {
//     runWhenConnected(() {
//       _emitEvent('group:add_icon', {'group_id': groupId, "icon_id": iconId});
//     });
//   }
//
//   /// Remove Member Room:-
//   void removeIconGroupRoom({required String groupId}) {
//     runWhenConnected(() {
//       _emitEvent('group:remove_icon', {'group_id': groupId});
//     });
//   }
//
//   /// Remove Member Room:-
//   void leaveGroupRoom({required String groupId}) {
//     runWhenConnected(() {
//       _emitEvent('group:leave', {'group_id': groupId});
//     });
//   }
//
//   void messageForwardRoom({
//     required String chatId,
//     required List<String> fromMessageId,
//     required List<String> chatIdTo,
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:forward', {
//         'chat_id': chatId,
//         "from_message_ids": fromMessageId,
//         "to_chat_ids": chatIdTo,
//       });
//     });
//   }
//
//   /// Delete Chat:-
//   void singleDeleteChat({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:delete', {
//         'chat_id': chatId,
//         "message_id": messageId,
//       });
//     });
//   }
//
//   /// Delete EveryOne Chat:-
//   void deleteEveryoneChat({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:delete_everyone', {
//         'chat_id': chatId,
//         "message_id": messageId,
//       });
//     });
//   }
//
//   /// Save Contact Number Chat:-
//   void shareContactNumber({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:delete_everyone', {
//         'chat_id': chatId,
//         "message_id": messageId,
//       });
//     });
//   }
//
//   /// Mute  Chat:-
//   void muteChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:mute', {'chat_id': chatId});
//     });
//   }
//
//   /// chat
//   void blockChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:block', {'chat_id': chatId});
//     });
//   }
//
//   void archiveChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:archive', {'chat_id': chatId});
//     });
//   }
//
//   /// Leave Room:-
//   void leaveRoom({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:leave', {'chat_id': chatId});
//     });
//   }
//
//   /// Offline/Online Room:-
//   void offLineOnlineRoom({required List<String> chatId}) {
//     runWhenConnected(() {
//       _emitEvent('presence:subscribe', {'user_ids': chatId});
//     });
//   }
//
//   void chatDeleteRoom({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:delete', {'chat_id': chatId});
//     });
//   }
//
//   ///Unpin Message
//   void unPinMessage({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:unpin', {'chat_id': chatId, "message_id": messageId});
//     });
//   }
//
//   /// star Message
//   ///Unpin Message
//   void starMessage({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:star', {'chat_id': chatId, "message_id": messageId});
//     });
//   }
//
//   void starChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:star', {'chat_id': chatId});
//     });
//   }
//
//   void pinChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:pin', {'chat_id': chatId});
//     });
//   }
//
//   void unStarMessage({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:unstar', {
//         'chat_id': chatId,
//         "message_id": messageId,
//       });
//     });
//   }
//
//   void reactMessage({
//     required String chatId,
//     required String messageId,
//     required String reaction,
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:react', {
//         'chat_id': chatId,
//         "message_id": messageId,
//         "reaction_type": reaction,
//       });
//     });
//   }
//
//   void pinMessage({
//     required String chatId,
//     required String messageId,
//     required String duration,
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:pin', {
//         'chat_id': chatId,
//         "message_id": messageId,
//         "duration": "${duration}h",
//         "timezone": "",
//       });
//     });
//   }
//
//   /// Send Message:-
//   void sendMessageEdit({
//     required String messageId,
//     required String content,
//     required String chatId,
//     String type = 'text',
//   }) {
//     runWhenConnected(() {
//       _emitEvent('chat:edit', {
//         "message_id": messageId, // required
//         'new_content': content,
//         'message_type': type,
//         'file_id': null,
//         "chat_id": chatId,
//       });
//     });
//   }
//
//   /// Send Message:-
//   void sendMessageReplay({
//     required String messageId,
//     required String content,
//     required String chatId,
//
//     String type = 'text',
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:reply', {
//         "chat_id": chatId,
//         "reply_to_message_id": messageId,
//         'content': content,
//         'message_type': type,
//         'file_id': null,
//       });
//     });
//   }
//
//   /// Send Message:-
//   void sendMessage({
//     required String chatId,
//     required String userId,
//     required String chatGroupId,
//     required String content,
//     String type = 'text',
//   }) {
//     printLog(
//       'message:send',
//       {
//         'chat_id': chatId,
//         // 'to_user_id': userId,
//         'chat_group_id': chatGroupId == "0" ? null : chatGroupId,
//         'content': content,
//         'message_type': type,
//         'file_id': null,
//       }.toString(),
//     );
//     runWhenConnected(() {
//       _emitEvent('message:send', {
//         'chat_id': chatId,
//         'to_user_id': userId,
//         'chat_group_id': chatGroupId == "" ? null : chatGroupId,
//         'content': content,
//         'message_type': type,
//         'file_id': null,
//       });
//     });
//   }
//
//   /// document:upload Message:-
//   void sendUploadMessage({
//     required String chatId,
//     required String itemId,
//     required String messageId,
//     required String fileId,
//     String type = 'text',
//   }) {
//     runWhenConnected(() {
//       _emitEvent('document:upload', {
//         "chat_id": chatId,
//         "item_id": itemId.toLowerCase(),
//         "file_id": fileId.toString(),
//         "message_id": messageId,
//       });
//     });
//   }
//
//   void sendDocumentMessage({
//     required String chatId,
//     required String file,
//     String type = 'image',
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:send', {
//         "chat_id": chatId,
//         'file_id': file,
//         'message_type': type,
//         'content': '',
//       });
//     });
//   }
//
//   void sendContactMessage({
//     required String chatId,
//
//     required Map<String, dynamic> map,
//     String type = 'contact',
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:send', {
//         "chat_id": chatId,
//         'message_type': type,
//         "contacts": [map],
//         //   [{
//         //     "contact_id":1,
//         //
//         //   "name":"test",
//         //     "phone":"1234567890",
//         //     "email":""
//         // }],
//       });
//     });
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       debugPrint('🔄 App resumed: reconnecting socket');
//       if (!isConnected) {
//         connect();
//       }
//     } else if (state == AppLifecycleState.paused ||
//         state == AppLifecycleState.detached) {
//       disconnect();
//     }
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     onDisconnect();
//     _socket.dispose();
//     _receiveMessageController.close();
//     super.dispose();
//   }
// }
//
// // class SocketService with ChangeNotifier, WidgetsBindingObserver {
// //   late IO.Socket _socket;
// //   final _receiveMessageController =
// //       StreamController<Map<String, dynamic>>.broadcast();
// //
// //   Stream<Map<String, dynamic>> get onReceiveMessage =>
// //       _receiveMessageController.stream;
// //
// //   SocketService() {
// //     WidgetsBinding.instance.addObserver(this);
// //     _initializeSocket();
// //   }
// //
// //   /// Initializes socket configuration and listeners
// //   Future<void> _initializeSocket() async {
// //     String? authToken = PrefUtils().getUserModel()!.token;
// //     _socket = IO.io(
// //       ApiConstants.socketUrl,
// //       IO.OptionBuilder()
// //           .setTransports(['websocket','polling']) // for Flutter or Dart VM
// //           .enableReconnection()
// //           .setReconnectionDelay(500)
// //           .setReconnectionAttempts(5)
// //           .setExtraHeaders({
// //             'auth':'$authToken',
// //             'x-company-id':1,
// //           }) // Add headers here
// //           .build(),
// //     );
// //     print(authToken);
// //     print(_socket.flags);
// //     _registerSocketListeners();
// //   }
// //
// //   /// Registers socket event listeners
// //   void _registerSocketListeners() {
// //     _socket.onConnect((_) => _onConnect());
// //     _socket.onConnectError((data) {
// //       print('Connection error: $data');
// //     });
// //     _socket.onDisconnect((_) => _onDisconnect());
// //     _socket.on('message:receive', _handleReceiveMessage);
// //   }
// //
// //   void _onConnect() {
// //     debugPrint('✅ Socket connected');
// //     notifyListeners();
// //   }
// //
// //   void _onDisconnect() {
// //     debugPrint('⚠️ Socket disconnected');
// //     notifyListeners();
// //   }
// //
// //   void _handleReceiveMessage(dynamic data) {
// //     debugPrint('📥 Received message: $data');
// //     if (data is Map<String, dynamic>) {
// //       _receiveMessageController.add(data);
// //     } else if (data is Map) {
// //       _receiveMessageController.add(Map<String, dynamic>.from(data));
// //     }
// //   }
// //
// //   /// Emits an event with data to the server
// //   void _emitEvent(String event, Map<String, dynamic> data) {
// //     if (_socket.connected) {
// //       _socket.emit(event, data);
// //       debugPrint('📤 Emitted $event: $data');
// //     } else {
// //       debugPrint('⚠️ Emit failed ($event): Socket not connected');
// //     }
// //   }
// //
// //   // ===== Public Actions ===== //
// //
// //   bool get isConnected => _socket.connected;
// //
// //   void connect() {
// //     if (!_socket.connected) {
// //       _socket.connect();
// //     }
// //   }
// //
// //   void disconnect() {
// //     _socket.disconnect();
// //   }
// //   void runWhenConnected(Function action) {
// //     if (isConnected) {
// //       action();
// //     } else {
// //       void onConnectHandler(_) {
// //         action();
// //         _socket.disconnect(); // Remove listener after running
// //       }
// //       _socket.onConnect(onConnectHandler);
// //       connect(); // Start connection if not already connecting
// //     }
// //   }
// //   void joinRoom({required String from}) {
// //     runWhenConnected(() {
// //       _emitEvent('chat:join', {'chat_id': from});
// //     });
// //
// //   }
// //
// //   void leaveRoom({required String from}) {
// //     _emitEvent('chat:leave', {'from': from});
// //   }
// //
// //   void sendMessage({
// //     required String chatId,
// //     required String userID,
// //     required String chatGroupId,
// //     required String content,
// //     String type = 'text',
// //   }) {
// //     runWhenConnected(() {
// //       _emitEvent('message:send', {
// //         "chat_id":chatId,
// //         "to_user_id":userID,
// //         "chat_group_id":chatGroupId==""?null:chatGroupId,
// //         "content":content,
// //         "message_type":"text", //'text'|'image'|'video'|'file'|'audio',
// //         "file_id":null
// //       });
// //     });
// //
// //   }
// //
// //   void sendDocumentMessage({
// //     required String from,
// //     required String to,
// //     required String file,
// //     String type = 'image',
// //   }) {
// //     _emitEvent('message:send', {
// //       'from': from,
// //       'to': to,
// //       'file': file,
// //       'type': type,
// //       'content': '',
// //     });
// //   }
// //
// //   // ===== App Lifecycle ===== //
// //
// //   @override
// //   didChangeAppLifecycleState(AppLifecycleState state) {
// //     if (state == AppLifecycleState.resumed) {
// //       print('🔄 App resumed: reconnecting socket');
// //       connect();
// //     }
// //     // else if (state == AppLifecycleState.inactive) {
// //     //   print('⏸ App paused: disconnecting socket');
// //     //   disconnect();
// //     // }
// //   }
// //
// //   // ===== Cleanup ===== //
// //
// //   @override
// //   void dispose() {
// //     WidgetsBinding.instance.removeObserver(this);
// //     _socket.dispose();
// //     _receiveMessageController.close();
// //     super.dispose();
// //   }
// // }
// ///jsiu30ire8e4023840
// import 'dart:async';
// import 'package:flutter/material.dart';
// import '../../AppUtils/app_export_file.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;
// import '../Listeners/chat_listeners.dart';
// import '../NetworkingScreen/api_route.dart';
//
// class SocketService with ChangeNotifier, WidgetsBindingObserver {
//   IO.Socket? _socket; // nullable, recreated per user
//
//   ChatListeners? _chatListeners;
//
//   SocketService() {
//     WidgetsBinding.instance.addObserver(this);
//     reInitializeWithCurrentUser()
//
//   }
//
//   // ===== INIT / RE-INIT WITH CURRENT TOKEN =====
//   Future<void> reInitializeWithCurrentUser() async {
//     final token = PrefUtils().getUserModel()?.token ?? '';
//     _socket?.disconnect();
//     _socket?.dispose();
//     _socket = null;
//
//     _socket = IO.io(
//       ApiConstants.socketUrl,
//       IO.OptionBuilder()
//           .disableAutoConnect()
//           .enableReconnection()
//           .enableForceNew() // do not reuse old conn [web:17][web:66]
//           .setTransports(['websocket', 'polling'])
//           .setExtraHeaders({'auth': token, 'x-company-id': 1})
//           .build(),
//     );
//
//     _registerSocketListeners();
//     // _socket!.connect();
//     // if(!_socket!.connected)
//     //   {
//     //     final authToken = PrefUtils().getUserModel()?.token ?? '';
//     //     printLog(
//     //       '🔄 Reinitializing socket with token',
//     //       authToken.isNotEmpty ? '${authToken.substring(0, 20)}...' : 'empty',
//     //     );
//     //
//     //     // ✅ Critical: Full cleanup
//     //     await Future.microtask(() {}); // Ensure async safety
//     //     _socket?.disconnect();
//     //     _socket?.dispose();
//     //     _socket = null;
//     //
//     //     // ✅ Create with forceNew + disableAutoConnect
//     //     _socket = IO.io(
//     //       ApiConstants.socketUrl,
//     //       IO.OptionBuilder()
//     //           .setTransports(['websocket', 'polling'])
//     //           .enableReconnection()
//     //           .setAuth({'token': PrefUtils().getUserModel()?.token ?? ''})
//     //           .setExtraHeaders({
//     //         'auth': authToken,
//     //         'x-company-id': 1,
//     //       })
//     //           .build(),
//     //       //     .disableAutoConnect()  // ✅ Manual control
//     //       //     .enableForceNew()  // ✅ Force new connection (critical for token refresh) [web:1][web:24]
//     //       //     .enableReconnection()
//     //       //     .setTransports(['websocket', 'polling']) // ✅ Both transports for header support [web:6]
//     //       //     .setReconnectionDelay(1000)
//     //       //     .setReconnectionAttempts(5)
//     //       //     .setExtraHeaders({
//     //       //   'auth': authToken,
//     //       //   'x-company-id': 1,
//     //       // })
//     //       //     .build(),
//     //     );
//     //
//     //     _registerSocketListeners();
//     //     _socket!.connect();
//     //   }
//     // else
//     //   {
//     //     _registerSocketListeners();
//     //   }
//   }
//
//   // ===== LISTENERS =====
//   void _registerSocketListeners() {
//     final s = _socket;
//     if (s == null) return;
//
//     s.off("message");
//     // s.onConnect((_) {
//     //   debugPrint('✅ Socket connected');
//     //   notifyListeners();
//     // });
//
//     // _socket?.onDisconnect((reason) {
//     //   debugPrint('⚠️ Client disconnect: $reason');
//     // });
//
//     s.onConnectError((data) => debugPrint('Connection error: $data'));
//     s.onError((err) => _chatListeners?.errorMSG(err));
//     s.on('error', (data) => _chatListeners?.errorMSG(data));
//     ;
//     s.onReconnectAttempt((attempt) => debugPrint('Reconnect attempt $attempt'));
//
//     s.on('message:receive', (data) => _chatListeners?.receiveMSG(data));
//     s.on(
//       'message:reaction_added',
//       (data) => _chatListeners?.addReactionChat(data),
//     );
//     s.on('message:pinned', (data) => _chatListeners?.receivePinMSG(data));
//     s.on('message:pin', (data) => _chatListeners?.receivePinMSG(data));
//     s.onReconnect((attempt) {                                            // SUCCESS
//       _chatListeners?.reJoinRoom("Join");
//     });
//     s.on('message:unpin', (data) => _chatListeners?.receivePinMSG(data));
//     s.on('message:reply', (data) => _chatListeners?.replyMSG(data));
//     s.on('message:edit', (data) => _chatListeners?.editMSG(data));
//     s.on('chat:new_message', (data) => _chatListeners?.forwardMSG(data));
//     s.on(
//       'presence:status',
//       (data) => _chatListeners?.connectedStatusChat(data),
//     );
//     s.on('document:upload', (data) => _chatListeners?.uploadDocumentMSG(data));
//     s.on('chat:receive', (data) => _chatListeners?.chatOnlyMSG(data));
//   }
//
//   // ===== EXTERNAL HOOK =====
//   void enableChatListener(ChatListeners listener) {
//     _chatListeners = listener;
//   }
//
//   // ===== EMIT / UTIL =====
//   bool get isConnected => _socket?.connected ?? false;
//
//   void _emitEvent(String event, Map<String, dynamic> data) {
//     final s = _socket;
//     if (s != null && s.connected) {
//       s.emit(event, data);
//       debugPrint('📤 Emitted $event: $data');
//     } else {
//       debugPrint('⚠️ Emit failed ($event): Socket not connected');
//     }
//   }
//
//   void connect() {
//     final s = _socket;
//     if (s != null && !s.connected) {
//       s.connect();
//     }
//   }
//
//   void disconnect() {
//     _socket?.disconnect();
//   }
//
//   void runWhenConnected(Function action) {
//     final s = _socket;
//
//     if (s == null) {
//       // create + connect first time
//       connect(); // your method that creates _socket and sets listeners
//       _waitForConnectThenRun(action);
//       return;
//     }
//
//     // Use the real socket.connected flag
//     printLog("socket Connected check", s.connected.toString());
//
//     if (s.connected) {
//       // already connected → just run
//       action();
//     } else {
//       // not connected → connect and wait
//       _waitForConnectThenRun(action);
//       s.connect(); // only call connect() here
//     }
//   }
//
//   void _waitForConnectThenRun(Function action) {
//     final s = _socket;
//     if (s == null) return;
//
//     void onConnectHandler(_) {
//       action();
//       s.off('connect', onConnectHandler); // one-shot listener
//     }
//
//     s.off('connect', onConnectHandler); // safety: remove if already set
//     s.on('connect', onConnectHandler);
//   }
//
//
//   // ===== EMIT API (EXAMPLES) =====
//   void joinRoom({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:join', {'chat_id': chatId});
//     });
//   }
//
//   // Leave Room
//   void leaveRoom({required String chatId}) {
//     _emitEvent('chat:leave', {'chat_id': chatId});
//   }
//
//   void sendMessage({
//     required String chatId,
//     required String userId,
//     required String chatGroupId,
//     required String content,
//     String type = 'text',
//   }) {
//     printLog(
//       'message:send',
//       {
//         'chat_id': chatId,
//         'chat_group_id': chatGroupId == '0' ? null : chatGroupId,
//         'content': content,
//         'message_type': type,
//         'file_id': null,
//       }.toString(),
//     );
//
//     runWhenConnected(() {
//       _emitEvent('message:send', {
//         'chat_id': chatId,
//         'to_user_id': userId,
//         'chat_group_id': chatGroupId.isEmpty ? null : chatGroupId,
//         'content': content,
//         'message_type': type,
//         'file_id': null,
//       });
//     });
//   }
//
//   void sendUploadMessage({
//     required String chatId,
//     required String itemId,
//     required String messageId,
//     required String fileId,
//   }) {
//     runWhenConnected(() {
//       _emitEvent('document:upload', {
//         'chat_id': chatId,
//         'item_id': itemId.toLowerCase(),
//         'file_id': fileId,
//         'message_id': messageId,
//       });
//     });
//   }
//
//   /// Remove Member Room:-
//   void leaveGroupRoom({required String groupId}) {
//     runWhenConnected(() {
//       _emitEvent('group:leave', {'group_id': groupId});
//     });
//   }
//
//   void messageForwardRoom({
//     required String chatId,
//     required List<String> fromMessageId,
//     required List<String> chatIdTo,
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:forward', {
//         'chat_id': chatId,
//         "from_message_ids": fromMessageId,
//         "to_chat_ids": chatIdTo,
//       });
//     });
//   }
//
//   /// Delete Chat:-
//   void singleDeleteChat({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:delete', {
//         'chat_id': chatId,
//         "message_id": messageId,
//       });
//     });
//   }
//
//   /// Delete EveryOne Chat:-
//   void deleteEveryoneChat({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:delete_everyone', {
//         'chat_id': chatId,
//         "message_id": messageId,
//       });
//     });
//   }
//
//   /// Save Contact Number Chat:-
//   void shareContactNumber({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:delete_everyone', {
//         'chat_id': chatId,
//         "message_id": messageId,
//       });
//     });
//   }
//
//   /// Mute  Chat:-
//   void muteChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:mute', {'chat_id': chatId});
//     });
//   }
//
//   /// chat
//   void blockChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:block', {'chat_id': chatId});
//     });
//   }
//
//   void archiveChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:archive', {'chat_id': chatId});
//     });
//   }
//
//   // Send Message
//   void sendDocumentMessage({
//     required String chatId,
//     required String file,  // Renamed for clarity
//     String type = 'image',
//   }) async {
//     // 1. Verify socket
//     if (!_socket!.connected) {
//       print('Socket not connected!');
//       return;
//     }
//
//     // 2. Build payload
//     final payload = {
//       'chat_id': chatId,
//       'content': type == "audio" ? "Voice note" : "",
//       'message_type': type,
//       'file_id': file,  // Backend expects 'file'
//     };
//
//     print('Sending: ${payload}');  // Debug
//
//     // 3. Send
//     runWhenConnected(() {
//       _emitEvent('message:send', payload);
//     });
//   }
//
//
//   /// Offline/Online Room:-
//   void offLineOnlineRoom({required List<String> chatId}) {
//     runWhenConnected(() {
//       _emitEvent('presence:subscribe', {'user_ids': chatId});
//     });
//   }
//
//   void chatDeleteRoom({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:delete', {'chat_id': chatId});
//     });
//   }
//
//   ///Unpin Message
//   void unPinMessage({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:unpin', {'chat_id': chatId, "message_id": messageId});
//     });
//   }
//
//   /// star Message
//   ///Unpin Message
//   void starMessage({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:star', {'chat_id': chatId, "message_id": messageId});
//     });
//   }
//
//   void starChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:star', {'chat_id': chatId});
//     });
//   }
//
//   void pinChat({required String chatId}) {
//     runWhenConnected(() {
//       _emitEvent('chat:pin', {'chat_id': chatId});
//     });
//   }
//
//   void unStarMessage({required String chatId, required String messageId}) {
//     runWhenConnected(() {
//       _emitEvent('message:unstar', {
//         'chat_id': chatId,
//         "message_id": messageId,
//       });
//     });
//   }
//
//   void reactMessage({
//     required String chatId,
//     required String messageId,
//     required String reaction,
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:react', {
//         'chat_id': chatId,
//         "message_id": messageId,
//         "reaction_type": reaction,
//       });
//     });
//   }
//
//   void pinMessage({
//     required String chatId,
//     required String messageId,
//     required String duration,
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:pin', {
//         'chat_id': chatId,
//         "message_id": messageId,
//         "duration": "${duration}h",
//         "timezone": "",
//       });
//     });
//   }
//
//   /// Send Message:-
//   void sendMessageEdit({
//     required String messageId,
//     required String content,
//     required String chatId,
//     String type = 'text',
//   }) {
//     runWhenConnected(() {
//       _emitEvent('chat:edit', {
//         "message_id": messageId, // required
//         'new_content': content,
//         'message_type': type,
//         'file_id': null,
//         "chat_id": chatId,
//       });
//     });
//   }
//
//   //   /// Add Member Room:-
//   void addMemberRoom({required String memberId, required String groupId}) {
//     runWhenConnected(() {
//       _emitEvent('group:add_member', {
//         'group_id': groupId,
//         "member_id": memberId,
//       });
//     });
//   }
//
//   /// Remove Member Room:-
//   void removeMemberRoom({required String memberId, required String groupId}) {
//     runWhenConnected(() {
//       _emitEvent('group:remove_member', {
//         'group_id': groupId,
//         "member_id": memberId,
//       });
//     });
//   }
//
//   /// Remove Member Room:-
//   void addIconGroupRoom({required String groupId, required String iconId}) {
//     runWhenConnected(() {
//       _emitEvent('group:add_icon', {'group_id': groupId, "icon_id": iconId});
//     });
//   }
//
//   /// Remove Member Room:-
//   void removeIconGroupRoom({required String groupId}) {
//     runWhenConnected(() {
//       _emitEvent('group:remove_icon', {'group_id': groupId});
//     });
//   }
//
//   void sendContactMessage({
//     required String chatId,
//
//     required Map<String, dynamic> map,
//     String type = 'contact',
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:send', {
//         "chat_id": chatId,
//         'message_type': type,
//         "contacts": [map],
//         //   [{
//         //     "contact_id":1,
//         //
//         //   "name":"test",
//         //     "phone":"1234567890",
//         //     "email":""
//         // }],
//       });
//     });
//   }
//
//   /// Send Message:-
//   void sendMessageReplay({
//     required String messageId,
//     required String content,
//     required String chatId,
//
//     String type = 'text',
//   }) {
//     runWhenConnected(() {
//       _emitEvent('message:reply', {
//         "chat_id": chatId,
//         "reply_to_message_id": messageId,
//         'content': content,
//         'message_type': type,
//         'file_id': null,
//       });
//     });
//   }
//
//   // ... keep your other emit methods using runWhenConnected + _emitEvent ...
//
//   // ===== APP LIFECYCLE =====
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       if (!isConnected) connect();
//     } else if (state == AppLifecycleState.paused ||
//         state == AppLifecycleState.detached) {
//       disconnect();
//     }
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//
//     super.dispose();
//   }
// }
// lib/services/socket_service.dart
import 'dart:async';
import 'package:idx_client_app/VideoCallScreen/calling_overlay.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../AppUtils/app_export_file.dart';
import '../Listeners/chat_listeners.dart';
import '../call_notification_service.dart';
import 'call_rest_fallback.dart';

class SocketService with ChangeNotifier {
  static SocketService? _instance;

  static SocketService get instance => _instance ??= SocketService._();
  ChatListeners? _chatListeners;

  SocketService._() {
    _autoInitialize();
  }

  // ✅ SINGLE SOCKET - NEVER RECREATED
  IO.Socket? _socket;

  IO.Socket? get socket => _socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  ChatListeners? get chatListeners => _chatListeners;

  // Global call handler — works on ALL screens, not just chat
  // Global call handlers — work on ALL screens
  void Function(dynamic data)? onGlobalCallIncoming;
  void Function(dynamic data)? onGlobalCallAccepted;
  void Function(dynamic data)? onGlobalCallDeclined;
  void Function(dynamic data)? onGlobalCallEnded;
  void Function(dynamic data)? onGlobalCallMissed;
  void Function(dynamic data)? onGlobalCallParticipantLeft;
  void Function(dynamic data)? onGlobalCallParticipantAdded;
  void Function(dynamic data)? onGlobalCallInitiated;
  void Function(dynamic data)? onGlobalCallAcceptSuccess;
  void Function(dynamic data)? onGlobalCallAnsweredElsewhere;

  // ✅ SINGLE INIT - ONLY ONCE
  Future<void> _autoInitialize() async {
    if (socket != null) return; // Already created

    await Future.delayed(Duration(milliseconds: 100));
    final token = PrefUtils().getUserModel()?.token ?? '';

    if (token.isEmpty) return;

    // Get device ID for socket header
    final deviceId = await getDeviceId() ?? '';

    // CREATE ONCE - SINGLE SOCKET
    _socket = IO.io(
      ApiConstants.socketUrl,
      IO.OptionBuilder()
          .disableAutoConnect()
          .enableReconnection()
          .setTransports(['websocket', 'polling'])
          .setReconnectionAttempts(5)
          .setExtraHeaders({
            'auth': token,
            'x-company-id':
                '${PrefUtils().getUserModel()?.profile?.companyId ?? 1}',
            'x-device-id': deviceId,
          })
          .build(),
    );

    _registerSocketListeners();

    isInitialized = true;
    notifyListeners();
    socket!.connect();
    notifyListeners();
  }

  // ✅ UPDATE TOKEN + RECONNECT (No new socket!)
  Future<void> updateToken() async {
    final token = PrefUtils().getUserModel()?.token ?? '';

    debugPrint('🔄 Updating token: $token');

    // Soft disconnect + reconnect with new token
    socket?.disconnect();

    // Update headers (Socket.IO reconnect uses same options)
    if (socket != null) {
      // Trigger reconnect with new auth
      final deviceId = await getDeviceId() ?? '';
      socket!.io.options?['extraHeaders'] = {
        'auth': token,
        'x-company-id':
            '${PrefUtils().getUserModel()?.profile?.companyId ?? 0}',
        'x-device-id': deviceId,
      };
      socket!.connect();
    }
  }

  // ===== SOCKET LISTENERS =====
  void _registerSocketListeners() {
    final s = _socket;
    if (s == null) return;

    // Clean previous listeners
    s.off('connect');
    s.off('disconnect');
    s.off('message:receive');
    // ... clear others

    s.onConnect((_) {
      _isConnected = true;
      notifyListeners();
      debugPrint('✅ Socket CONNECTED');
      _chatListeners?.reJoinRoom.call('Connected'); // Auto rejoin
    });

    s.onDisconnect((reason) {
      _isConnected = false;
      notifyListeners();
      debugPrint('⚠️ Socket DISCONNECTED: $reason');
    });

    s.onConnectError((data) {
      debugPrint('❌ Connect error: $data');
    });

    s.onReconnect((attempt) {
      debugPrint('🔄 Reconnected after $attempt attempts');
      _chatListeners?.reJoinRoom.call('Reconnected');
    });

    // Chat events
    s.on(
      'message:receive',
      (data) => {print("message"), _chatListeners?.receiveMSG(data)},
    );
    s.on(
      'presence:status',
      (data) => _chatListeners?.connectedStatusChat(data),
    );
    s.on('message:pin', (data) => _chatListeners?.receivePinMSG(data));
    s.on('message:reply', (data) => _chatListeners?.replyMSG(data));
    s.on('message:pinned', (data) => _chatListeners?.receivePinMSG(data));
    s.onConnectError((data) => debugPrint('Connection error: $data'));
    s.onError((err) => _chatListeners?.errorMSG(err));
    s.on('error', (data) => _chatListeners?.errorMSG(data));
    s.onReconnectAttempt((attempt) => debugPrint('Reconnect attempt $attempt'));
    s.on(
      'message:reaction_added',
      (data) => _chatListeners?.addReactionChat(data),
    );
    s.on('message:unpin', (data) => _chatListeners?.receivePinMSG(data));
    s.on('message:edit', (data) => _chatListeners?.editMSG(data));
    s.on('chat:new_message', (data) => _chatListeners?.forwardMSG(data));
    s.on(
      'presence:status',
      (data) => _chatListeners?.connectedStatusChat(data),
    );
    s.on('chat:receive', (data) => _chatListeners?.chatOnlyMSG(data));

    s.on('group:create', (data) => _chatListeners?.groupCreate(data));
    s.on(
      'message:delete_everyone',
      (data) => _chatListeners?.deleteMSGOnly(data),
    );
    s.on(
      'document:item:action',
      (data) => _chatListeners?.documentStatus(data),
    );
    s.on(
      'document:item:action',
      (data) => _chatListeners?.documentStatus(data),
    );
    s.on(
      'activePinnedMessage',
      (data) => _chatListeners?.activePinStatus(data),
    );
    s.on('group:add_member', (data) => _chatListeners?.groupCreate(data));

    s.on('document:upload', (data) => _chatListeners?.uploadDocumentMSG(data));
    s.onReconnect((attempt) {
      // SUCCESS
      _chatListeners?.reJoinRoom("Join");
    });
    // Call events (Server → Client) — ALL use global handlers
    s.on('call:incoming', (data) {
      debugPrint('📞 Incoming call: $data');
      onGlobalCallIncoming?.call(data);

      final ctx = navigatorGlobalKey.currentContext;
      ctx?.read<ThemeModeController>().refresh();
    });
    s.on('call:accepted', (data) {
      debugPrint('📞 Call accepted: $data');
      onGlobalCallAccepted?.call(data);
    });
    s.on('call:declined', (data) async {
      debugPrint('📞 Call declined: $data');
      await CallNotificationService.markIosCallEndedForLateVoip(data);
      await CallNotificationService.endAllCalls(suppressDecline: true);
      onGlobalCallDeclined?.call(data);
    });
    s.on('call:ended', (data) {
      // Fires when the *server* (or caller) ends the call — not from
      // [callDecline]/[callEnd] echo order by itself. If the UI drops right
      // after ring with duration 0, see AppDelegate [didDeactivateAudioSession]
      // (must not nuke unconnected/ringing CallKit).
      debugPrint('📞 Call ended (from server over socket): $data');
      onGlobalCallEnded?.call(data);
    });
    s.on('call:missed', (data) async {
      debugPrint('📞 Call missed: $data');
      await CallNotificationService.markIosCallEndedForLateVoip(data);
      await CallNotificationService.endAllCalls(suppressDecline: true);
      onGlobalCallMissed?.call(data);
    });
    s.on('call:participant_left', (data) {
      debugPrint('📞 Participant left: $data');
      onGlobalCallParticipantLeft?.call(data);
    });
    s.on('call:participant_added', (data) {
      debugPrint('📞 Participant added: $data');
      onGlobalCallParticipantAdded?.call(data);
    });
    s.on('call:initiated', (data) {
      debugPrint('📞 Call initiated (server ACK): $data');
      onGlobalCallInitiated?.call(data);
    });
    s.on('call:accept_success', (data) {
      debugPrint('📞 Call accept success:Socket $data');
      onGlobalCallAcceptSuccess?.call(data);
    });
    s.on('call:answered_elsewhere', (data) async {
      debugPrint('📞 Call answered elsewhere: $data');
      await CallNotificationService.markIosCallEndedForLateVoip(data);
      await CallNotificationService.endAllCalls(suppressDecline: true);
      onGlobalCallAnsweredElsewhere?.call(data);
    });

    // ... add all other listeners
  }

  // ===== FIXED JOIN ROOM - ALWAYS ENSURES CONNECTION =====
  void joinRoom({required String chatId}) {
    printLog('📱 joinRoom called', 'chatId: $chatId, connected: $_isConnected');

    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _socket!.emit('chat:join', {'chat_id': chatId});
      }
    });
  }

  // ===== FIXED SEND MESSAGE - ALWAYS ENSURES CONNECTION =====
  void sendMessage({
    required String chatId,
    required String userId,
    required String chatGroupId,
    required String content,
    String type = 'text',
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        final payload = {
          'chat_id': chatId,
          'to_user_id': userId,
          'chat_group_id': chatGroupId.isEmpty ? null : chatGroupId,
          'content': content,
          'message_type': type,
          'file_id': null,
        };
        _socket!.emit('message:send', payload);
      }
    });
  }

  // ===== FIXED: Actually waits for connection =====
  Future<void> _ensureConnected() async {
    // 1. Check init state
    if (_socket == null || !isInitialized || _isConnected == false) {
      await _autoInitialize();
    }

    // 2. Already connected? Return immediately
    if (_isConnected) {
      return Future.value();
    }

    // 3. Wait for connection with timeout
    final completer = Completer<void>();
    final timeout = Timer(Duration(seconds: 5), () {
      if (!completer.isCompleted) {
        completer.complete();
        debugPrint('⚠️ Connection timeout');
      }
    });

    // 4. Listen for connect event ONCE
    void onConnectHandler(data) {
      _isConnected = true;
      notifyListeners();
      timeout.cancel();
      _socket!.off('connect', onConnectHandler);
      completer.complete();
    }

    _socket!.onConnect(onConnectHandler);
    _socket!.connect();

    // 5. Wait OR timeout
    await completer.future;
    debugPrint('✅ Socket ready: $_isConnected');
  }

  // ===== PUBLIC METHODS =====
  void enableChatListener(ChatListeners listener) {
    _chatListeners = listener;
  }

  void disEnableChatListener() {
    _chatListeners = null;
  }

  void connect() {
    if (_socket != null && !_isConnected) {
      _socket!.connect();
    }
  }

  void disconnect() {
    _socket?.disconnect();
  }

  // Leave Room
  void leaveRoom({required String chatId}) {
    _emitEvent('chat:leave', {'chat_id': chatId});
  }

  /// Remove Member Room:-
  void leaveGroupRoom({required String groupId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('group:leave', {'group_id': groupId});
      }
    });
  }

  void messageForwardRoom({
    required String chatId,
    required List<String> fromMessageId,
    required List<String> chatIdTo,
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:forward', {
          'chat_id': chatId,
          "from_message_ids": fromMessageId,
          "to_chat_ids": chatIdTo,
        });
      }
    });
  }

  /// Delete Chat:-
  void singleDeleteChat({required String chatId, required String messageId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:delete', {
          'chat_id': chatId,
          "message_id": messageId,
        });
      }
    });
  }

  void sendUploadMessage({
    required String chatId,
    required String itemId,
    required String messageId,
    required String fileId,
    String type = 'text',
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('document:upload', {
          "chat_id": chatId,
          "item_id": itemId.toLowerCase(),
          "file_id": fileId.toString(),
          "message_id": messageId,
        });
      }
    });
  }

  void sendUploadMultipleFileMessage({
    required String chatId,

    required String messageId,
    required var document,
    String type = 'text',
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('documents:upload', {
          "chat_id": chatId,
          "items": document,

          "message_id": messageId,
        });
      }
    });
  }

  void _emitEvent(String event, Map<String, dynamic> data) {
    final s = _socket;
    if (s != null && s.connected) {
      s.emit(event, data);
      debugPrint('📤 Emitted $event: $data');
    } else {
      debugPrint('⚠️ Emit failed ($event): Socket not connected');
    }
  }

  /// Delete EveryOne Chat:-
  void deleteEveryoneChat({required String chatId, required String messageId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:delete_everyone', {
          'chat_id': chatId,
          "message_id": messageId,
        });
      }
    });
  }

  /// Save Contact Number Chat:-
  void shareContactNumber({required String chatId, required String messageId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:delete_everyone', {
          'chat_id': chatId,
          "message_id": messageId,
        });
      }
    });
  }

  /// Mute  Chat:-
  void muteChat({required String chatId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('chat:mute', {'chat_id': chatId});
      }
    });
  }

  /// chat
  void blockChat({required String chatId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('chat:block', {'chat_id': chatId});
      }
    });
  }

  void archiveChat({required String chatId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('chat:archive', {'chat_id': chatId});
      }
    });
  }

  // Send Message
  void sendDocumentMessage({
    required String chatId,
    required String file, // Renamed for clarity
    String type = 'image',
    required String text,
  }) async {
    // 2. Build payload
    final payload = {
      'chat_id': chatId,
      'content':
          text != ""
              ? text
              : type == "audio"
              ? "Voice note"
              : "",
      'message_type': type,
      'file_id': file, // Backend expects 'file'
    };

    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:send', payload);
      }
    });
  }

  /// Offline/Online Room:-
  void offLineOnlineRoom({required List<String> chatId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('presence:subscribe', {'user_ids': chatId});
      }
    });
  }

  void chatDeleteRoom({required String chatId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('chat:delete', {'chat_id': chatId});
      }
    });
  }

  ///Unpin Message
  void unPinMessage({required String chatId, required String messageId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:unpin', {
          'chat_id': chatId,
          "message_id": messageId,
        });
      }
    });
  }

  /// star Message
  ///Unpin Message
  void starMessage({required String chatId, required String messageId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:star', {
          'chat_id': chatId,
          "message_id": messageId,
        });
      }
    });
  }

  void starChat({required String chatId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('chat:star', {'chat_id': chatId});
      }
    });
  }

  void starGroupChat({required String chatId, required String groupId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('chat:star', {'chat_id': chatId, "group_id": groupId});
      }
    });
  }

  void pinChat({required String chatId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('chat:pin', {'chat_id': chatId});
      }
    });
  }

  void unStarMessage({required String chatId, required String messageId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:unstar', {
          'chat_id': chatId,
          "message_id": messageId,
        });
      }
    });
  }

  void reactMessage({
    required String chatId,
    required String messageId,
    required String reaction,
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:react', {
          'chat_id': chatId,
          "message_id": messageId,
          "reaction_type": reaction,
        });
      }
    });
  }

  void pinMessage({
    required String chatId,
    required String messageId,
    required String duration,
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:pin', {
          'chat_id': chatId,
          "message_id": messageId,
          "duration": "${duration}h",
          "timezone": "",
        });
      }
    });
  }

  /// Send Message:-
  void sendMessageEdit({
    required String messageId,
    required String content,
    required String chatId,
    String type = 'text',
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('chat:edit', {
          "message_id": messageId, // required
          'new_content': content,
          'message_type': type,
          'file_id': null,
          "chat_id": chatId,
        });
      }
    });
  }

  //   /// Add Member Room:-
  void addMemberRoom({required String memberId, required String groupId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('group:add_member', {
          'group_id': groupId,
          "member_id": memberId,
        });
      }
    });
  }

  /// Remove Member Room:-
  void removeMemberRoom({required String memberId, required String groupId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('group:remove_member', {
          'group_id': groupId,
          "member_id": memberId,
        });
      }
    });
  }

  /// Remove Member Room:-
  void addIconGroupRoom({required String groupId, required String iconId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('group:add_icon', {'group_id': groupId, "icon_id": iconId});
      }
    });
  }

  /// Remove Member Room:-
  void removeIconGroupRoom({required String groupId}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('group:remove_icon', {'group_id': groupId});
      }
    });
  }

  void sendContactMessage({
    required String chatId,

    required Map<String, dynamic> map,
    String type = 'contact',
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:send', {
          "chat_id": chatId,
          'message_type': type,
          "contacts": [map],
          //   [{
          //     "contact_id":1,
          //
          //   "name":"test",
          //     "phone":"1234567890",
          //     "email":""
          // }],
        });
      }
    });
  }

  /// Send Message:-
  void sendMessageReplay({
    required String messageId,
    required String content,
    required String chatId,
    String? fileDocumentId,
    String type = 'text',
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('message:reply', {
          "chat_id": chatId,
          "reply_to_message_id": messageId,
          'content': content,
          'message_type': type,
          'file_id': fileDocumentId,
        });
      }
    });
  }

  // ===== APP LIFECYCLE - FIXED =====
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('📱 AppLifecycle: $state');

    switch (state) {
      // case AppLifecycleState.resumed:
      // // ✅ App foreground - ensure connected
      //   if (!_isConnected) {
      //     Future.delayed(Duration(milliseconds: 500), () {
      //       connect();
      //     });
      //   }
      //   break;

      // case AppLifecycleState.paused:
      // case AppLifecycleState.detached:
      // // Keep socket alive - don't disconnect on page change
      //   break;
      case AppLifecycleState.detached:
        disconnect(); // Only on app kill
        break;
      default:
        break;
    }
  }

  // ===== CALL EMIT METHODS (Client → Server) =====

  void callInitiate({
    required List<int> userIds,
    required String callType,
    int? chatGroupId,
  }) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('call:initiate', {
          'user_ids': userIds,
          'call_type': callType,
          'chat_group_id': chatGroupId,
        });
      }
    });
  }

  void callAccept({required int callId, int retryCount = 0}) {
    // Lock-screen/background accept can run before the socket is fully connected.
    // Timed retries are unreliable; instead, queue a one-shot "send accept on connect".
    late final void Function(dynamic) onConnectHandler;

    Future<void> sendNow() async {
      if (_socket?.connected != true) return;
      final deviceId = await getDeviceId() ?? '';
      if (_socket?.connected != true) return;
      debugPrint('📞 callAccept: emitting call:accept for callId=$callId');
      _emitEvent('call:accept', {
        'call_id': callId,
        "device_token": CallNotificationService.voipToken,
        "device_id": deviceId,
      });
      _socket?.off('connect', onConnectHandler);
    }

    onConnectHandler = (dynamic _) {
      sendNow();
    };

    // If already connected, send immediately.
    if (_socket?.connected == true) {
      sendNow();
      return;
    }

    // Ensure socket exists/initializes, then register connect handler.
    _ensureConnected().then((_) {
      // `_ensureConnected` may time out but the socket can still connect later.
      // Registering the handler guarantees we emit as soon as it does.
      _socket?.off('connect', onConnectHandler);
      _socket?.on('connect', onConnectHandler);
      // Try immediate send again in case it connected during `_ensureConnected`.
      sendNow();
      // Force connect attempt.
      _socket?.connect();
    });
  }

  // ===== Call-lifecycle emit dedup / pending-listener tracking =====
  //
  // Background: callDecline/callLeave/callEnd can fire while the socket is
  // down (cold-start, network flap, killed-state CallKit decline). The old
  // impl silently dropped the emit after `_ensureConnected`'s 5s timeout.
  //
  // Fix: mirror `callAccept`'s one-shot `connect` listener pattern so the
  // emit fires as soon as the socket comes up. Add dedup (key by
  // "{event}-{callId}", 10s window) and a 30s TTL that auto-unregisters
  // the pending listener so we never leak.
  final Map<String, DateTime> _recentCallEmits = {};
  final Map<String, Timer> _pendingEmitTimers = {};

  bool _isDuplicateCallEmit(String event, int callId) {
    final key = '$event-$callId';
    final now = DateTime.now();
    final last = _recentCallEmits[key];
    if (last != null && now.difference(last) < const Duration(seconds: 10)) {
      return true;
    }
    _recentCallEmits[key] = now;
    // Opportunistic cleanup of stale entries.
    _recentCallEmits.removeWhere(
      (_, t) => now.difference(t) > const Duration(seconds: 10),
    );
    return false;
  }

  void _queueCallLifecycleEmit(
    String event,
    int callId,
    Map<String, dynamic> payload,
  ) {
    final key = '$event-$callId';
    late final void Function(dynamic) onConnectHandler;
    bool sent = false;

    void sendNow() {
      if (sent) return;
      if (_socket?.connected == true) {
        sent = true;
        debugPrint('📞 $event: emitting for callId=$callId');
        _emitEvent(event, payload);
        _socket?.off('connect', onConnectHandler);
        _pendingEmitTimers.remove(key)?.cancel();
      }
    }

    onConnectHandler = (dynamic _) {
      sendNow();
    };

    if (_socket?.connected == true) {
      sendNow();
      return;
    }

    debugPrint(
      '📞 $event: socket not connected — queuing one-shot emit on connect '
      '(callId=$callId)',
    );

    _ensureConnected().then((_) {
      // `_ensureConnected` may time out but the socket can still connect
      // later. Register the handler unconditionally so we catch it.
      _socket?.off('connect', onConnectHandler);
      _socket?.on('connect', onConnectHandler);
      sendNow();
      _socket?.connect();
    });

    // 30s TTL: auto-unregister the one-shot listener and fall back to REST
    // if the socket never comes up — never leak listeners forever. REST is
    // strictly a backstop for the decline/leave/end actions; we do NOT
    // fire REST when the socket DOES come up and the emit succeeds.
    _pendingEmitTimers[key]?.cancel();
    _pendingEmitTimers[key] = Timer(const Duration(seconds: 30), () {
      _pendingEmitTimers.remove(key);
      if (sent) return;

      debugPrint(
        '⚠️ $event: 30s TTL expired — socket never connected, unregistering '
        'pending emit and engaging REST fallback (callId=$callId)',
      );
      _socket?.off('connect', onConnectHandler);

      // Route to the matching REST endpoint. Unknown events (anything not
      // in the decline/leave/end trio) are dropped as before, since those
      // don't have a REST backstop by design.
      final Future<bool> pending;
      switch (event) {
        case 'call:decline':
          pending = CallRestFallback.instance.decline(callId: callId);
          break;
        case 'call:leave':
          pending = CallRestFallback.instance.leave(callId: callId);
          break;
        case 'call:end':
          pending = CallRestFallback.instance.end(callId: callId);
          break;
        default:
          debugPrint(
            '⚠️ $event: no REST fallback configured — dropping '
            '(callId=$callId)',
          );
          return;
      }

      pending.then((ok) {
        debugPrint(
          '📞 REST fallback $event: callId=$callId → '
          '${ok ? 'delivered' : 'NOT delivered'}',
        );
      });
    });
  }

  void callDecline({required int callId}) {
    debugPrint('📞 callDecline: callId=$callId');
    if (_isDuplicateCallEmit('call:decline', callId)) {
      debugPrint(
        '📞 callDecline: duplicate within 10s for callId=$callId — dropped',
      );
      return;
    }
    _queueCallLifecycleEmit('call:decline', callId, {'call_id': callId});
  }

  void callLeave({required int callId}) {
    debugPrint('📞 callLeave: callId=$callId');
    if (_isDuplicateCallEmit('call:leave', callId)) {
      debugPrint(
        '📞 callLeave: duplicate within 10s for callId=$callId — dropped',
      );
      return;
    }
    _queueCallLifecycleEmit('call:leave', callId, {'call_id': callId});
  }

  void callEnd({required int callId}) {
    debugPrint('📞 callEnd: callId=$callId');
    if (_isDuplicateCallEmit('call:end', callId)) {
      debugPrint(
        '📞 callEnd: duplicate within 10s for callId=$callId — dropped',
      );
      return;
    }
    _queueCallLifecycleEmit('call:end', callId, {'call_id': callId});
  }

  void callAddParticipant({required int callId, required List<int> userIds}) {
    _ensureConnected().then((_) {
      if (_socket?.connected == true) {
        _emitEvent('call:add_participant', {
          'call_id': callId,
          'user_ids': userIds,
        });
      }
    });
  }

  @override
  void dispose() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    super.dispose();
  }
}
