import '../AuthModel/user_profile_model.dart';

class LoginResponse {
  final String? status;
  final int? statusCode;
  final String? message;
  final LoginData? data;

  LoginResponse({this.status, this.statusCode, this.message, this.data});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    status: json['status'] as String?,
    statusCode: json['statusCode'] as int?,
    message: json['message'] as String?,
    data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "statusCode": statusCode,
    "message": message,
    "data": data?.toJson(),
  };
}

class LoginData {
  final String? token;
  final String? refreshToken;
  final UserProfileModel? profile;
  final CompanySetting? companySetting;
  final List<int>? mlsIds;
  List<Authpref>? authprefs;

  LoginData({
    this.token,
    this.refreshToken,
    this.profile,
    this.mlsIds,
    this.authprefs,

    this.companySetting,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
    token: json['token'] as String?,
    refreshToken: json['refresh_token'] as String?,
    profile:
        json['profile'] != null
            ? UserProfileModel.fromJson(json['profile'])
            : null,
    companySetting:
        json['company_setting'] != null
            ? CompanySetting.fromJson(json['company_setting'])
            : null,
    mlsIds:
        json["mlsIds"] == null || (json["mlsIds"] as List?)?.isEmpty == true
            ? <int>[1]
            : List<int>.from((json["mlsIds"] as List).map((x) => x as int)),
    authprefs:
        json["authprefs"] == null
            ? []
            : List<Authpref>.from(
              json["authprefs"].map((x) => Authpref.fromJson(x)),
            ),
  );

  Map<String, dynamic> toJson() => {
    "token": token,
    "refresh_token": refreshToken,
    'profile': profile?.toJson(), // Use null-safe operator
    'company_setting': companySetting?.toJson(),
    "mlsIds": List<dynamic>.from(mlsIds!.map((x) => x)),
    "authprefs": List<dynamic>.from(authprefs!.map((x) => x.toJson())),
  };

  // 👇 Add this:
  LoginData copyWith({
    String? token,
    String? refreshToken,
    UserProfileModel? profile,
    CompanySetting? companySetting,
    List<int>? mlsIds,
    List<Authpref>? authprefs,
  }) {
    return LoginData(
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      profile: profile ?? this.profile,
      companySetting:companySetting?? this.companySetting,
      mlsIds: mlsIds??this.mlsIds,
      authprefs: authprefs??this.authprefs,
    );
  }
}

class Authpref {
  int id;
  String code;
  String displayName;
  String category;
  String authType;
  bool authRequired;

  Authpref({
    required this.id,
    required this.code,
    required this.displayName,
    required this.category,
    required this.authType,
    required this.authRequired,
  });

  factory Authpref.fromJson(Map<String, dynamic> json) => Authpref(
    id: json["id"],
    code: json["code"],
    displayName: json["display_name"],
    category: json["category"],
    authType: json["auth_type"],
    authRequired: json["auth_required"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "code": code,
    "display_name": displayName,
    "category": category,
    "auth_type": authType,
    "auth_required": authRequired,
  };
}

extension CompanySettingExtension on CompanySetting {
  Map<String, dynamic> toJson() => {
    'id': id,
    'primary_color': primaryColor,
    'secondary_color': secondaryColor,
    'template_id': templateId,
    'user': user!.toJson(),
    'company': company.toJson(),
    'primary_logo_file': primaryLogoFile?.toJson(),
  };
}

extension CompanyUserExtension on CompanyUser {
  Map<String, dynamic> toJson() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'phone': phone,
    'country_code': countryCode,
  };
}

extension CompanyExtension on Company {
  Map<String, dynamic> toJson() => {'id': id, 'legal_name': legalName};
}

extension LogoFileExtension on LogoFile {
  Map<String, dynamic> toJson() => {
    'id': id,
    'file_url': fileUrl,
    'file_name': fileName,
  };
}

class CompanySetting {
  final int id;
  final String? primaryColor;
  final String ?secondaryColor;
  final int? templateId;
  final CompanyUser ?user;
  final Company company;
  final LogoFile? primaryLogoFile;

  CompanySetting({
    required this.id,
     this.primaryColor,
     this.secondaryColor,
     this.templateId,
     this.user,
    required this.company,
    this.primaryLogoFile,
  });

  factory CompanySetting.fromJson(Map<String, dynamic> json) {
    return CompanySetting(
      id: json['id'],
      primaryColor: json['primary_color'],
      secondaryColor: json['secondary_color'],
      templateId: json['template_id'],
      user: CompanyUser.fromJson(json['user']),
      company: Company.fromJson(json['company']),
      primaryLogoFile:
          json['primary_logo_file'] != null
              ? LogoFile.fromJson(json['primary_logo_file'])
              : null,
    );
  }
}

class CompanyUser {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String countryCode;

  CompanyUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.countryCode,
  });

  factory CompanyUser.fromJson(Map<String, dynamic> json) {
    return CompanyUser(
      id: json['id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      phone: json['phone'],
      countryCode: json['country_code'],
    );
  }
}

class Company {
  final int id;
  final String legalName;

  Company({required this.id, required this.legalName});

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(id: json['id'], legalName: json['legal_name']);
  }
}

class LogoFile {
  final int id;
  final String fileUrl;
  final String fileName;

  LogoFile({required this.id, required this.fileUrl, required this.fileName});

  factory LogoFile.fromJson(Map<String, dynamic> json) {
    return LogoFile(
      id: json['id'],
      fileUrl: json['file_url'],
      fileName: json['file_name'],
    );
  }
}
