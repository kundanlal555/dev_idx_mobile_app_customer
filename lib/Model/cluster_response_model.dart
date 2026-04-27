// To parse this JSON data, do
//
//     final clusterResponseModel = clusterResponseModelFromJson(jsonString);

import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart' as googleMap; // Use google_map prefix
// Remove this conflicting import:
// import 'package:google_maps_flutter_platform_interface/src/types/location.dart' hide LatLng;
import 'package:flutter_cluster_manager_2/flutter_cluster_manager_2.dart';
import 'package:apple_maps_flutter/apple_maps_flutter.dart' as appleMap;

ClusterResponseModel clusterResponseModelFromJson(String str) => ClusterResponseModel.fromJson(json.decode(str));

String clusterResponseModelToJson(ClusterResponseModel data) => json.encode(data.toJson());

class ClusterResponseModel {
  String status;
  int statusCode;
  String message;
  List<ClusterModel> data;
  List<ClusterGoogleModel> model;
  List<Boundary> boundary;
  ClusterResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.model,
    required this.boundary,
  });

  factory ClusterResponseModel.fromJson(Map<String, dynamic> json) => ClusterResponseModel(
    status: json["status"],
    statusCode: json["status_code"],
    message: json["message"],
    data: List<ClusterModel>.from(json["data"].map((x) => ClusterModel.fromJson(x))),
    model: List<ClusterGoogleModel>.from(json["data"].map((x) => ClusterGoogleModel.fromJson(x))),
    boundary: List<Boundary>.from(json["boundary"].map((x) => Boundary.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "model": List<dynamic>.from(data.map((x) => x.toJson())),
    "boundary": List<dynamic>.from(boundary.map((x) => x.toJson())),
  };
}
class Boundary {
  double lat;
  double lng;

  Boundary({
    required this.lat,
    required this.lng,
  });

  factory Boundary.fromJson(Map<String, dynamic> json) => Boundary(
    lat: json["lat"]?.toDouble(),
    lng: json["lng"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "lat": lat,
    "lng": lng,
  };
}
class ClusterModel with AppleClusterItem {
  String? clusterAddress;
  int? id; // ← this is also nullable, so use int?
  String mlsNumber;
  String? price;
  int? beds;
  int? baths;
  String? lat;
  String? lng;
  String? squareFootage;
  List<Media> media;
  String? status;
  bool isCheck = false;

  ClusterModel({
    this.clusterAddress,
    this.id,
    required this.mlsNumber,
    this.price,
    this.beds,
    this.baths,
    this.lat,
    this.lng,
    this.squareFootage,
    required this.media,
    this.status,
  });

  factory ClusterModel.fromJson(Map<String, dynamic> json) => ClusterModel(
    clusterAddress: json["cluster_address"],
    id: json["id"] as int?, // nullable
    mlsNumber: json["mls_number"] as String,
    price: json["price"] as String?,
    beds: json["beds"] as int?,
    baths: json["baths"] as int?,
    lat: json["lat"] as String?,
    lng: json["lng"] as String?,
    squareFootage: json["square_footage"] as String?,
    status: json["standard_status"] as String?,
    media: List<Media>.from(
      json["media"].map((x) => Media.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "cluster_address": clusterAddress,
    "id": id,
    "mls_number": mlsNumber,
    "price": price,
    "beds": beds,
    "baths": baths,
    "lat": lat,
    "lng": lng,
    "square_footage": squareFootage,
    "standard_status": status,
    "media": List<dynamic>.from(media.map((x) => x.toJson())),
  };

  @override
  appleMap.LatLng get location {
    // default to 0.0 if null or empty string
    final latD = double.tryParse(lat ?? '') ?? 0.0;
    final lngD = double.tryParse(lng ?? '') ?? 0.0;
    return appleMap.LatLng(latD, lngD);
  }
}


class ClusterGoogleModel with ClusterItem  {
  String? clusterAddress;
  int? id; // ← this is also nullable, so use int?
  String mlsNumber;
  String? price;
  int? beds;
  int? baths;
  String? lat;
  String? lng;
  String? squareFootage;
  List<Media> media;
  String ?status;
  bool isCheck=false;
  ClusterGoogleModel({
    required this.clusterAddress,
    required this.id,
    required this.mlsNumber,
    required this.price,
    required this.beds,
    required this.baths,
    required this.lat,
    required this.lng,
    required this.squareFootage,
    required this.media,
    required this.status
  });

  factory ClusterGoogleModel.fromJson(Map<String, dynamic> json) => ClusterGoogleModel(
    clusterAddress: json["cluster_address"],
    id: json["id"],
    mlsNumber: json["mls_number"],
    price: json["price"],
    beds: json["beds"],
    baths: json["baths"],
    lat: json["lat"],
    lng: json["lng"],
    squareFootage: json["square_footage"],
    media: List<Media>.from(json["media"].map((x) => Media.fromJson(x))),
    status: json["standard_status"],
  );

  Map<String, dynamic> toJson() => {
    "cluster_address": clusterAddress,
    "id": id,
    "mls_number": mlsNumber,
    "price": price,
    "beds": beds,
    "baths": baths,
    "lat": lat,
    "lng": lng,
    "square_footage": squareFootage,
    "media": List<dynamic>.from(media.map((x) => x.toJson())),
    "standard_status":status,
  };

  @override
  // TODO: implement location
  googleMap.LatLng get location => googleMap.LatLng(lat==null?0.0:

  double.parse(lat.toString()),    lng==null?0.0:double.parse(

      lng.toString()));


}
class Media {
  int  ?orderIndex;
  int  ?fileId;
  FileClass ?file;

  Media({
    required this.orderIndex,
     this.fileId,
     this.file,
  });

  factory Media.fromJson(Map<String, dynamic> json) => Media(
    orderIndex: json["order_index"],
    fileId: json["file_id"],
    file:json["file"]==null?null: FileClass.fromJson(json["file"]),
  );

  Map<String, dynamic> toJson() => {
    "order_index": orderIndex,
    "file_id": fileId,
    "file": file!.toJson(),
  };
}

class FileClass {
  int id;
  String fileUrl;

  FileClass({
    required this.id,
    required this.fileUrl,
  });

  factory FileClass.fromJson(Map<String, dynamic> json) => FileClass(
    id: json["id"],
    fileUrl: json["file_url"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "file_url": fileUrl,
  };
}
