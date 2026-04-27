// To parse this JSON data, do
//
//     final callRequestsResponseModel = callRequestsResponseModelFromJson(jsonString);

import 'dart:convert';

CallRequestsResponseModel callRequestsResponseModelFromJson(String str) => CallRequestsResponseModel.fromJson(json.decode(str));

String callRequestsResponseModelToJson(CallRequestsResponseModel data) => json.encode(data.toJson());

class CallRequestsResponseModel {
  String status;
  int statusCode;
  String message;
  Meta meta;
  List<CallRequestsModel> data;

  CallRequestsResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.meta,
    required this.data,
  });

  factory CallRequestsResponseModel.fromJson(Map<String, dynamic> json) => CallRequestsResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    meta: Meta.fromJson(json["meta"]),
    data: List<CallRequestsModel>.from(json["data"].map((x) => CallRequestsModel.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "meta": meta.toJson(),
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class CallRequestsModel {
  int id;
  int companyId;
  int userId;
  int agentId;
  String intent;
  String contactMethod;
  String? phoneCountry;
  String? phone;
  String email;
  String? firstName;
  String? lastName;
  String? message;
  String? address;
  String? city;
  String? province;
  String? postalCode;
  String? lat;
  String? lng;
  DateTime? appointmentAt;
  DateTime? startTime;
  DateTime? endTime;
  dynamic reminder;
  dynamic time;
  String? displayTime;
  String status;
  DateTime createdAt;
  DateTime updatedAt;
  Agent user;
  Agent agent;

  CallRequestsModel({
    required this.id,
    required this.companyId,
    required this.userId,
    required this.agentId,
    required this.intent,
    required this.contactMethod,
    required this.phoneCountry,
    required this.phone,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.message,
    required this.address,
    required this.city,
    required this.province,
    required this.postalCode,
    required this.lat,
    required this.lng,
    required this.appointmentAt,
    required this.startTime,
    required this.endTime,
    required this.reminder,
    required this.time,
    required this.displayTime,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
    required this.agent,
  });

  factory CallRequestsModel.fromJson(Map<String, dynamic> json) => CallRequestsModel(
    id: json["id"],
    companyId: json["company_id"],
    userId: json["user_id"],
    agentId: json["agent_id"],
    intent: json["intent"],
    contactMethod: json["contact_method"],
    phoneCountry: json["phone_country"],
    phone: json["phone"],
    email: json["email"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    message: json["message"],
    address: json["address"],
    city: json["city"],
    province: json["province"],
    postalCode: json["postal_code"],
    lat: json["lat"],
    lng: json["lng"],
    appointmentAt: json["appointment_at"] == null ? null : DateTime.parse(json["appointment_at"]),
    startTime: json["start_time"] == null ? null : DateTime.parse(json["start_time"]),
    endTime: json["end_time"] == null ? null : DateTime.parse(json["end_time"]),
    reminder: json["reminder"],
    time: json["time"],
    displayTime: json["display_time"],
    status: json["status"],
    createdAt: DateTime.parse(json["createdAt"]),
    updatedAt: DateTime.parse(json["updatedAt"]),
    user: Agent.fromJson(json["user"]),
    agent: Agent.fromJson(json["agent"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "company_id": companyId,
    "user_id": userId,
    "agent_id": agentId,
    "intent": intent,
    "contact_method": contactMethod,
    "phone_country": phoneCountry,
    "phone": phone,
    "email": email,
    "first_name": firstName,
    "last_name": lastName,
    "message": message,
    "address": address,
    "city": city,
    "province": province,
    "postal_code": postalCode,
    "lat": lat,
    "lng": lng,
    "appointment_at": appointmentAt?.toIso8601String(),
    "start_time": startTime?.toIso8601String(),
    "end_time": endTime?.toIso8601String(),
    "reminder": reminder,
    "time": time,
    "display_time": displayTime,
    "status": status,
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
    "user": user.toJson(),
    "agent": agent.toJson(),
  };
}

class Agent {
  int id;
  String firstName;
  String lastName;

  Agent({
    required this.id,
    required this.firstName,
    required this.lastName,
  });

  factory Agent.fromJson(Map<String, dynamic> json) => Agent(
    id: json["id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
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
