// To parse this JSON data, do
//
//     final reminderResponseModel = reminderResponseModelFromJson(jsonString);

import 'dart:convert';

ReminderResponseModel reminderResponseModelFromJson(String str) => ReminderResponseModel.fromJson(json.decode(str));

String reminderResponseModelToJson(ReminderResponseModel data) => json.encode(data.toJson());

class ReminderResponseModel {
  String status;
  int statusCode;
  String message;
  Data data;

  ReminderResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory ReminderResponseModel.fromJson(Map<String, dynamic> json) => ReminderResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": data.toJson(),
  };
}

class Data {
  int id;
  int userId;
  int chatId;
  String title;
  String notes;
  DateTime reminderAt;
  String timezone;
  String status;
  String tag;

  Data({
    required this.id,
    required this.userId,
    required this.chatId,
    required this.title,
    required this.notes,
    required this.reminderAt,
    required this.timezone,
    required this.status,
    required  this.tag
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    userId: json["user_id"],
    chatId: int.parse(json["chat_id"].toString()),
    title: json["title"],
    notes: json["notes"],
    reminderAt: DateTime.parse(json["reminder_at"]),
    timezone: json["timezone"],
    status: json["status"],
      tag:json["tag"]
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "chat_id": chatId,
    "title": title,
    "notes": notes,
    "reminder_at": reminderAt.toIso8601String(),
    "timezone": timezone,
    "status": status,
    "tag":tag
  };
}
