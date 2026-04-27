// To parse this JSON data, do
//
//     final propertyFilterModelResponse = propertyFilterModelResponseFromJson(jsonString);

import 'dart:convert';

PropertyFilterModelResponse propertyFilterModelResponseFromJson(String str) =>
    PropertyFilterModelResponse.fromJson(json.decode(str));

String propertyFilterModelResponseToJson(PropertyFilterModelResponse data) =>
    json.encode(data.toJson());

class PropertyFilterModelResponse {
  String? status;
  int? statusCode;
  String? message;
  Data? data;

  PropertyFilterModelResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory PropertyFilterModelResponse.fromJson(Map<String, dynamic> json) =>
      PropertyFilterModelResponse(
        status: json["status"],
        statusCode: json["status_code"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "status_code": statusCode,
    "message": message,
    "data": data!.toJson(),
  };
}

class Data {
  Filters? filters;

  Data({this.filters});

  factory Data.fromJson(Map<String, dynamic> json) =>
      Data(filters: Filters.fromJson(json["filters"]));

  Map<String, dynamic> toJson() => {"filters": filters!.toJson()};
}

class Filters {
  List<FarmType>? transactionTypes;
  LandSizeAcres? price;
  List<BuildingSizeRangesSqft>? buildingSizeRangesSqft;
  List<BuildingSizeRangesSqft>? exteriorBuildingSizeRangesSqft;
  LandSizeAcres? landSizeAcres;
  List<FarmType>? propertyTypesCommercial;
  List<FarmType>? propertyTypesResidential;
  LandSizeAcres? yearBuilt;
  LandSizeAcres? maintenanceFeesMonthly;
  LandSizeAcres? propertyTaxYearly;
  List<FarmType>? buildingTypes;
  List<FarmType>? ownershipTypes;
  List<FarmType>? bedroomOptions;
  List<FarmType>? bathroomOptions;
  List<Option>? storeyMinOptions;
  List<Option>? storeyMaxOptions;
  List<Option>? unitOptions;
  List<FarmType>? zoningTypes;
  List<FarmType>? parkingTypes;
  List<FarmType>? farmTypes;
  LandSizeAcres? squareFootage;
  List<SoldWithin>? soldWithin;
  List<FarmType>? propertyTypes;
  List<FarmType> buildingStyles;
  List<FarmType> includedFeatures;
  List<FarmType> propertyViews;

  Filters({
    this.transactionTypes,
    this.price,
    this.buildingSizeRangesSqft,
    this.exteriorBuildingSizeRangesSqft,
    this.landSizeAcres,
    this.propertyTypesCommercial,
    this.propertyTypesResidential,
    this.yearBuilt,
    this.maintenanceFeesMonthly,
    this.propertyTaxYearly,
    this.buildingTypes,
    this.ownershipTypes,
    this.bedroomOptions,
    this.bathroomOptions,
    this.storeyMinOptions,
    this.storeyMaxOptions,
    this.unitOptions,
    this.zoningTypes,
    this.parkingTypes,
    this.farmTypes,
    this.squareFootage,
    this.soldWithin,
    this.propertyTypes,
    required this.buildingStyles,
    required this.includedFeatures,
    required this.propertyViews,

  });

  factory Filters.fromJson(Map<String, dynamic> json) => Filters(
    transactionTypes: List<FarmType>.from(
      json["transaction_types"].map((x) => FarmType.fromJson(x)),
    ),
    price: LandSizeAcres.fromJson(json["price"]),
    buildingSizeRangesSqft: List<BuildingSizeRangesSqft>.from(
      json["building_size_ranges_sqft"].map(
        (x) => BuildingSizeRangesSqft.fromJson(x),
      ),
    ),
    exteriorBuildingSizeRangesSqft: List<BuildingSizeRangesSqft>.from(
      json["exterior_building_size_ranges_sqft"].map(
        (x) => BuildingSizeRangesSqft.fromJson(x),
      ),
    ),
    landSizeAcres: LandSizeAcres.fromJson(json["land_size_acres"]),
    propertyTypesCommercial: List<FarmType>.from(
      json["property_types_commercial"].map((x) => FarmType.fromJson(x)),
    ),
    propertyTypesResidential: List<FarmType>.from(
      json["property_types_residential"].map((x) => FarmType.fromJson(x)),
    ),
    yearBuilt: LandSizeAcres.fromJson(json["year_built"]),
    maintenanceFeesMonthly: LandSizeAcres.fromJson(
      json["maintenance_fees_monthly"],
    ),
    propertyTaxYearly: LandSizeAcres.fromJson(json["property_tax_yearly"]),
    buildingTypes: List<FarmType>.from(
      json["building_types"].map((x) => FarmType.fromJson(x)),
    ),
    ownershipTypes: List<FarmType>.from(
      json["ownership_types"].map((x) => FarmType.fromJson(x)),
    ),
    bedroomOptions: List<FarmType>.from(
      json["bedroom_options"].map((x) => FarmType.fromJson(x)),
    ),
    bathroomOptions: List<FarmType>.from(
      json["bathroom_options"].map((x) => FarmType.fromJson(x)),
    ),
    storeyMinOptions: List<Option>.from(
      json["storey_min_options"].map((x) => Option.fromJson(x)),
    ),
    storeyMaxOptions: List<Option>.from(
      json["storey_max_options"].map((x) => Option.fromJson(x)),
    ),
    unitOptions: List<Option>.from(
      json["unit_options"].map((x) => Option.fromJson(x)),
    ),
    zoningTypes: List<FarmType>.from(
      json["ZONING_TYPES"].map((x) => FarmType.fromJson(x)),
    ),
    parkingTypes: List<FarmType>.from(
      json["PARKING_TYPES"].map((x) => FarmType.fromJson(x)),
    ),
    farmTypes: List<FarmType>.from(
      json["FARM_TYPES"].map((x) => FarmType.fromJson(x)),
    ),
    squareFootage: LandSizeAcres.fromJson(json["square_footage"]),
    soldWithin: List<SoldWithin>.from(
      json["soldWithin"].map((x) => SoldWithin.fromJson(x)),
    ),
    propertyTypes: List<FarmType>.from(
      json["property_types"].map((x) => FarmType.fromJson(x)),
    ),
    buildingStyles: List<FarmType>.from(json["building_styles"].map((x) => FarmType.fromJson(x))),
    includedFeatures: List<FarmType>.from(json["included_features"].map((x) => FarmType.fromJson(x))),
    propertyViews: List<FarmType>.from(json["property_views"].map((x) => FarmType.fromJson(x))),

  );

  Map<String, dynamic> toJson() => {
    "transaction_types": List<dynamic>.from(
      transactionTypes!.map((x) => x.toJson()),
    ),
    "price": price!.toJson(),
    "building_size_ranges_sqft": List<dynamic>.from(
      buildingSizeRangesSqft!.map((x) => x.toJson()),
    ),
    "exterior_building_size_ranges_sqft": List<dynamic>.from(
      exteriorBuildingSizeRangesSqft!.map((x) => x.toJson()),
    ),
    "land_size_acres": landSizeAcres!.toJson(),
    "property_types_commercial": List<dynamic>.from(
      propertyTypesCommercial!.map((x) => x.toJson()),
    ),
    "property_types_residential": List<dynamic>.from(
      propertyTypesResidential!.map((x) => x.toJson()),
    ),
    "year_built": yearBuilt!.toJson(),
    "maintenance_fees_monthly": maintenanceFeesMonthly!.toJson(),
    "property_tax_yearly": propertyTaxYearly!.toJson(),
    "building_types": List<dynamic>.from(buildingTypes!.map((x) => x.toJson())),
    "ownership_types": List<dynamic>.from(
      ownershipTypes!.map((x) => x.toJson()),
    ),
    "bedroom_options": List<dynamic>.from(
      bedroomOptions!.map((x) => x.toJson()),
    ),
    "bathroom_options": List<dynamic>.from(
      bathroomOptions!.map((x) => x.toJson()),
    ),
    "storey_min_options": List<dynamic>.from(
      storeyMinOptions!.map((x) => x.toJson()),
    ),
    "storey_max_options": List<dynamic>.from(
      storeyMaxOptions!.map((x) => x.toJson()),
    ),
    "unit_options": List<dynamic>.from(unitOptions!.map((x) => x.toJson())),
    "ZONING_TYPES": List<dynamic>.from(zoningTypes!.map((x) => x.toJson())),
    "PARKING_TYPES": List<dynamic>.from(parkingTypes!.map((x) => x.toJson())),
    "FARM_TYPES": List<dynamic>.from(farmTypes!.map((x) => x.toJson())),
    "square_footage": squareFootage!.toJson(),
    "soldWithin": List<dynamic>.from(soldWithin!.map((x) => x.toJson())),
    "property_types": List<dynamic>.from(propertyTypes!.map((x) => x.toJson())),
    "building_styles": List<dynamic>.from(buildingStyles.map((x) => x.toJson())),
    "included_features": List<dynamic>.from(includedFeatures.map((x) => x.toJson())),
    "property_views": List<dynamic>.from(propertyViews.map((x) => x.toJson())),
  };
}

class FarmType {
  String? label;
  bool isValid=false;
  String? value;

  FarmType({this.label, this.value});

  factory FarmType.fromJson(Map<String, dynamic> json) =>
      FarmType(label: json["label"], value: json["value"]);

  Map<String, dynamic> toJson() => {"label": label, "value": value};
}

class BuildingSizeRangesSqft {
  String? label;
  List<int>? value;

  BuildingSizeRangesSqft({this.label, this.value});

  factory BuildingSizeRangesSqft.fromJson(Map<String, dynamic> json) =>
      BuildingSizeRangesSqft(
        label: json["label"],
        value:json["value"]==null?[]: List<int>.from(json["value"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
    "label": label,
    "value": List<dynamic>.from(value!.map((x) => x)),
  };
}

class LandSizeAcres {
  List<SoldWithin>? min;
  List<SoldWithin>? max;

  LandSizeAcres({this.min, this.max});

  factory LandSizeAcres.fromJson(Map<String, dynamic> json) => LandSizeAcres(
    min: List<SoldWithin>.from(json["min"].map((x) => SoldWithin.fromJson(x))),
    max: List<SoldWithin>.from(json["max"].map((x) => SoldWithin.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "min": List<dynamic>.from(min!.map((x) => x.toJson())),
    "max": List<dynamic>.from(max!.map((x) => x.toJson())),
  };
}

class SoldWithin {
  String? label;
  double? value;
  bool visual=false;

  SoldWithin({this.label, this.value});

  factory SoldWithin.fromJson(Map<String, dynamic> json) =>
      SoldWithin(label: json["label"], value:json["value"]==null?0.0: json["value"].toDouble());

  Map<String, dynamic> toJson() => {"label": label, "value": value};
}

class Option {
  String? label;
  dynamic value;
  bool visual=false;

  Option({this.label, this.value});

  factory Option.fromJson(Map<String, dynamic> json) =>
      Option(label: json["label"], value: json["value"]);

  Map<String, dynamic> toJson() => {"label": label, "value": value};
}
