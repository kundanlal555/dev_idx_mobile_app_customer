// To parse this JSON data, do
//
//     final documentResponseModel = documentResponseModelFromJson(jsonString);

import 'dart:convert';

DocumentResponseModel documentResponseModelFromJson(String str) => DocumentResponseModel.fromJson(json.decode(str));

String documentResponseModelToJson(DocumentResponseModel data) => json.encode(data.toJson());

class DocumentResponseModel {
  String status;
  int statusCode;
  String message;
  List<int> data;

  DocumentResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory DocumentResponseModel.fromJson(Map<String, dynamic> json) => DocumentResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: List<int>.from(json["data"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x)),
  };
}
