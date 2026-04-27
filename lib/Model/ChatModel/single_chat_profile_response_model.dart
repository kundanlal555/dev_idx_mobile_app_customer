// To parse this JSON data, do
//
//     final singleChatProfileResponse = singleChatProfileResponseFromJson(jsonString);

import 'dart:convert';

import 'chat_member_list_model.dart';

SingleChatProfileResponse singleChatProfileResponseFromJson(String str) =>
    SingleChatProfileResponse.fromJson(json.decode(str));

String singleChatProfileResponseToJson(SingleChatProfileResponse data) =>
    json.encode(data.toJson());

class SingleChatProfileResponse {
  String status;
  String message;
  int statusCode;
  SingleChatProfileModel? data;
  List<Group> groups;
  bool isTimestampAllowed;
  ChatUserPreference chatUserPreference;
  List<GroupMember>? groupMembers;
  GroupDetails? groupDetails;
  bool? reminder;

  SingleChatProfileResponse({
    required this.status,
    required this.message,
    required this.statusCode,
    this.data,
    required this.groups,
    required this.isTimestampAllowed,
    required this.chatUserPreference,
    this.groupMembers,
    this.groupDetails,
    this.reminder,
  });

  factory SingleChatProfileResponse.fromJson(Map<String, dynamic> json) =>
      SingleChatProfileResponse(
        status: json["status"],
        message: json["message"],
        statusCode: json["status_code"],
        data:
            json["data"] == null
                ? null
                : SingleChatProfileModel.fromJson(json["data"]),
        groups: List<Group>.from(json["groups"].map((x) => Group.fromJson(x))),
        isTimestampAllowed: json["is_timestamp_allowed"],
        chatUserPreference: ChatUserPreference.fromJson(
          json["Chat_user_preference"],
        ),
        groupMembers: List<GroupMember>.from(
          json["group_members"].map((x) => GroupMember.fromJson(x)),
        ),
        groupDetails:
            json["group_details"] == null
                ? null
                : GroupDetails.fromJson(json["group_details"]),
        reminder: json["reminder"] ?? false,
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "status_code": statusCode,
    "data": data!.toJson(),
    "groups": List<dynamic>.from(groups.map((x) => x.toJson())),
    "is_timestamp_allowed": isTimestampAllowed,
    "Chat_user_preference": chatUserPreference.toJson(),
    "group_members": List<dynamic>.from(groupMembers!.map((x) => x.toJson())),
    "group_details": groupDetails!.toJson(),
    "reminder": reminder,
  };
}

class ChatUserPreference {
  bool isMuted;
  bool starred;
  bool is_blocked;

  ChatUserPreference({
    required this.isMuted,
    required this.starred,
    required this.is_blocked,
  });

  factory ChatUserPreference.fromJson(Map<String, dynamic> json) =>
      ChatUserPreference(
        isMuted: json["is_muted"],
        starred: json["starred"],
        is_blocked: json["is_blocked"],
      );

  Map<String, dynamic> toJson() => {
    "is_muted": isMuted,
    "starred": starred,
    "is_blocked": is_blocked,
  };
}

class SingleChatProfileModel {
  int id;
  String firstName;
  String lastName;
  String email;
  String? phone;
  String? countryCode;
  String? address;
  ImageFile? imageFile;
  int rating;
  List<String> tags;

  SingleChatProfileModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.countryCode,
    this.address,
    required this.imageFile,
    required this.rating,
    required this.tags,
  });

  factory SingleChatProfileModel.fromJson(Map<String, dynamic> json) =>
      SingleChatProfileModel(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        countryCode: json["country_code"],
        address: json["address"],
        imageFile:
        json["image_file"] == null
            ? null
            : ImageFile.fromJson(json["image_file"]),
        rating: json["rating"],
        tags: List<String>.from(json["tags"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "email": email,
    "phone": phone,
    "country_code": countryCode,
    "address": address,
    "image_file": imageFile?.toJson(),
    "rating": rating,
    "tags": List<dynamic>.from(tags.map((x) => x)),
  };
}

class GroupMember {
  int id;
  String firstName;
  String lastName;
  String? username;
  String? image;
  String presenceStatus;
  int isAdmin;
  bool isSelect=false;
  int? chatId;

  GroupMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.image,
    required this.presenceStatus,
    required this.isAdmin,
    this.chatId,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
    id: json["id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    username: json["username"],
    image: json["image"],
    presenceStatus: json["presence_status"],
    isAdmin: json["is_admin"],
    chatId: json["chat_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "username": username,
    "image": image,
    "presence_status": presenceStatus,
    "is_admin": isAdmin,
    "chat_id": chatId,
  };
}

class GroupDetails {
  int id;
  String name;

  dynamic groupIcon;
  String  groupIconFile;

  GroupDetails({
    required this.id,
    required this.name,
    required this.groupIcon,
    required this.groupIconFile,
  });

  factory GroupDetails.fromJson(Map<String, dynamic> json) => GroupDetails(
    id: json["id"],
    name: json["name"],
    groupIcon: json["group_icon"],
    groupIconFile:json["group_icon_file"]==null?"":

    json["group_icon_file"]["file_url"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "group_icon": groupIcon,
    "group_icon_file": groupIconFile,
  };
}

class Group {
  int id;
  String name;
  dynamic groupIcon;
  GroupIconFile? groupIconFile;
  Chat? chat;

  Group({
    required this.id,
    required this.name,
    required this.groupIcon,
    required this.groupIconFile,
    required this.chat,

  });

  factory Group.fromJson(Map<String, dynamic> json) => Group(
    id: json["id"],
    name: json["name"],
    groupIcon: json["group_icon"],

    chat: Chat.fromJson(json["chat"]),
    groupIconFile: json["group_icon_file"] == null ? null : GroupIconFile.fromJson(json["group_icon_file"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "group_icon": groupIcon,
    "group_icon_file": groupIconFile?.toJson(),
    "chat": chat!.toJson(),
  };
}

class Chat {
  int id;
  DateTime lastActivity;
  DateTime createdAt;

  Chat({required this.id, required this.lastActivity, required this.createdAt});

  factory Chat.fromJson(Map<String, dynamic> json) => Chat(
    id: json["id"],
    lastActivity: DateTime.parse(json["last_activity"]),
    createdAt: DateTime.parse(json["created_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "last_activity": lastActivity.toIso8601String(),
    "created_at": createdAt.toIso8601String(),
  };
}
class GroupIconFile {
  int id;
  String fileUrl;
  String fileName;
  dynamic fileSignature;
  String fileType;
  String publicId;

  GroupIconFile({
    required this.id,
    required this.fileUrl,
    required this.fileName,
    required this.fileSignature,
    required this.fileType,
    required this.publicId,
  });

  factory GroupIconFile.fromJson(Map<String, dynamic> json) => GroupIconFile(
    id: json["id"],
    fileUrl: json["file_url"],
    fileName: json["file_name"],
    fileSignature: json["file_signature"],
    fileType: json["file_type"],
    publicId: json["public_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "file_url": fileUrl,
    "file_name": fileName,
    "file_signature": fileSignature,
    "file_type": fileType,
    "public_id": publicId,
  };
}

