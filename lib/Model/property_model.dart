enum MediaOfType {
  image,
  video,
  threeDTour,
  unknown,
}
class PropertyModel {
  int ?id;
  String ?title;
  String ?description;
  String ?price;
  String? address;
  String? city;
  String ?province;
  String ?postalCode;
  double ?lat;
  double ?lng;
  int? beds;
  int? baths;
  String  ?squareFootageMin;
  String  ?squareFootageMax;
  String? communityName;
  String ?titleType;
  String? buildingType;
  String ?propertyType;
  dynamic subDivisionName;
  dynamic roof;
  dynamic foundationDetails;
  List<String>? buildingFeatures;
  String ?parcelNumber;
  dynamic architecturalStyle;
  List<String> ?structureType;
  List<String>? communityFeatures;
  List<String>? parkingFeatures;
  dynamic accessibilityFeatures;
  String? associationFees;
  String? associationFeeFrequency;
  List<String>? lotFeatures;
  String ?parkingType;
  String  ?totalParkingSpaces;
  String? heatingType;
  String ?coolingType;
  String? utilitySewer;
  String? waterType;
  String? exteriorFinish;
  String ?lotFrontage;
  String ?lotDepth;
  String ?zoningDescription;
  String ?transactionType;
  DateTime? listedDate;
  int? yearBuilt;
  String ?standardStatus;
  dynamic soldAt;

  String? features;
  String? taxAnnualAmount;
  List<Media> ?media;
  List<Media>? imageMedia;      // images only
  List<Media>? videoMedia;      // vid.us only
  List<Media>? threeViewMedia;  // youriguide only
  List<Room> ?rooms;
  Land ?land;
  bool ?like;
  String ? mlmNumber;
  String ?locationDescription;


  PropertyModel({
    this.id,
    this.title,
    this.parcelNumber,
    this.description,
    this.price,
    this.address,
    this.city,
    this.province,
    this.postalCode,
    this.lat,
    this.lng,
    this.beds,
    this.baths,
    this.squareFootageMin,
    this.squareFootageMax,
    this.communityName,
    this.titleType,
    this.buildingType,
    this.propertyType,
    this.subDivisionName,
    this.roof,
    this.foundationDetails,
    this.buildingFeatures,
    this.architecturalStyle,
    this.structureType,
    this.communityFeatures,
    this.parkingFeatures,
    this.accessibilityFeatures,
    this.associationFees,
    this.associationFeeFrequency,
    this.lotFeatures,
    this.parkingType,
    this.totalParkingSpaces,
    this.heatingType,
    this.coolingType,
    this.utilitySewer,
    this.waterType,
    this.exteriorFinish,
    this.lotFrontage,
    this.lotDepth,
    this.zoningDescription,
    this.transactionType,
    this.listedDate,
    this.yearBuilt,
    this.soldAt,
    this.features,
    this.taxAnnualAmount,
    this.media,
    this.rooms,
    this.land,
    this.like,
    this.locationDescription,
    this.mlmNumber,
    this.standardStatus

  }) {
    _splitMedia();
  }
  void _splitMedia() {
    final allMedia = media ?? [];

    imageMedia = allMedia
        .where((m) {
      final url = m.mediaUrl.toLowerCase();
      return url.endsWith('.jpg') ||
          url.endsWith('.jpeg') ||
          url.endsWith('.png') ||
          url.endsWith('.webp');
    })
        .toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    videoMedia = allMedia
        .where((m) => m.mediaUrl.toLowerCase().contains('vid.us'))
        .toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    threeViewMedia = allMedia
        .where((m) => m.mediaUrl.toLowerCase().contains('youriguide.com'))
        .toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }


  factory PropertyModel.fromJson(Map<String, dynamic> json) =>
      PropertyModel(
          id: json["id"],
          title: json["title"],
          description: json["description"],
          price: json["price"] ?? "0",
          address: json["address"]??"No Address",
          city: json["city"],
          province: json["province"],
          postalCode: json["postal_code"],
          lat: json["lat"]?.toDouble(),
          lng: json["lng"]?.toDouble(),
          beds: json["beds"] ?? 0,
          baths: json["baths"] ?? 0,
          squareFootageMin: json["square_footage_min"] ?? "",
          squareFootageMax: json["square_footage_max"] ?? "",
          communityName: json["community_name"],
          titleType: json["title_type"],
          buildingType: json["building_type"],
          propertyType: json["property_type"],
          subDivisionName: json["sub_division_name"],
          standardStatus:json["standard_status"],
          roof: json["roof"],
          foundationDetails: json["foundation_details"],
          buildingFeatures: json["building_features"] == null ? [] : List<
              String>.from(json["building_features"]!.map((x) => x)),
          architecturalStyle: json["architectural_style"],
          structureType: List<String>.from(
              json["structure_type"].map((x) => x)),
          communityFeatures: json["community_features"] == null ? [] : List<
              String>.from(json["community_features"]!.map((x) => x)),
          parkingFeatures: json["parking_features"] == null ? [] : List<
              String>.from(json["parking_features"]!.map((x) => x)),
          accessibilityFeatures: json["accessibility_features"],
          associationFees: json["association_fees"],
          associationFeeFrequency: json["association_fee_frequency"],
          lotFeatures: json["lot_features"] == null ? [] : List<String>.from(
              json["lot_features"]!.map((x) => x)),
          parkingType: json["parking_type"],
          totalParkingSpaces: json["total_parking_spaces"]??"",
          heatingType: json["heating_type"],
          coolingType: json["cooling_type"],
          utilitySewer: json["utility_sewer"],
          waterType: json["water_type"],
          exteriorFinish: json["exterior_finish"],
          parcelNumber: json["parcel_number"],
          lotFrontage: json["lot_frontage"],
          lotDepth: json["lot_depth"],
          zoningDescription: json["zoning_description"] ?? "",
          transactionType: json["transaction_type"],

          listedDate: json['listed_date'] != null
              ? DateTime.tryParse(json['listed_date'])
              : null,
          yearBuilt: json["year_built"] ?? 0,
          soldAt: json["sold_at"] ?? "",
          features: json["features"],
          taxAnnualAmount: json["tax_annual_amount"],
          media: List<Media>.from(json["media"].map((x) => Media.fromJson(x))),
          rooms: List<Room>.from(json["rooms"].map((x) => Room.fromJson(x))),
          land: Land.fromJson(json["land"]),
          like: json["like"],
          locationDescription: json["location_description"],
          mlmNumber: json["mls_number"]
      );

  Map<String, dynamic> toJson() =>
      {
        "id": id,
        "title": title,
        "description": description,
        "price": price,
        "address": address,
        "city": city,
        "province": province,
        "postal_code": postalCode,
        "lat": lat,
        "lng": lng,
        "beds": beds,
        "baths": baths,
        "square_footage_min": squareFootageMin,
        "square_footage_max": squareFootageMax,
        "community_name": communityName,
        "title_type": titleType,
        "building_type": buildingType,
        "property_type": propertyType,
        "parcel_number":parcelNumber,
        "sub_division_name": subDivisionName,
        "roof": roof,
        "foundation_details": foundationDetails,
        "building_features": buildingFeatures == null ? [] : List<dynamic>.from(
            buildingFeatures!.map((x) => x)),
        "architectural_style": architecturalStyle,
        "structure_type": List<dynamic>.from(structureType!.map((x) => x)),
        "community_features": communityFeatures == null ? [] : List<
            dynamic>.from(communityFeatures!.map((x) => x)),
        "parking_features": parkingFeatures == null ? [] : List<dynamic>.from(
            parkingFeatures!.map((x) => x)),
        "accessibility_features": accessibilityFeatures,
        "association_fees": associationFees,
        "association_fee_frequency": associationFeeFrequency,
        "lot_features": lotFeatures == null ? [] : List<dynamic>.from(
            lotFeatures!.map((x) => x)),
        "parking_type": parkingType,
        "total_parking_spaces": totalParkingSpaces,
        "heating_type": heatingType,
        "cooling_type": coolingType,
        "utility_sewer": utilitySewer,
        "water_type": waterType,
        "exterior_finish": exteriorFinish,
        "lot_frontage": lotFrontage,
        "lot_depth": lotDepth,
        "zoning_description": zoningDescription,
        "transaction_type": transactionType,
        "listed_date": listedDate!.toIso8601String(),
        "year_built": yearBuilt,
        "sold_at": soldAt,
        "features": features,
        "tax_annual_amount": taxAnnualAmount,
        "media": List<dynamic>.from(media!.map((x) => x.toJson())),
        "rooms": List<dynamic>.from(rooms!.map((x) => x.toJson())),
        "land": land!.toJson(),
        "like": like,
        "location_description": locationDescription,
        "mls_number": mlmNumber,
        'standard_status':standardStatus
      };
}

class Land {
  String? fencing;
  String ?frontage;
  String ?depth;
  String ?zoning;
  dynamic landAreaSqft;
  String ? landAreaUnit;

  Land({
    this.fencing,
    this.frontage,
    this.depth,
    this.zoning,
    this.landAreaSqft,
    this.landAreaUnit,
  });

  factory Land.fromJson(Map<String, dynamic> json) =>
      Land(
        fencing: json["fencing"]??"",
        frontage: json["frontage"]??"",
        depth: json["depth"]??"",
        zoning: json["zoning"] ?? "",
        landAreaSqft: json["land_area_sqft"]??"",
        landAreaUnit: json["land_area_unit"]??"",
      );

  Map<String, dynamic> toJson() =>
      {
        "fencing": fencing,
        "frontage": frontage,
        "depth": depth,
        "zoning": zoning,
        "land_area_sqft": landAreaSqft,
        "land_area_unit": landAreaUnit,
      };
}

class Media {
  String mediaUrl;
  int orderIndex;
  MediaOfType? mediaType;  // Add this
  Media({
    required this.mediaUrl,
    required this.orderIndex,
    this.mediaType,
  })
  {
    getMediaType();
  }
  MediaOfType getMediaType() {
    if (mediaType != null) return mediaType!;

    final url = mediaUrl.toLowerCase().trim();

    if (url.endsWith('.jpg') ||
        url.endsWith('.jpeg') ||
        url.endsWith('.png') ||
        url.endsWith('.webp') ||
        url.endsWith('.gif')) {
      mediaType = MediaOfType.image;
    } else if (url.contains('vid.us') ||
        url.endsWith('.mp4') ||
        url.endsWith('.mov') ||
        url.endsWith('.avi')) {
      mediaType = MediaOfType.video;
    } else if (url.contains('youriguide.com') ||
        url.contains('matterport.com') ||
        url.contains('zillow.com/3d-home')) {
      mediaType = MediaOfType.threeDTour;
    } else {
      mediaType = MediaOfType.unknown;
    }

    return mediaType!;
  }
  factory Media.fromJson(Map<String, dynamic> json) =>
      Media(
        mediaUrl: json["media_url"]??"",
        orderIndex: json["order_index"]??"",
      );

  Map<String, dynamic> toJson() =>
      {
        "media_url": mediaUrl,
        "order_index": orderIndex,
      };
}

class Room {
  int id;
  dynamic length;
  String level;
  dynamic width;
  dynamic lengthWidthUnits;
  String type;

  Room({
    required this.id,
    required this.length,
    required this.level,
    required this.width,
    required this.lengthWidthUnits,
    required this.type,
  });

  factory Room.fromJson(Map<String, dynamic> json) =>
      Room(
        id: json["id"],
        length: json["length"],
        level: json["level"] ?? "",
        width: json["width"],
        lengthWidthUnits: json["length_width_units"],
        type: json["type"]??"",
      );

  Map<String, dynamic> toJson() =>
      {
        "id": id,
        "length": length,
        "level": level,
        "width": width,
        "length_width_units": lengthWidthUnits,
        "type": type,
      };
}