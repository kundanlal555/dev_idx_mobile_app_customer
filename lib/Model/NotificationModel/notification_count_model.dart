// To parse this JSON data, do
//
//     final notificationCountResponse = notificationCountResponseFromJson(jsonString);

import 'dart:convert';

NotificationCountResponse notificationCountResponseFromJson(String str) => NotificationCountResponse.fromJson(json.decode(str));

String notificationCountResponseToJson(NotificationCountResponse data) => json.encode(data.toJson());

class NotificationCountResponse {
  String status;
  int statusCode;
  String message;
  NotificationCount data;

  NotificationCountResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory NotificationCountResponse.fromJson(Map<String, dynamic> json) => NotificationCountResponse(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: NotificationCount.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": data.toJson(),
  };
}

class NotificationCount {
  int unreadCount;

  NotificationCount({
    required this.unreadCount,
  });

  factory NotificationCount.fromJson(Map<String, dynamic> json) => NotificationCount(
    unreadCount: json["unread_count"]??0,
  );

  Map<String, dynamic> toJson() => {
    "unread_count": unreadCount,
  };
}
