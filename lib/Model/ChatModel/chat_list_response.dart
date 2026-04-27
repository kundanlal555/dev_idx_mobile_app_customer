// To parse this JSON data, do
//
//     final chatResponseModel = chatResponseModelFromJson(jsonString);

import 'dart:convert';

import 'chat_model.dart';

ChatResponseModel chatResponseModelFromJson(String str) => ChatResponseModel.fromJson(json.decode(str));

String chatResponseModelToJson(ChatResponseModel data) => json.encode(data.toJson());

class ChatResponseModel {
  String status;
  int statusCode;
  String message;
  List<ChatModel> data;
  int perPageRecord;
  int pageNo;
  int totalRecords;

  ChatResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.perPageRecord,
    required this.pageNo,
    required this.totalRecords,
  });

  factory ChatResponseModel.fromJson(Map<String, dynamic> json) => ChatResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: List<ChatModel>.from(json["data"].map((x) => ChatModel.fromJson(x))),
    perPageRecord: json["per_page_record"],
    pageNo: json["page_no"],
    totalRecords: json["total_records"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "per_page_record": perPageRecord,
    "page_no": pageNo,
    "total_records": totalRecords,
  };
}


