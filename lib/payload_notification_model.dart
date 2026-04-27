// To parse this JSON data, do
//
//     final notificationEntity = notificationEntityFromJson(jsonString);

import 'dart:convert';

NotificationEntity notificationEntityFromJson(String str) =>
    NotificationEntity.fromJson(json.decode(str));

String notificationEntityToJson(NotificationEntity data) =>
    json.encode(data.toJson());

class NotificationEntity {
  String? senderName;
  String? deepLink;
  String? title;
  String? message;
  String? chatId;
  String? isGroup;
  String? body;
  String? type;


  NotificationEntity({
    this.senderName,
    this.deepLink,
    this.title,
    this.message,
    this.chatId,
    this.isGroup,
    this.body,

    this.type,
  });


  factory NotificationEntity.fromJson(Map<String, dynamic> json) =>
      NotificationEntity(
          senderName: json["sender_name"] ?? "",
          deepLink: json["deep_link"] ?? "",
          title: json["title"] ?? "",
          message: json["message"] ?? "",
          chatId: json["chat_id"] ?? "",
          isGroup: json["is_group"] ?? "",
          body: json["body"] ?? "",
          type: json["type"] ?? "",

      );

  Map<String, dynamic> toJson() =>
      {
        "sender_name": senderName,
        "deep_link": deepLink,
        "title": title,
        "message": message,
        "chat_id": chatId,
        "is_group": isGroup,
        "body": body,
        "type": type,

      };
}
