// To parse this JSON data, do
//
//     final authSignResponseModel = authSignResponseModelFromJson(jsonString);

import 'dart:convert';

import 'login_response_model.dart';

AuthSignResponseModel authSignResponseModelFromJson(String str) => AuthSignResponseModel.fromJson(json.decode(str));

String authSignResponseModelToJson(AuthSignResponseModel data) => json.encode(data.toJson());

class AuthSignResponseModel {
  String status;
  int statusCode;
  String message;
  Data data;
  List<Authpref> authprefs;

  AuthSignResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.authprefs,
  });

  factory AuthSignResponseModel.fromJson(Map<String, dynamic> json) => AuthSignResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: Data.fromJson(json["data"]),
    authprefs: List<Authpref>.from(json["authprefs"].map((x) => Authpref.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": data.toJson(),
    "authprefs": List<dynamic>.from(authprefs.map((x) => x.toJson())),
  };
}



class Data {
  int ?referrerUserId;
  int companyId;
  int agentId;

  Data({
     this.referrerUserId,
    required this.companyId,
    required this.agentId,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    referrerUserId: json["referrer_user_id"]??0,
    companyId: json["company_id"],
    agentId: json["agent_id"],
  );

  Map<String, dynamic> toJson() => {
    "referrer_user_id": referrerUserId,
    "company_id": companyId,
    "agent_id": agentId,
  };
}
