// To parse this JSON data, do
//
//     final attendeesListResponseModel = attendeesListResponseModelFromJson(jsonString);

import 'dart:convert';

AttendeesListResponseModel attendeesListResponseModelFromJson(String str) => AttendeesListResponseModel.fromJson(json.decode(str));

String attendeesListResponseModelToJson(AttendeesListResponseModel data) => json.encode(data.toJson());

class AttendeesListResponseModel {
  String status;
  int statusCode;
  String message;
  List<AttendeesListModel> data;

  AttendeesListResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory AttendeesListResponseModel.fromJson(Map<String, dynamic> json) => AttendeesListResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: List<AttendeesListModel>.from(json["data"].map((x) => AttendeesListModel.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AttendeesListModel {
  int id;
  String firstName;
  String lastName;
  String? name;
  String? username;

  AttendeesListModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.username,
  });

  factory AttendeesListModel.fromJson(Map<String, dynamic> json) => AttendeesListModel(
    id: json["id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    name: json["name"],
    username: json["username"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "name": name,
    "username": username,
  };
}
