// To parse this JSON data, do
//
//     final startChatModelResponse = startChatModelResponseFromJson(jsonString);

import 'dart:convert';

StartChatModelResponse startChatModelResponseFromJson(String str) => StartChatModelResponse.fromJson(json.decode(str));

String startChatModelResponseToJson(StartChatModelResponse data) => json.encode(data.toJson());

class StartChatModelResponse {
  String status;
  String message;
  StartChatModel data;

  StartChatModelResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory StartChatModelResponse.fromJson(Map<String, dynamic> json) => StartChatModelResponse(
    status: json["status"],
    message: json["message"],
    data: StartChatModel.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data.toJson(),
  };
}

class StartChatModel {
  int chatId;
  bool isGroup;

  StartChatModel({
    required this.chatId,
    required this.isGroup,
  });

  factory StartChatModel.fromJson(Map<String, dynamic> json) => StartChatModel(
    chatId: json["chat_id"],
    isGroup: json["is_group"],
  );

  Map<String, dynamic> toJson() => {
    "chat_id": chatId,
    "is_group": isGroup,
  };
}
