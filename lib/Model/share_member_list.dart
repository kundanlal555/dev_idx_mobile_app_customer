// To parse this JSON data, do
//
//     final shareMemberModelList = shareMemberModelListFromJson(jsonString);

import 'dart:convert';

ShareMemberModelList shareMemberModelListFromJson(String str) => ShareMemberModelList.fromJson(json.decode(str));

String shareMemberModelListToJson(ShareMemberModelList data) => json.encode(data.toJson());

class ShareMemberModelList {
  String status;
  int statusCode;
  String message;
  List<ShareMemberModel> data;
  Page page;

  ShareMemberModelList({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.page,
  });

  factory ShareMemberModelList.fromJson(Map<String, dynamic> json) => ShareMemberModelList(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: List<ShareMemberModel>.from(json["data"].map((x) => ShareMemberModel.fromJson(x))),
    page: Page.fromJson(json["page"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "page": page.toJson(),
  };
}

class ShareMemberModel {
  int ?id;
  String? type;
  int? userId;
  String ?name;
  Image? image;
  String ?presenceStatus;
  DateTime ?lastSeen;
bool isCheck=false;
  ShareMemberModel({
     this.id,
    this.type,
     this.userId,
     this.name,
     this.image,
     this.presenceStatus,
     this.lastSeen,
  });

  factory ShareMemberModel.fromJson(Map<String, dynamic> json) => ShareMemberModel(
    id: json["id"],
    type: json["type"],
    userId: json["user_id"],
    name: json["name"],
    image: json["image"] == null ? null : Image.fromJson(json["image"]),
    presenceStatus: json["presence_status"],
    lastSeen: json["last_seen"]==null?null:DateTime.parse(json["last_seen"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "user_id": userId,
    "name": name,
    "image": image?.toJson(),
    "presence_status": presenceStatus,
    "last_seen": lastSeen?.toIso8601String(),
  };
}
class Image {
  int id;
  String fileName;
  String fileUrl;

  Image({
    required this.id,
    required this.fileName,
    required this.fileUrl,
  });

  factory Image.fromJson(Map<String, dynamic> json) => Image(
    id: json["id"],
    fileName: json["file_name"],
    fileUrl: json["file_url"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "file_name": fileName,
    "file_url": fileUrl,
  };
}

class Page {
  int pageNo;
  int perPageRecord;
  int totalRecords;

  Page({
    required this.pageNo,
    required this.perPageRecord,
    required this.totalRecords,
  });

  factory Page.fromJson(Map<String, dynamic> json) => Page(
    pageNo: json["page_no"],
    perPageRecord: json["per_page_record"],
    totalRecords: json["total_records"],
  );

  Map<String, dynamic> toJson() => {
    "page_no": pageNo,
    "per_page_record": perPageRecord,
    "total_records": totalRecords,
  };
}
