// To parse this JSON data, do
//
//     final notificationListResponseModel = notificationListResponseModelFromJson(jsonString);

import 'dart:convert';

import '../ChatModel/chat_member_list_model.dart';

NotificationListResponseModel notificationListResponseModelFromJson(
  String str,
) => NotificationListResponseModel.fromJson(json.decode(str));

String notificationListResponseModelToJson(
  NotificationListResponseModel data,
) => json.encode(data.toJson());

class NotificationListResponseModel {
  String status;
  int statusCode;
  String message;
  Meta meta;
  List<NotificationListModel> data;
  int unreadCount;

  NotificationListResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.meta,
    required this.data,
    required this.unreadCount,
  });

  factory NotificationListResponseModel.fromJson(Map<String, dynamic> json) =>
      NotificationListResponseModel(
        status: json["status"],
        statusCode: json["status_code"],
        message: json["message"],
        meta: Meta.fromJson(json["meta"]),
        data: List<NotificationListModel>.from(
          json["data"].map((x) => NotificationListModel.fromJson(x)),
        ),
        unreadCount: json["unread_count"],
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "meta": meta.toJson(),
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "unread_count": unreadCount,
  };
}

class NotificationListModel {
  int id;
  int companyId;
  int userId;
  int? senderId;
  String ?module;
  String templateCode;
  String title;
  String body;
  dynamic deepLink;
  DataJson dataJson;
  bool isRead;
  DateTime createdAt;
  DateTime updatedAt;
  Sender? sender;

  NotificationListModel({
    required this.id,
    required this.companyId,
    required this.userId,
    required this.senderId,
    required this.templateCode,
    required this.title,
    required this.body,
    required this.deepLink,
    required this.dataJson,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
    required this.sender,
     this.module,
  });

  factory NotificationListModel.fromJson(Map<String, dynamic> json) =>
      NotificationListModel(
        id: json["id"],
        companyId: json["company_id"],
        userId: json["user_id"],
        senderId: json["sender_id"],
        templateCode: json["template_code"],
        title: json["title"],
        body: json["body"],
        deepLink: json["deep_link"],
        dataJson: DataJson.fromJson(json["data_json"]),
        isRead: json["is_read"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        module: json["module"],
        sender: json["sender"] == null ? null : Sender.fromJson(json["sender"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "company_id": companyId,
    "user_id": userId,
    "sender_id": senderId,
    "template_code": templateCode,
    "title": title,
    "body": body,
    "deep_link": deepLink,
    "data_json": dataJson.toJson(),
    "is_read": isRead,
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
    "sender": sender?.toJson(),
    "module": module,
  };
}

class DataJson {
  String? groupName;
  String? userName;
  int? groupId;
  dynamic  senderId;
  String module;
  String? creatorName;
  int? chatId;
  String? addedBy;
  String? removedBy;
  String? senderName;
  String? message;
  int? messageId;
  bool? isGroup;

  DataJson({
    this.groupName,
    this.userName,
    this.groupId,
     this.senderId,
    required this.module,
    this.creatorName,
    this.chatId,
    this.addedBy,
    this.removedBy,
    this.senderName,
    this.message,
    this.messageId,
    this.isGroup,
  });

  factory DataJson.fromJson(Map<String, dynamic> json) => DataJson(
    groupName: json["group_name"],
    userName: json["user_name"],
    groupId: json["group_id"],
    senderId: json["sender_id"] ?? "",
    module: json["module"],
    creatorName: json["creator_name"],
    chatId: json["chat_id"],
    addedBy: json["added_by"],
    removedBy: json["removed_by"],
    senderName: json["sender_name"],
    message: json["message"],
    messageId: json["message_id"],
    isGroup: json["is_group"],
  );

  Map<String, dynamic> toJson() => {
    "group_name": groupName,
    "user_name": userName,
    "group_id": groupId,
    "sender_id": senderId,
    "module": module,
    "creator_name": creatorName,
    "chat_id": chatId,
    "added_by": addedBy,
    "removed_by": removedBy,
    "sender_name": senderName,
    "message": message,
    "message_id": messageId,
    "is_group": isGroup,
  };
}

class Sender {
  int id;
  String firstName;
  String lastName;
  ImageFile? imageFiles;

  Sender({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.imageFiles,
  });

  factory Sender.fromJson(Map<String, dynamic> json) => Sender(
    id: json["id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    imageFiles:
        json["image_file"] == null
            ? null
            : ImageFile.fromJson(json["image_file"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "image_file": imageFiles!.toJson(),
  };
}



class Meta {
  int page;
  int perPage;
  int total;
  int totalPages;

  Meta({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  factory Meta.fromJson(Map<String, dynamic> json) => Meta(
    page: json["page"],
    perPage: json["per_page"],
    total: json["total"],
    totalPages: json["total_pages"],
  );

  Map<String, dynamic> toJson() => {
    "page": page,
    "per_page": perPage,
    "total": total,
    "total_pages": totalPages,
  };
}
