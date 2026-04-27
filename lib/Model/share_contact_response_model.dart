// To parse this JSON data, do
//
//     final contactModelResponse = contactModelResponseFromJson(jsonString);

import 'dart:convert';

import 'package:idx_client_app/AppUtils/app_export_file.dart';

ContactModelResponse contactModelResponseFromJson(String str) =>
    ContactModelResponse.fromJson(json.decode(str));

String contactModelResponseToJson(ContactModelResponse data) =>
    json.encode(data.toJson());

class ContactModelResponse {
  String status;
  int statusCode;
  String message;
  List<ContactModel> data;
  Meta ? meta;

  ContactModelResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    this.meta
  });

  factory ContactModelResponse.fromJson(Map<String, dynamic> json) =>
      ContactModelResponse(
        status: json["status"],
        statusCode: json["status_code"],
        message: json["message"],
        meta: Meta.fromJson(json["meta"]),
        data: List<ContactModel>.from(

          json["data"].map((x) => ContactModel.fromJson(x)),
        ),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "meta": meta!.toJson(),
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class ContactModel {
  int ?id;
  String? name;
  int ?userId;
  String? email;
  String ?phoneNumber;
  String ?countryCode;
  DateTime? createdAt;
  DateTime ?updatedAt;
bool isSelectValue=false;
  ContactModel({
     this.id,
     this.name,
     this.userId,
     this.email,
     this.phoneNumber,
     this.countryCode,
     this.createdAt,
     this.updatedAt,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) => ContactModel(
    id: json["id"],
    name: json["name"]??"",
    userId: json["user_id"]??"",
    email: json["email"]??"",
    phoneNumber: json["phone_number"]??"",
    countryCode: json["country_code"]??"",
    createdAt:json["created_at"]==null?null: DateTime.parse(json["created_at"]),
    updatedAt:json["created_at"]==null?null: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "user_id": userId,
    "email": email,
    "phone_number": phoneNumber,
    "country_code": countryCode,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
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
