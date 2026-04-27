// To parse this JSON data, do
//
//     final conversationResponseModel = conversationResponseModelFromJson(jsonString);

import 'dart:convert';

import 'conversation_model.dart';

ConversationResponseModel conversationResponseModelFromJson(String str) => ConversationResponseModel.fromJson(json.decode(str));

String conversationResponseModelToJson(ConversationResponseModel data) => json.encode(data.toJson());

class ConversationResponseModel {
  String status;
  int? statusCode;
  String message;
  List<ConversationModel> data;
  int perPageRecord;
  int pageNo;
  int totalRecords;

  ConversationResponseModel({
    required this.status,
     this.statusCode,
    required this.message,
    required this.data,
    required this.perPageRecord,
    required this.pageNo,
    required this.totalRecords,
  });

  factory ConversationResponseModel.fromJson(Map<String, dynamic> json) => ConversationResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: List<ConversationModel>.from(json["data"].map((x) => ConversationModel.fromJson(x))),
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




