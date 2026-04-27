import '../AppUtils/app_export_file.dart';
import 'dart:convert';

PropertyResponseModel propertyResponseModelFromJson(String str) =>
    PropertyResponseModel.fromJson(json.decode(str));

String propertyResponseModelToJson(PropertyResponseModel data) =>
    json.encode(data.toJson());

class PropertyResponseModel {
  String status;
  int statusCode;
  String message;
  List<PropertyModel> data;
  // Meta meta;

  PropertyResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    // required this.meta,
  });

  factory PropertyResponseModel.fromJson(Map<String, dynamic> json) =>
      PropertyResponseModel(
        status: json["status"],
        statusCode: json["status_code"],
        message: json["message"],
          // meta: Meta.fromJson(json["meta"]),
        data: List<PropertyModel>.from(
          json["data"].map((x) => PropertyModel.fromJson(x)),
        ),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    // "meta": meta.toJson(),
    "data": List<dynamic>.from(data.map((x) => x.toJson())),

  };
}

class Meta {
  int ?page;
  int?perPage;
  int?  total;
  int ?totalPages;

  Meta({
    this.page,
    this.perPage,
    this.total,
    this.totalPages,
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

