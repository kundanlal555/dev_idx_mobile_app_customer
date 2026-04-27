// To parse this JSON data, do
//
//     final fileUploadModel = fileUploadModelFromJson(jsonString);

import 'dart:convert';

FileUploadModel fileUploadModelFromJson(String str) => FileUploadModel.fromJson(json.decode(str));

String fileUploadModelToJson(FileUploadModel data) => json.encode(data.toJson());

class FileUploadModel {
  String status;
  int statusCode;
  String message;
  List<int> data;

  FileUploadModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory FileUploadModel.fromJson(Map<String, dynamic> json) => FileUploadModel(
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
