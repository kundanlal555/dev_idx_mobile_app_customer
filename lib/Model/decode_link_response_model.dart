// To parse this JSON data, do
//
//     final decodeLinkResponseModel = decodeLinkResponseModelFromJson(jsonString);

import 'dart:convert';

DecodeLinkResponseModel decodeLinkResponseModelFromJson(String str) => DecodeLinkResponseModel.fromJson(json.decode(str));

String decodeLinkResponseModelToJson(DecodeLinkResponseModel data) => json.encode(data.toJson());

class DecodeLinkResponseModel {
  String status;
  int statusCode;
  String message;
  Data data;

  DecodeLinkResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory DecodeLinkResponseModel.fromJson(Map<String, dynamic> json) => DecodeLinkResponseModel(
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
  int userId;
  int companyId;
  int agentId;

  Data({
    required this.userId,
    required this.companyId,
    required this.agentId,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    userId: json["user_id"],
    companyId: json["company_id"],
    agentId: json["agent_id"],
  );

  Map<String, dynamic> toJson() => {
    "user_id": userId,
    "company_id": companyId,
    "agent_id": agentId,
  };
}
