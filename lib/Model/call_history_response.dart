// To parse this JSON data, do
//
//     final callHistoryResponse = callHistoryResponseFromJson(jsonString);

import 'dart:convert';

CallHistoryResponse callHistoryResponseFromJson(String str) =>
    CallHistoryResponse.fromJson(json.decode(str));

String callHistoryResponseToJson(CallHistoryResponse data) =>
    json.encode(data.toJson());

class CallHistoryResponse {
  String status;
  int statusCode;
  String message;
  Meta meta;
  List<CallHistoryModel> data;

  CallHistoryResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.meta,
    required this.data,
  });

  factory CallHistoryResponse.fromJson(Map<String, dynamic> json) =>
      CallHistoryResponse(
        status: json["status"],
        statusCode: json["status_code"],
        message: json["message"],
        meta: Meta.fromJson(json["meta"]),
        data: List<CallHistoryModel>.from(
            json["data"].map((x) => CallHistoryModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() =>
      {
        "status": status,
        "status_code": statusCode,
        "message": message,
        "meta": meta.toJson(),
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class CallHistoryModel {
  int ?id;
  String ?callType;
  String ?status;
  DateTime? startedAt;
  DateTime ?endedAt;
  DateTime ? createdAt;
  int ?duration;
  bool ?isGroup;
  int ?chatId;
  int ? chatGroupId;
  int ?initiatedBy;
  bool ?isOutgoing;
  List<Participant>? participants;


  CallHistoryModel({
    this.id,
    this.callType,
    this.status,
    this.startedAt,
    this.endedAt,
    this.duration,
    this.isGroup,
    this.chatId,
    this.chatGroupId,
    this.initiatedBy,
    this.isOutgoing,
    this.participants,
    this.createdAt,
  });

  factory CallHistoryModel.fromJson(Map<String, dynamic> json) =>
      CallHistoryModel(
        id: json["id"],
        callType: json["call_type"],
        status: json["status"],
        startedAt: json["started_at"] == null ? null : DateTime.parse(
            json["started_at"]),
        endedAt: json["ended_at"] == null ? null : DateTime.parse(
            json["ended_at"]),
        duration: json["duration"],
        isGroup: json["is_group"]??false,
        createdAt: json["created_at"],
        chatId: json["chat_id"],
        chatGroupId: json["chat_group_id"],
        initiatedBy: json["initiated_by"],
        isOutgoing: json["is_outgoing"],
        participants: List<Participant>.from(
            json["participants"].map((x) => Participant.fromJson(x))),
      );

  Map<String, dynamic> toJson() =>
      {
        "id": id,
        "call_type": callType,
        "status": status,
        "started_at": startedAt?.toIso8601String(),
        "ended_at": endedAt!.toIso8601String(),
        "duration": duration,
        "is_group": isGroup,
        "chat_id": chatId,
        "created_at": createdAt,
        "chat_group_id": chatGroupId,
        "initiated_by": initiatedBy,
        "is_outgoing": isOutgoing,
        "participants": List<dynamic>.from(
            participants!.map((x) => x.toJson())),
      };
}

class Participant {
  int userId;
  String role;
  String status;
  String ?firstName;
  String ?lastName;

  Participant({
    required this.userId,
    required this.role,
    required this.status,
    this.firstName,
    this.lastName,
  });

  factory Participant.fromJson(Map<String, dynamic> json) =>
      Participant(
        userId: json["user_id"],
        role: json["role"],
        status: json["status"],
        firstName: json["first_name"] ?? "",
        lastName: json["last_name"] ?? "",
      );

  Map<String, dynamic> toJson() =>
      {
        "user_id": userId,
        "role": role,
        "status": status,
        "first_name": firstName,
        "last_name": lastName,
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

  factory Meta.fromJson(Map<String, dynamic> json) =>
      Meta(
        page: json["page"],
        perPage: json["per_page"],
        total: json["total"],
        totalPages: json["total_pages"],
      );

  Map<String, dynamic> toJson() =>
      {
        "page": page,
        "per_page": perPage,
        "total": total,
        "total_pages": totalPages,
      };
}
