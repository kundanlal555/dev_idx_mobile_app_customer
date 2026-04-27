// To parse this JSON data, do
//
//     final messageResponseModel = messageResponseModelFromJson(jsonString);

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart' show LinkPreviewData;
// Add this field to your StatefulWidget's State class

MessageResponseModel messageResponseModelFromJson(String str) =>
    MessageResponseModel.fromJson(json.decode(str));

String messageResponseModelToJson(MessageResponseModel data) =>
    json.encode(data.toJson());

class MessageResponseModel {
  String status;
  int statusCode;
  String message;
  List<Datum> data;
  List<MessageModel> pinnedMessages;
  DateTime? lastSeen;
  bool isTimeStampAllowed;
  Meta meta;
  bool otherUserBlocked;
  bool userBlocked;

  MessageResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.pinnedMessages,
    this.lastSeen,
    required this.isTimeStampAllowed,
    required this.meta,
    required this.otherUserBlocked,
    required this.userBlocked,
  });

  factory MessageResponseModel.fromJson(Map<String, dynamic> json) =>
      MessageResponseModel(
        status: json["status"],
        statusCode: json["status_code"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        pinnedMessages:
            json["pinnedMessages"] == null
                ? []
                : List<MessageModel>.from(
                  json["pinnedMessages"].map((x) => MessageModel.fromJson(x)),
                ),
        lastSeen:
            json["last_seen"] == null
                ? null
                : DateTime.parse(json["last_seen"]),
        isTimeStampAllowed: json["is_timestamp_allowed"] ?? false,
        meta:
            json["meta"] == null
                ? Meta(page: 1, perPage: 1, total: 1, totalPages: 1)
                : Meta.fromJson(json["meta"]),
        otherUserBlocked: json["other_user_blocked"] ?? false,
        userBlocked: json["user_blocked"] ?? false,
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "pinnedMessages": List<dynamic>.from(pinnedMessages.map((x) => x.toJson())),
    "last_seen": lastSeen!.toIso8601String(),
    "is_timestamp_allowed": isTimeStampAllowed,
    "meta": meta.toJson(),
    "other_user_blocked": otherUserBlocked,
    "user_blocked": userBlocked,
  };
}

class Datum {
  String label;
  List<MessageModel> messages;

  Datum({required this.label, required this.messages});

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    label: json["label"],
    messages: List<MessageModel>.from(
      json["messages"].map((x) => MessageModel.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "label": label,
    "messages": List<dynamic>.from(messages.map((x) => x.toJson())),
  };
}

class MessageModel {
  int id;
  int chatId;
  int senderId;
  String senderKind;
  dynamic visitorId;
  String messageType;

  LinkPreviewData? linkPreviewData;
  String content;
  dynamic file;
  DateTime createdAt;
  dynamic replyToMessageId;
  dynamic forwardedFromMessageId;
  bool edited;
  dynamic lat;
  dynamic lng;
  List<Reaction>? reactions;
  Sender sender;
  GlobalKey? messageKey; // ✅ Required for ensureVisible
  dynamic visitor;
  FileData? fileData;
  ReplyTo? replyTo;
  int? isPinned;
  int? isStarred;
  List<Contact>? contacts;
  bool isHighLight = false;
  UserRequestDocument? userRequestDocument;
  Property? property;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderKind,
    required this.visitorId,
    required this.messageType,
    required this.content,
    required this.file,
    required this.createdAt,
    required this.replyToMessageId,
    required this.forwardedFromMessageId,
    required this.edited,
    required this.lat,
    required this.lng,
    this.reactions,
    required this.sender,
    required this.visitor,

    this.replyTo,
    this.isPinned,
    this.isStarred,
    this.contacts,
    this.fileData,
    this.userRequestDocument,
    this.property,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: json["id"],
    chatId: json["chat_id"],
    senderId: int.parse(json["sender_id"].toString()),
    senderKind: json["sender_kind"],
    visitorId: json["visitor_id"],
    messageType: json["message_type"],
    content: json["content"] ?? "",
    file: json["file"],
    createdAt: DateTime.parse(json["created_at"]),
    replyToMessageId: json["reply_to_message_id"],
    forwardedFromMessageId: json["forwarded_from_message_id"],
    edited: json["edited"],
    lat: json["lat"],
    lng: json["lng"],
    reactions:
        json["reactions"] == null
            ? []
            : List<Reaction>.from(
              json["reactions"].map((x) => Reaction.fromJson(x)),
            ),
    sender: Sender.fromJson(json["sender"]),
    fileData:
        json["file_data"] == null ? null : FileData.fromJson(json["file_data"]),
    visitor: json["visitor"],

    isPinned: json["is_pinned"],
    isStarred: json["is_starred"],
    contacts:
        json["contacts"] == null
            ? []
            : List<Contact>.from(
              json["contacts"].map((x) => Contact.fromJson(x)),
            ),
    replyTo:
        json["reply_to"] == null ? null : ReplyTo.fromJson(json["reply_to"]),

    userRequestDocument:
        json["user_request_document"] == null
            ? null
            : UserRequestDocument.fromJson(json["user_request_document"]),
    property:
        json["property"] == null ? null : Property.fromJson(json["property"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "chat_id": chatId,
    "sender_id": senderId,
    "sender_kind": senderKind,
    "visitor_id": visitorId,
    "message_type": messageType,
    "content": content,
    "file": file,
    "created_at": createdAt.toIso8601String(),
    "reply_to_message_id": replyToMessageId,
    "forwarded_from_message_id": forwardedFromMessageId,
    "edited": edited,
    "lat": lat,
    "lng": lng,
    "is_pinned": isPinned,
    "is_starred": isStarred,
    "reactions": List<dynamic>.from(reactions!.map((x) => x.toJson())),
    "sender": sender.toJson(),
    "visitor": visitor,
    "file_data": fileData?.toJson(),
    "reply_to": replyTo!.toJson(),
    "contacts": List<dynamic>.from(contacts!.map((x) => x.toJson())),
    "user_request_document": userRequestDocument?.toJson(),
    "property": property?.toJson(),
  };
}

class Sender {
  int id;
  String firstName;
  String lastName;
  String? username;
  dynamic imageFile;

  Sender({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.imageFile,
  });

  factory Sender.fromJson(Map<String, dynamic> json) => Sender(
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

class ReplyTo {
  int? id;
  int? chatId;
  int? senderId;
  String? senderKind;
  dynamic visitorId;
  String? messageType;
  String? content;
  dynamic file;
  DateTime? createdAt;
  int? replyToMessageId;
  Sender? sender;
  dynamic visitor;
  FileData? fileData;

  ReplyTo({
    this.id,
    this.chatId,
    this.senderId,
    this.senderKind,
    this.visitorId,
    this.messageType,
    this.content,
    this.file,
    this.createdAt,
    this.replyToMessageId,
    this.sender,
    this.visitor,
    this.fileData,
  });

  factory ReplyTo.fromJson(Map<String, dynamic> json) => ReplyTo(
    id: json["id"],
    chatId: json["chat_id"],
    senderId: json["sender_id"],
    senderKind: json["sender_kind"],
    visitorId: json["visitor_id"],
    messageType: json["message_type"],
    content: json["content"],
    file: json["file"],
    createdAt: DateTime.parse(json["created_at"]),
    replyToMessageId: json["reply_to_message_id"],
    sender: Sender.fromJson(json["sender"]),
    visitor: json["visitor"],
    fileData:
        json["file_data"] == null ? null : FileData.fromJson(json["file_data"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "chat_id": chatId,
    "sender_id": senderId,
    "sender_kind": senderKind,
    "visitor_id": visitorId,
    "message_type": messageType,
    "content": content,
    "file": file,
    "created_at": createdAt!.toIso8601String(),
    "reply_to_message_id": replyToMessageId,
    "sender": sender!.toJson(),
    "visitor": visitor,
    "file_data": fileData?.toJson(),
  };
}

class Reaction {
  int id;
  String reactionType;
  int userId;
  DateTime createdAt;
  User user;

  Reaction({
    required this.id,
    required this.reactionType,
    required this.userId,
    required this.createdAt,
    required this.user,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) => Reaction(
    id: json["id"],
    reactionType: json["reaction_type"],
    userId: json["user_id"],
    createdAt: DateTime.parse(json["created_at"]),
    user: User.fromJson(json["user"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "reaction_type": reactionType,
    "user_id": userId,
    "created_at": createdAt.toIso8601String(),
    "user": user.toJson(),
  };
}

class User {
  int id;
  String firstName;
  String lastName;

  User({required this.id, required this.firstName, required this.lastName});

  factory User.fromJson(Map<String, dynamic> json) => User(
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

class Contact {
  int id;
  int messageId;
  int contactId;
  String name;
  String phone;
  String email;

  Contact({
    required this.id,
    required this.messageId,
    required this.contactId,
    required this.name,
    required this.phone,
    required this.email,
  });

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    id: json["id"],
    messageId: json["message_id"],
    contactId: json["contact_id"],
    name: json["name"],
    phone: json["phone"] ?? "",
    email: json["email"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "message_id": messageId,
    "contact_id": contactId,
    "name": name,
    "phone": phone,
    "email": email,
  };
}

class FileData {
  int id;
  String fileName;
  String fileUrl;
  String? fileType;

  FileData({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    this.fileType,
  });

  factory FileData.fromJson(Map<String, dynamic> json) => FileData(
    id: json["id"],
    fileName: json["file_name"],
    fileUrl: json["file_url"],
    fileType: json["file_type"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "file_name": fileName,
    "file_url": fileUrl,
    "file_type": fileType,
  };
}

class UserRequestDocument {
  int id;
  int messageId;
  DateTime createdAt;
  DateTime updatedAt;
  List<UserRequestDocumentItem> userRequestDocumentItems;

  UserRequestDocument({
    required this.id,
    required this.messageId,
    required this.createdAt,
    required this.updatedAt,
    required this.userRequestDocumentItems,
  });

  factory UserRequestDocument.fromJson(Map<String, dynamic> json) =>
      UserRequestDocument(
        id: json["id"],
        messageId: json["message_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        userRequestDocumentItems: List<UserRequestDocumentItem>.from(
          json["user_request_document_items"].map(
            (x) => UserRequestDocumentItem.fromJson(x),
          ),
        ),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "message_id": messageId,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "user_request_document_items": List<dynamic>.from(
      userRequestDocumentItems.map((x) => x.toJson()),
    ),
  };
}

class UserRequestDocumentItem {
  int id;
  int requestDocumentId;
  dynamic documentTypeId;
  int? companyDocTypeId;
  String documentLabel;
  String status;
  DateTime createdAt;
  DateTime updatedAt;
  bool isCheck = false;
  UserRequestDocumentItemFile? userRequestDocumentItemFile;

  UserRequestDocumentItem({
    required this.id,
    required this.requestDocumentId,
    required this.documentTypeId,
    this.companyDocTypeId,
    required this.documentLabel,
    required this.status,
    required this.createdAt,
    required this.updatedAt,

    required this.userRequestDocumentItemFile,
  });

  factory UserRequestDocumentItem.fromJson(Map<String, dynamic> json) =>
      UserRequestDocumentItem(
        id: json["id"],
        requestDocumentId: json["request_document_id"] ?? 0,
        documentTypeId: json["document_type_id"],
        companyDocTypeId: json["company_doc_type_id"],
        documentLabel: json["document_label"] ?? "",
        status: json["status"] ?? "",
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        userRequestDocumentItemFile:
            json["user_request_document_item_file"] == null
                ? null
                : UserRequestDocumentItemFile.fromJson(
                  json["user_request_document_item_file"],
                ),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "request_document_id": requestDocumentId,
    "document_type_id": documentTypeId,
    "company_doc_type_id": companyDocTypeId,
    "document_label": documentLabel,
    "status": status,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "user_request_document_item_file": userRequestDocumentItemFile?.toJson(),
  };
}

class UserRequestDocumentItemFile {
  int id;
  int requestDocumentItemId;
  int fileId;
  String? rejectReason;
  DateTime? reviewedAt;
  String status;
  DateTime createdAt;
  DateTime updatedAt;
  FileData file;

  UserRequestDocumentItemFile({
    required this.id,
    required this.requestDocumentItemId,
    required this.fileId,
    required this.rejectReason,
    this.reviewedAt,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.file,
  });

  factory UserRequestDocumentItemFile.fromJson(Map<String, dynamic> json) =>
      UserRequestDocumentItemFile(
        id: json["id"],
        requestDocumentItemId: json["request_document_item_id"],
        fileId: json["file_id"],
        rejectReason: json["reject_reason"],
        reviewedAt:
            json["reviewed_at"] == null
                ? null
                : DateTime.parse(json["reviewed_at"]),
        status: json["status"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        file: FileData.fromJson(json["file"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "request_document_item_id": requestDocumentItemId,
    "file_id": fileId,
    "reject_reason": rejectReason,
    "reviewed_at": reviewedAt!.toIso8601String(),
    "status": status,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "file": file.toJson(),
  };
}

extension MessageModelCopyWith on MessageModel {
  MessageModel copyWith({
    int? id,
    int? chatId,
    int? senderId,
    String? senderKind,
    dynamic visitorId,
    String? messageType,
    String? content,
    dynamic file,
    DateTime? createdAt,
    dynamic replyToMessageId,
    dynamic forwardedFromMessageId,
    bool? edited,
    dynamic lat,
    dynamic lng,
    List<Reaction>? reactions,
    Sender? sender,
    dynamic visitor,
    GlobalKey? messageKey,
    FileData? fileData,
    ReplyTo? replyTo,
    int? isPinned,
    int? isStarred,
    List<Contact>? contacts,
    bool? isHighLight,
    UserRequestDocument? userRequestDocument, // ✅ KEY FIELD
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      senderKind: senderKind ?? this.senderKind,
      visitorId: visitorId ?? this.visitorId,
      messageType: messageType ?? this.messageType,
      content: content ?? this.content,
      file: file ?? this.file,
      createdAt: createdAt ?? this.createdAt,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      forwardedFromMessageId:
          forwardedFromMessageId ?? this.forwardedFromMessageId,
      edited: edited ?? this.edited,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      reactions: reactions ?? this.reactions,
      sender: sender ?? this.sender,
      visitor: visitor ?? this.visitor,
      fileData: fileData ?? this.fileData,
      replyTo: replyTo ?? this.replyTo,
      isPinned: isPinned ?? this.isPinned,
      isStarred: isStarred ?? this.isStarred,
      contacts: contacts ?? this.contacts,
      userRequestDocument:
          userRequestDocument ?? this.userRequestDocument, // ✅ KEY FIELD
    );
  }
}

class Property {
  int? id;
  int? beds;
  String? address;
  int? baths;
  String? price;
  String? lat;
  String? lng;
  String? squareFootage;
  int? propertyTypeId;
  List<MediaProperty>? media;
  String? mlsNumber;
  bool? like;

  Property({
    this.id,
    this.beds,
    this.address,
    this.baths,
    this.price,
    this.lat,
    this.lng,
    this.squareFootage,
    this.propertyTypeId,
    this.media,
    this.mlsNumber,
    this.like,
  });

  factory Property.fromJson(Map<String, dynamic> json) => Property(
    id: json["id"],
    beds: json["beds"],
    address: json["address"] ?? "",
    baths: json["baths"],
    price: json["price"],
    lat: json["lat"],
    lng: json["lng"],
    squareFootage: json["square_footage"],
    propertyTypeId: json["property_type_id"],
    mlsNumber: json["mls_number"],
    like: json["like"],
    media: List<MediaProperty>.from(
      json["media"].map((x) => MediaProperty.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "beds": beds,
    "address": address,
    "baths": baths,
    "price": price,
    "lat": lat,
    "lng": lng,
    "square_footage": squareFootage,
    "property_type_id": propertyTypeId,
    "mls_number": mlsNumber,
    "media": List<dynamic>.from(media!.map((x) => x.toJson())),
  };
}

class MediaProperty {
  int id;
  int fileId;
  FileData file;

  MediaProperty({required this.id, required this.fileId, required this.file});

  factory MediaProperty.fromJson(Map<String, dynamic> json) => MediaProperty(
    id: json["id"],
    fileId: json["file_id"],
    file: FileData.fromJson(json["file"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "file_id": fileId,
    "file": file.toJson(),
  };
}
