// To parse this JSON data, do
//
//     final accountSwitchModelResponse = accountSwitchModelResponseFromJson(jsonString);

import 'dart:convert';

AccountSwitchModelResponse accountSwitchModelResponseFromJson(String str) => AccountSwitchModelResponse.fromJson(json.decode(str));

String accountSwitchModelResponseToJson(AccountSwitchModelResponse data) => json.encode(data.toJson());

class AccountSwitchModelResponse {
  String status;
  int statusCode;
  String message;
  AccountSwitchModel data;

  AccountSwitchModelResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory AccountSwitchModelResponse.fromJson(Map<String, dynamic> json) => AccountSwitchModelResponse(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: AccountSwitchModel.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": data.toJson(),
  };
}

class AccountSwitchModel {
  List<Option> options;

  AccountSwitchModel({
    required this.options,
  });

  factory AccountSwitchModel.fromJson(Map<String, dynamic> json) => AccountSwitchModel(
    options: List<Option>.from(json["options"].map((x) => Option.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "options": List<dynamic>.from(options.map((x) => x.toJson())),
  };
}

class Option {
  int ?companyId;
  String? companyName;
  String ?companyLogo;
  int ?agentId;
  String ?agentName;
  String ?address;

  Option({
     this.companyId,
     this.companyName,
     this.companyLogo,
     this.agentId,
     this.agentName,
    this.address
  });

  factory Option.fromJson(Map<String, dynamic> json) => Option(
    companyId: json["companyId"]??"",
    companyName: json["companyName"]??"",
    companyLogo: json["companyLogo"]??"",
    agentId: json["agentId"]??"",
    agentName: json["agentName"]??"",
    address: json["gmb_address"]??"",
  );

  Map<String, dynamic> toJson() => {
    "companyId": companyId,
    "companyName": companyName,
    "companyLogo": companyLogo,
    "agentId": agentId,
    "agentName": agentName,
    "gmb_address":address
  };
}
