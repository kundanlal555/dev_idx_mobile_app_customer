// To parse this JSON data, do
//
//     final generateLinkResponseModel = generateLinkResponseModelFromJson(jsonString);

import 'dart:convert';

GenerateLinkResponseModel generateLinkResponseModelFromJson(String str) => GenerateLinkResponseModel.fromJson(json.decode(str));

String generateLinkResponseModelToJson(GenerateLinkResponseModel data) => json.encode(data.toJson());

class GenerateLinkResponseModel {
  String status;
  int statusCode;
  String message;
  Data data;

  GenerateLinkResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory GenerateLinkResponseModel.fromJson(Map<String, dynamic> json) => GenerateLinkResponseModel(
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
  String encryptedUrl;

  Data({
    required this.encryptedUrl,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    encryptedUrl: json["encrypted_url"],
  );

  Map<String, dynamic> toJson() => {
    "encrypted_url": encryptedUrl,
  };
}
