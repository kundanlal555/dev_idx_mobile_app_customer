// To parse this JSON data, do
//
//     final forwardMemberResponse = forwardMemberResponseFromJson(jsonString);

import 'dart:convert';

ForwardMemberResponse forwardMemberResponseFromJson(String str) => ForwardMemberResponse.fromJson(json.decode(str));

String forwardMemberResponseToJson(ForwardMemberResponse data) => json.encode(data.toJson());

class ForwardMemberResponse {
  String status;
  int statusCode;
  String message;
  List<Datum> data;
  Page page;

  ForwardMemberResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.page,
  });

  factory ForwardMemberResponse.fromJson(Map<String, dynamic> json) => ForwardMemberResponse(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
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

class Datum {
  int ?id;
  String? type;
  int? userId;
  String? name;
  Image ?image;
  String ?presenceStatus;
  dynamic lastSeen;
bool isSelectMember=false;
  Datum({
     this.id,
     this.type,
     this.userId,
     this.name,
     this.image,
     this.presenceStatus,
     this.lastSeen,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    type: json["type"],
    userId: json["user_id"],
    name: json["name"],
    image: json["image"]==null?null:Image.fromJson(json["image"]),
    presenceStatus: json["presence_status"],
    lastSeen: json["last_seen"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "user_id": userId,
    "name": name,
    "image": image!.toJson(),
    "presence_status": presenceStatus,
    "last_seen": lastSeen,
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
