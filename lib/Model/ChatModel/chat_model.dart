class ChatModel {
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
  String? countryCode;
  String? deviceName;
  String? deviceType;
  String? deviceToken;
  String? address;
  int ? chatId;
  ImageFile? imageFile;
  ImageFile? image;
  bool isSelect=false;
  String ? isOnline="offline";

  ChatModel({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.countryCode,
    this.deviceName,
    this.deviceType,
    this.deviceToken,
    this.address,
this.image,
    this.imageFile,
    this.chatId,
     this.isOnline
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) => ChatModel(
    id: json["id"],
    firstName: json["first_name"]??"",
    lastName: json["last_name"],
    email: json["email"],
    phone: json["phone"] ?? "",
    countryCode: json["country_code"] ?? "",
    deviceName: json["device_name"] ?? "",
    deviceType: json["device_type"] ?? "",
    deviceToken: json["device_token"] ?? "",
    address: json["address"] ?? "",
    chatId: json["chat_id"],
    imageFile:
        json["image_file"] == null
            ? null
            : ImageFile.fromJson(json["image_file"]),
      image:
      json["image"] == null
          ? null
          : ImageFile.fromJson(json["image"]),
    isOnline: json["presence_status"]??"offline"
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "email": email,
    "phone": phone,
    "country_code": countryCode,
    "device_name": deviceName,
    "device_type": deviceType,
    "device_token": deviceToken,
    "address": address,
    "chat_id":chatId,

    "image_file": imageFile?.toJson(),
    "presence_status":isOnline,
    "image":image?.toJson(),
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
