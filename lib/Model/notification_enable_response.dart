// To parse this JSON data, do
//
//     final notificationEnableResponseModel = notificationEnableResponseModelFromJson(jsonString);

import 'dart:convert';

NotificationEnableResponseModel notificationEnableResponseModelFromJson(String str) => NotificationEnableResponseModel.fromJson(json.decode(str));

String notificationEnableResponseModelToJson(NotificationEnableResponseModel data) => json.encode(data.toJson());

class NotificationEnableResponseModel {
  String status;
  int statusCode;
  String message;
  NotificationModel data;

  NotificationEnableResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory NotificationEnableResponseModel.fromJson(Map<String, dynamic> json) => NotificationEnableResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: NotificationModel.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": data.toJson(),
  };
}

class NotificationModel {
  bool notificationsEnabled;

  NotificationModel({
    required this.notificationsEnabled,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
    notificationsEnabled: json["notifications_enabled"],
  );

  Map<String, dynamic> toJson() => {
    "notifications_enabled": notificationsEnabled,
  };
}
