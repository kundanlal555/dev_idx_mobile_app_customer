import 'media_model.dart';

class ConversationModel {
  int ?id;
  bool ?isGroup;
  int ?senderId;
  int ?receiverId;
  dynamic chatGroupId;
  bool ?isArchived;
  bool ?isBlocked;
  DateTime ?createdAt;
  DateTime ?updatedAt;
  Receiver ?sender;
  Receiver ?receiver;
  dynamic group;
  List<Message> ?messages;

  ConversationModel({
     this.id,
     this.isGroup,
     this.senderId,
     this.receiverId,
     this.chatGroupId,
     this.isArchived,
     this.isBlocked,
     this.createdAt,
     this.updatedAt,
     this.sender,
     this.receiver,
     this.group,
     this.messages,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        id: json["id"],
        isGroup: json["is_group"],
        senderId: json["sender_id"],
        receiverId: json["receiver_id"],
        chatGroupId: json["chat_group_id"],
        isArchived: json["is_archived"],
        isBlocked: json["is_blocked"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        sender: Receiver.fromJson(json["sender"]),
        receiver: Receiver.fromJson(json["receiver"]),
        group: json["group"],
        messages: List<Message>.from(
          json["messages"].map((x) => Message.fromJson(x)),
        ),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "is_group": isGroup,
    "sender_id": senderId,
    "receiver_id": receiverId,
    "chat_group_id": chatGroupId,
    "is_archived": isArchived,
    "is_blocked": isBlocked,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "sender": sender?.toJson(),
    "receiver": receiver?.toJson(),
    "group": group,
    "messages": List<dynamic>.from(messages!.map((x) => x.toJson())),
  };
}

class Message {
  int id;
  String content;
  DateTime createdAt;
  int senderId;
  Receiver sender;
  MediaModel? fileData;
  String? messageType;

  Message({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.senderId,
    required this.sender,
    this.fileData,
    this.messageType,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json["id"],
    content: json["content"],
    createdAt: DateTime.parse(json["created_at"]),
    senderId: json["sender_id"],
    sender: Receiver.fromJson(json["sender"]),
    fileData:json["file_data"]==null?null: MediaModel.fromJson(json["file_data"]),
    messageType: json["message_type"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "content": content,
    "created_at": createdAt.toIso8601String(),
    "sender_id": senderId,
    "sender": sender.toJson(),
    "file_data": fileData!.toJson(),
    "message_type": messageType,
  };
}

class Receiver {
  int ?id;
  String? firstName;
  String ?lastName;
  dynamic username;
  dynamic imageFile;

  Receiver({
     this.id,
     this.firstName,
     this.lastName,
     this.username,
     this.imageFile,
  });

  factory Receiver.fromJson(Map<String, dynamic> json) => Receiver(
    id: json["id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    username: json["username"],
    imageFile: json["image_file"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "username": username,
    "image_file": imageFile,
  };
}
