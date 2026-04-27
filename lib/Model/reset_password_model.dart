// To parse this JSON data, do
//
//     final resetPasswordModel = resetPasswordModelFromJson(jsonString);

import 'dart:convert';

ResetPasswordModel resetPasswordModelFromJson(String str) => ResetPasswordModel.fromJson(json.decode(str));

String resetPasswordModelToJson(ResetPasswordModel data) => json.encode(data.toJson());

class ResetPasswordModel {
  String status;
  int statusCode;
  String message;
  Data data;

  ResetPasswordModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory ResetPasswordModel.fromJson(Map<String, dynamic> json) => ResetPasswordModel(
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
  String passwordResetToken;
  int expiresInMinutes;

  Data({
    required this.passwordResetToken,
    required this.expiresInMinutes,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    passwordResetToken: json["password_reset_token"],
    expiresInMinutes: json["expires_in_minutes"],
  );

  Map<String, dynamic> toJson() => {
    "password_reset_token": passwordResetToken,
    "expires_in_minutes": expiresInMinutes,
  };
}
