// To parse this JSON data, do
//
//     final referralCodeResponseModel = referralCodeResponseModelFromJson(jsonString);

import 'dart:convert';

ReferralCodeResponseModel referralCodeResponseModelFromJson(String str) => ReferralCodeResponseModel.fromJson(json.decode(str));

String referralCodeResponseModelToJson(ReferralCodeResponseModel data) => json.encode(data.toJson());

class ReferralCodeResponseModel {
  String status;
  int statusCode;
  String message;
  ReferralCodeModel data;

  ReferralCodeResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory ReferralCodeResponseModel.fromJson(Map<String, dynamic> json) => ReferralCodeResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: ReferralCodeModel.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": data.toJson(),
  };
}

class ReferralCodeModel {
  String referralCode;

  ReferralCodeModel({
    required this.referralCode,
  });

  factory ReferralCodeModel.fromJson(Map<String, dynamic> json) => ReferralCodeModel(
    referralCode: json["referral_code"],
  );

  Map<String, dynamic> toJson() => {
    "referral_code": referralCode,
  };
}
