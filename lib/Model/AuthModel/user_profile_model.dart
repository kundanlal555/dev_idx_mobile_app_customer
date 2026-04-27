import '../user_profile_image.dart';

class UserProfileModel {
  final int? id;
  final String? firstName;
  final String? lastName;
   String? email;
   String? phone;
   String? countryCode;
  final String? address;
  UserProfileImage? imageFile;
  int? companyId;
  int? agentId;
  int? isPasswordSet;

  UserProfileModel({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.countryCode,
    this.address,
    this.imageFile,
    this.agentId,
    this.companyId,
    this.isPasswordSet,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      UserProfileModel(
        id: json['id'] as int?,
        firstName: json['first_name'] as String?,
        lastName: json['last_name'] as String?,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        countryCode: json["country_code"] as String?,
        address: json["address"] as String?,
        imageFile:
            json["image_file"] == null
                ? null
                : UserProfileImage.fromJson(json["image_file"]),
        companyId: json["company_id"],
        agentId: json["agent_id"],
        isPasswordSet: json["is_password_set"],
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
    "agent_id": agentId,
    "company_id": companyId,
    "is_password_set": isPasswordSet,
  };

  UserProfileModel copyWith({
    String? phone,
    String? email,
    String? countryCode,
  }) {
    return UserProfileModel(
      email: email ?? this.email,
      countryCode: countryCode ?? this.countryCode,
      phone: phone ?? this.phone,
    );
  }
}
