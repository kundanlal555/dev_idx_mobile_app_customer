// To parse this JSON data, do
//
//     final chatMemberListModel = chatMemberListModelFromJson(jsonString);

import 'dart:convert';

ChatMemberListModel chatMemberListModelFromJson(String str) =>
    ChatMemberListModel.fromJson(json.decode(str));

String chatMemberListModelToJson(ChatMemberListModel data) =>
    json.encode(data.toJson());

class ChatMemberListModel {
  String status;
  int statusCode;
  String message;
  List<ChatMemberModel> data;
  Page? page;
  int hasArchivedChats;
  int pinnedCount;

  ChatMemberListModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.page,
    required this.hasArchivedChats,
    required this.pinnedCount,
  });

  factory ChatMemberListModel.fromJson(Map<String, dynamic> json) =>
      ChatMemberListModel(
        status: json["status"],
        statusCode: json["status_code"],
        message: json["message"],
        data: List<ChatMemberModel>.from(
          json["data"].map((x) => ChatMemberModel.fromJson(x)),
        ),
        page: Page.fromJson(json["page"]),
        hasArchivedChats: json["hasArchivedChats"],
        pinnedCount: json["pinned_count"],
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "page": page?.toJson(),
    "pinned_count": pinnedCount,
    "hasArchivedChats": hasArchivedChats,
  };
}

class ChatMemberModel {
  int? id;
  bool? isGroup;
  int? senderId;
  int? receiverId;
  int? chatGroupId;
  DateTime? lastActivity;
  int? isReminder;
  int? isEditReminder;
  Group? group;
  Receiver? sender;
  Receiver? receiver;
  UserPreferences? userPreferences;
  List<Message> messages;
  bool isSelectMember = false;
  bool isOnline = false;
  DateTime? nextReminderAt;
  int ?isLeftGroup;
  int? unreadCount;

  ChatMemberModel({
    this.id,
    required this.isGroup,
    required this.senderId,
    required this.receiverId,
    required this.chatGroupId,
    required this.lastActivity,
    required this.group,
    required this.sender,
    required this.receiver,
    required this.userPreferences,
    required this.messages,
    this.unreadCount,
    this.isEditReminder,
    this.isReminder,
    this.nextReminderAt,
    this.isLeftGroup,
  });

  factory ChatMemberModel.fromJson(
      Map<String, dynamic> json,
      ) => ChatMemberModel(
    id: json["id"],
    isGroup: json["is_group"],
    senderId: json["sender_id"],
    receiverId: json["receiver_id"],
    chatGroupId: json["chat_group_id"],
    lastActivity:
    json["last_activity"] == null
        ? null
        : DateTime.parse(json["last_activity"]),
    group: json["group"] == null ? null : Group.fromJson(json["group"]),
    sender: json["sender"] == null ? null : Receiver.fromJson(json["sender"]),
    receiver:
    json["receiver"] == null ? null : Receiver.fromJson(json["receiver"]),
    userPreferences:
    json["user_preferences"] == null
        ? UserPreferences(
      isArchived: false,
      isBlocked: false,
      isMuted: false,
      pinned: false,
      starred: false,
    )
        : UserPreferences.fromJson(json["user_preferences"]),
    messages:
    json["messages"] == null
        ? []
        : List<Message>.from(
      json["messages"].map((x) => Message.fromJson(x)),
    ),
    isReminder: json["is_reminder"] ?? 0,
    isEditReminder: json["is_edit_reminder"] ?? 0,
    nextReminderAt:
    json["next_reminder_at"] == null || json["next_reminder_at"] == 0
        ? null
        : DateTime.parse(json["next_reminder_at"]),
    unreadCount: json["unread_count"] ?? 0,
    isLeftGroup: json["is_left"] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "is_group": isGroup,
    "sender_id": senderId,
    "receiver_id": receiverId,
    "chat_group_id": chatGroupId,
    "last_activity": lastActivity?.toIso8601String(),
    "group": group?.toJson(),
    "sender": sender?.toJson(),
    "receiver": receiver?.toJson(),
    "user_preferences": userPreferences?.toJson(),
    "is_reminder": isReminder,
    "messages": List<dynamic>.from(messages.map((x) => x.toJson())),
    "isEditReminder": isEditReminder,
    "unread_count": unreadCount,
    "is_left": isLeftGroup,
  };
}

class Message {
  int id;
  int chatId;
  int senderId;
  String messageType;
  String content;
  dynamic file;
  DateTime createdAt;
  Receiver ?sender;
  dynamic fileData;
  int? count;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.messageType,
    required this.content,
    required this.file,
    required this.createdAt,
    this.sender,
    required this.fileData,
    this.count,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json["id"],
    chatId: json["chat_id"],
    senderId: json["sender_id"]??0,
    messageType: json["message_type"],
    content: json["content"] ?? "",
    file: json["file"],
    createdAt: DateTime.parse(json["created_at"]),
    sender: json["sender"]==null?null:Receiver.fromJson(json["sender"]),
    fileData: json["file_data"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "chat_id": chatId,
    "sender_id": senderId,
    "message_type": messageType,
    "content": content,
    "file": file,
    "created_at": createdAt.toIso8601String(),
    "sender": sender?.toJson(),
    "file_data": fileData,
  };
}

class Receiver {
  int id;
  String firstName;
  String lastName;
  String username;
  ImageFile? imageFile;
  String? presenceStatus;

  Receiver({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    this.imageFile,
    this.presenceStatus,
  });

  factory Receiver.fromJson(Map<String, dynamic> json) => Receiver(
    id: json["id"],
    firstName: json["first_name"],
    lastName: json["last_name"] ?? "",
    username: json["username"] ?? "",
    imageFile:
    json["image_file"] == null
        ? null
        : ImageFile.fromJson(json["image_file"]),
    presenceStatus: json["presence_status"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "username": username,
    "image_file": imageFile?.toJson(),
    "presence_status": presenceStatus,
  };
}

class ImageFile {
  int id;
  String fileName;
  String fileUrl;

  ImageFile({required this.id, required this.fileName, required this.fileUrl});

  factory ImageFile.fromJson(Map<String, dynamic> json) => ImageFile(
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
  int limit;
  int offset;
  int count;

  Page({required this.limit, required this.offset, required this.count});

  factory Page.fromJson(Map<String, dynamic> json) =>
      Page(limit: json["limit"]??json["per_page_record"]??"", offset: json["offset"]??0, count: json["count"]??json["total_records"]);

  Map<String, dynamic> toJson() => {
    "limit": limit,
    "offset": offset,
    "count": count,
  };
}

class Group {
  int id;
  String name;
  dynamic groupIcon;
  List<Member> members;
  GroupIconFile? groupIconFile;

  Group({
    required this.id,
    required this.name,
    required this.groupIcon,
    required this.members,
    this.groupIconFile,
  });

  factory Group.fromJson(Map<String, dynamic> json) => Group(
    id: json["id"],
    name: json["name"],
    groupIcon: json["group_icon"],
    members: List<Member>.from(json["members"].map((x) => Member.fromJson(x))),
    groupIconFile:
    json["group_icon_file"] == null
        ? null
        : GroupIconFile.fromJson(json["group_icon_file"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "group_icon": groupIcon,
    "members": List<dynamic>.from(members.map((x) => x.toJson())),
    "group_icon_file": groupIconFile?.toJson(),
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

class Member {
  int userId;
  bool isAdmin;

  Member({required this.userId, required this.isAdmin});

  factory Member.fromJson(Map<String, dynamic> json) =>
      Member(userId: json["user_id"], isAdmin: json["is_admin"]);

  Map<String, dynamic> toJson() => {"user_id": userId, "is_admin": isAdmin};
}

class UserPreferences {
  bool? isArchived;
  bool? isMuted;
  bool? isBlocked;
  bool? starred;
  bool? pinned;

  UserPreferences({
    this.isArchived,
    this.isMuted,
    this.isBlocked,
    this.starred,
    this.pinned,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      UserPreferences(
        isArchived: json["is_archived"],
        isMuted: json["is_muted"],
        isBlocked: json["is_blocked"],
        starred: json["starred"],
        pinned: json["pinned"],
      );

  Map<String, dynamic> toJson() => {
    "is_archived": isArchived,
    "is_muted": isMuted,
    "is_blocked": isBlocked,
    "starred": starred,
    "pinned": pinned,
  };
}
