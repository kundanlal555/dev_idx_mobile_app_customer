// To parse this JSON data, do
//
//     final locationModelResponse = locationModelResponseFromJson(jsonString);

import 'dart:convert';

LocationModelResponse locationModelResponseFromJson(String str) =>
    LocationModelResponse.fromJson(json.decode(str));

String locationModelResponseToJson(LocationModelResponse data) =>
    json.encode(data.toJson());

class LocationModelResponse {
  String status;
  int statusCode;
  String message;
  List<LocationModelResponseDatum> data;


  LocationModelResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory LocationModelResponse.fromJson(Map<String, dynamic> json) =>
      LocationModelResponse(
        status: json["status"],
        statusCode: json["status_code"],
        message: json["message"],
        data: List<LocationModelResponseDatum>.from(json["data"].map((x) => LocationModelResponseDatum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}
class LocationModelResponseDatum{
  String type;
  List<LocationModel> data;

  LocationModelResponseDatum({
    required this.type,
    required this.data,
  });

  factory LocationModelResponseDatum.fromJson(Map<String, dynamic> json) => LocationModelResponseDatum(
    type: json["type"],
    data: List<LocationModel>.from(json["data"].map((x) => LocationModel.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "type": type,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}
class LocationModel {
  String name;
  String type;
  dynamic country;
  dynamic state;
  dynamic city;
  String placeId;
  double lat;
  double lng;
  String source;
  String neighbourhood;

  LocationModel({
    required this.name,
    required this.type,
    required this.country,
    required this.state,
    required this.city,
    required this.placeId,
    required this.lat,
    required this.lng,
    required this.source,
    required this.neighbourhood,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
    name: json["name"],
    type: json["type"],
    country: json["country"],
    state: json["state"],
    city: json["city"],
    placeId: json["place_id"]??"",
    lat: json["lat"]==null?0.0:double.parse(json["lat"].toString()),
    lng:json["lng"]==null?0.0:double.parse(json["lng"].toString()),
    source: json["source"],
    neighbourhood: json["neighbourhood"]??"",
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "type": type,
    "country": country,
    "state": state,
    "city": city,
    "place_id": placeId,
    "lat": lat,
    "lng": lng,
    "source": source,
    "neighbourhood": neighbourhood,
  };
}
