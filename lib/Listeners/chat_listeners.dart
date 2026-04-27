abstract class ChatListeners {
  void receiveMSG(dynamic value);

  void receivePinMSG(dynamic value);

  void forwardMSG(dynamic value);

  void replyMSG(dynamic value);

  void editMSG(dynamic value);

  void connectedStatusChat(dynamic value);

  void addReactionChat(dynamic value);

  void errorMSG(dynamic data);

  void chatOnlyMSG(dynamic data);

  void uploadDocumentMSG(dynamic data);

  void groupCreate(dynamic data);

  void reJoinRoom(dynamic data);

  void deleteMSGOnly(dynamic data);

  void documentStatus(dynamic data);

  void activePinStatus(dynamic data);

// Call events — default no-op, override in controller if needed
}



//
// _socket.on('message:receive', (data) {
// if (_chatListeners != null) _chatListeners!.receiveMSG(data);
// });
// _socket.on('message:reaction_added', _handleReceiveMessage);
// _socket.on('message:pinned', _handlePinnedMessage);
// _socket.on('message:pin', _handlePinnedMessage);
// _socket.on('message:unpin', _handlePinnedMessage);
// _socket.on("group:create", _handleCreateGroupMessage);
// _socket.on('message:reply', _handleReplayMessage);
// _socket.on('message:edit', _handleEditMessage);
// _socket.on('chat:new_message', _handleForwardMessage);
// _socket.on('presence:status', _handlePresenceStatusMessage)
