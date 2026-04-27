// To parse this JSON data, do
//
//     final inviteMemberModel = inviteMemberModelFromJson(jsonString);

import 'dart:convert';

InviteMemberModel inviteMemberModelFromJson(String str) => InviteMemberModel.fromJson(json.decode(str));

String inviteMemberModelToJson(InviteMemberModel data) => json.encode(data.toJson());

class InviteMemberModel {
  String status;
  int statusCode;
  String message;
  String data;

  InviteMemberModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory InviteMemberModel.fromJson(Map<String, dynamic> json) => InviteMemberModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: json["data"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": data,
  };
}
