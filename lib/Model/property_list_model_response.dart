// To parse this JSON data, do
//
//     final propertyListModelResponse = propertyListModelResponseFromJson(jsonString);

import 'dart:convert';



import '../../Model/property_model.dart';

PropertyListModelResponse propertyListModelResponseFromJson(String str) =>
    PropertyListModelResponse.fromJson(json.decode(str));

String propertyListModelResponseToJson(PropertyListModelResponse data) =>
    json.encode(data.toJson());

class PropertyListModelResponse {
  String? status;
  int? statusCode;
  String? message;
  Meta? meta;
  List<PropertyModel>? data;


  PropertyListModelResponse({
    this.status,
    this.statusCode,
    this.message,
    this.meta,
    this.data,
    // this.clusters,
  });

  factory PropertyListModelResponse.fromJson(Map<String, dynamic> json) =>
      PropertyListModelResponse(
        status: json["status"],
        statusCode: json["statusCode"],
        message: json["message"],
        meta:json["meta"]==null?null: Meta.fromJson(json["meta"]),
        data: List<PropertyModel>.from(
          json["data"].map((x) => PropertyModel.fromJson(x)),
        ),


        // List<ClusterModel>.from(
        //   json["clusters"].map((x) => ClusterModel.fromJson(x)),
        // ),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "statusCode": statusCode,
    "message": message,
    "meta": meta!.toJson(),
    "data": List<dynamic>.from(data!.map((x) => x.toJson())),
    // "clusters": List<dynamic>.from(clusters!.map((x) => x.toJson())),
  };
}

class PropertyListModel {
  int? id;
  String? price;
  int? beds;
  int? baths;
  int? sqft;
  DateTime? listedDate;
  String? description;
  String? address;
  List<MediaDashboard>? media;
  double? latitude;
  double? longitude;
  String? propertySubType;
  bool? like;
  String? unit;

  PropertyListModel({
    this.id,
    this.price,
    this.beds,
    this.baths,
    this.sqft,
    this.listedDate,

    this.address,
    this.media,
    this.latitude,
    this.longitude,
    this.propertySubType,
    this.like,
    this.unit,
    this.description,
  });

  factory PropertyListModel.fromJson(Map<String, dynamic> json) =>
      PropertyListModel(
        id: json["id"],
        price: json["price"],
        beds: json["beds"] ?? 0,
        baths: json["baths"] ?? 0,
        sqft: json["sqft"],
        listedDate: DateTime.parse(json["listed_date"]),

        address: json["address"],
        media: List<MediaDashboard>.from(
          json["media"].map((x) => MediaDashboard.fromJson(x)),
        ),
        latitude: json["latitude"] == null ? 0.0 : json["latitude"].toDouble(),
        longitude:
            json["longitude"] == null ? 0.0 : json["longitude"].toDouble(),
        propertySubType: json["property_type"],
        like: json["like"],
        unit: json["unit"],
        description: json["description"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "price": price,
    "beds": beds,
    "baths": baths,
    "sqft": sqft,
    "listed_date":
        "${listedDate!.year.toString().padLeft(4, '0')}-${listedDate!.month.toString().padLeft(2, '0')}-${listedDate!.day.toString().padLeft(2, '0')}",

    "address": address,
    "media": List<dynamic>.from(media!.map((x) => x.toJson())),
    "latitude": latitude,
    "longitude": longitude,
    "property_type": propertySubType,
    "like": like,
    "unit": unit,
    "description": description,
  };
}

class MediaDashboard {
  String? id;
  String? mediaUrl;
  int? orderIndex;

  MediaDashboard({this.id, this.mediaUrl, this.orderIndex});

  factory MediaDashboard.fromJson(Map<String, dynamic> json) => MediaDashboard(
    id: json["id"],
    mediaUrl: json["media_url"],
    orderIndex: json["order_index"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "media_url": mediaUrl,
    "order_index": orderIndex,
  };
}

class Meta {
  int? page;
  int? perPage;
  int? total;
  int? totalPages;

  Meta({this.page, this.perPage, this.total, this.totalPages});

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
