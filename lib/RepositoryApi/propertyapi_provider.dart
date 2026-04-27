import 'dart:math';

import 'package:idx_client_app/Model/cluster_response_model.dart';

import '../AppUtils/app_export_file.dart';
import '../AppUtils/google_Location_service.dart';
import '../Model/location_model_response.dart';
import '../Model/property_filter_Model_response.dart';
import '../Model/property_list_model_response.dart';
import '../Model/share_member_list.dart';

class PropertyProviderAPI {
  Future<ApiResponse<PropertyListModelResponse?>> propertyAPI(
    int page,
    Map<String, dynamic> userFilter,
  ) async {
    try {
      // ✅ 1. Get location & calculate bounds (ONLY if valid)
      final location = PrefUtils().getLocationPerson();
      final propertyType = location?.propertyType ?? "";

      Map<String, double>? bounds = await boundsFromCircle(
        PrefUtils().getLocationPerson()?.lat ?? 0.0,
        PrefUtils().getLocationPerson()?.lng ?? 0.0,
        50.4,
      );

      // ✅ 2. Build CLEAN query - NO empty params
      final url = _buildCleanQuery(
        propertyType: propertyType,
        page: page,
        userFilter: userFilter.isEmpty ? null : userFilter,
        bounds: bounds,
        placeId: location?.placeId,
      );

      // ✅ 3. Your existing API call
      Response response = await Api.createDio().get(url);
      final processed = Api().processResponse(response);

      return ApiResponse<PropertyListModelResponse>(
        success: true,
        data: PropertyListModelResponse.fromJson(processed.data),
        message: "",
      );
    } on DioException catch (e) {
      // ✅ Your error handling stays same
      if (e.response != null) {
        final errorData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(errorData),
          data: null,
        );
      }
      return ApiResponse(
        success: false,
        message: ExceptionHandlers().getExceptionString(e.type),
        data: null,
      );
    }
  }

  // Future<ApiResponse<PropertyListModelResponse?>> propertyAPI(
  //   int page,
  //   Map<String, dynamic> userFilter,
  // ) async {
  //   try {
  //     //   'lat_min': rad2deg(minLat),
  //     // 'lat_max': rad2deg(maxLat),
  //
  //     // 'lng_min': rad2deg(minLng),
  //     // 'lng_max': rad2deg(maxLng),
  //     Map<String, double> coordinationPoint = boundsFromCircle(
  //       PrefUtils().getLocationPerson()?.lat ?? 0.0,
  //       PrefUtils().getLocationPerson()?.lng ?? 0.0,
  //       50.4,
  //     );
  //     var propertyType=PrefUtils().getLocationPerson()?.propertyType ?? "";
  //     //PrefUtils().getLocationPerson()?.placeId
  //     Response response = await Api.createDio().get(
  //       userFilter.isEmpty
  //           ? PrefUtils().getLocationPerson() == null ||
  //                   PrefUtils().getLocationPerson()?.lat == 0.0
  //               ? "${ApiConstants.propertyApi}?property_type=${propertyType}&recLimit=10&pageNo=${page}&user_id=${PrefUtils().getUserModel()!.profile!.id}"
  //               : "${ApiConstants.propertyApi}?property_type=${propertyType}&recLimit=10&pageNo=${page}&lat_min=${coordinationPoint["lat_min"]}&lat_max=${coordinationPoint["lat_max"]}&lng_min=${coordinationPoint["lng_min"]}&lng_max=${coordinationPoint["lng_max"]}&distance=${PrefUtils().getLocationPerson()!.placeId}&user_id=${PrefUtils().getUserModel()!.profile!.id}"
  //           : "${ApiConstants.propertyApi}?property_type=$propertyType${userFilter["selectPropertyName"]}&recLimit=10&pageNo=$page&lat_min=${coordinationPoint["lat_min"]}&lat_max=${coordinationPoint["lat_max"]}&lng_min=${coordinationPoint["lng_min"]}&lng_max=${coordinationPoint["lng_max"]}&distance=${""}&property_tax_min=${userFilter["propertyTaxYearlyMin"].toString().replaceAll(RegExp(r'[^\d]'), '')}&property_tax_max=${userFilter["propertyTaxYearlyMax"].toString().replaceAll(RegExp(r'[^\d]'), '')}&maintenance_fees_min=${userFilter["minMaintenance"].toString().replaceAll(RegExp(r'[^\d]'), '')}&maintenance_fees_max=${userFilter["maxMaintenance"].toString().replaceAll(RegExp(r'[^\d]'), '')}&user_id=${PrefUtils().getUserModel()!.profile!.id}&storeys_min=${userFilter["minStoreys"]}&storeys_max=${userFilter["maxStoreys"]}&from_year_built=${userFilter["minYearBuilt"]}&to_year_built=${userFilter["maxYearBuilt"]}&common_interest=${userFilter["ownerShipType"]}&square_footage_min=${userFilter["minSquare"].toInt().toString()}&square_footage_max=${userFilter["maxSquare"].toInt().toString().replaceAll(RegExp(r'[^\d]'), '')}&buildingType=${userFilter["buildingType"]}&beds=${userFilter["bedRoomsName"].toString()}&baths=${userFilter["bathRoomsName"].toString()}&open_house_only=${userFilter["bathRoomsName"].toString()}${userFilter["ListingDetail"].contains(headingListValue[1]) ? "&livestream_only=1" : ''}${userFilter["ListingDetail"].contains(headingListValue[0]) ? "&open_house_only=1" : ""}${buildRepeatedQuery("property_include", userFilter["included"])}${buildRepeatedQuery("property_view", userFilter["viewProperty"])}&for=${userFilter["transactionType"].toString().replaceAll("For", "").toLowerCase().trim()}&min_price=${userFilter["minPrice"].toInt().toString().replaceAll(RegExp(r'[^\d]'), '')}&max_price=${userFilter["maxPrice"].toInt().toString().replaceAll(RegExp(r'[^\d]'), '')}&type=${userFilter["transactionType"]}",
  //     );
  //     Response fetchData = Api().processResponse(response);
  //
  //     return ApiResponse<PropertyListModelResponse>(
  //       success: true,
  //       data: PropertyListModelResponse.fromJson(fetchData.data),
  //       message: "",
  //     );
  //   } on DioException catch (e) {
  //     // Handle DioError
  //     if (e.response != null) {
  //       // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
  //       dynamic fetchData = Api().handleErrorResponse(e.response!);
  //       return ApiResponse(
  //         success: false,
  //         message: ExceptionHandlers().getExceptionString(fetchData),
  //         data: null,
  //       );
  //     } else {
  //       return ApiResponse(
  //         success: false,
  //         message: ExceptionHandlers().getExceptionString(e.type),
  //         data: null,
  //       );
  //     }
  //   }
  // }

  Future<ApiResponse<PropertyListModelResponse?>> propertyHeaderAPI(
    double lat,
    double lng,
    int zoomLevel,
  ) async {
    try {
      Map<String, double> coordinationPoint = await boundsFromCircle(
        lat,
        lng,
        50.4,
      );

      Response response = await Api.createDio().get(
        "${ApiConstants.propertyApi}?property_type=&lat_min=${coordinationPoint["lat_min"]}&lat_max=${coordinationPoint["lat_max"]}&lng_min=${coordinationPoint["lng_min"]}&lng_max=${coordinationPoint["lng_max"]}&user_id=${PrefUtils().getUserModel()!.profile!.id}&zoom_level=$zoomLevel",
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<PropertyListModelResponse>(
        success: true,
        data: PropertyListModelResponse.fromJson(fetchData.data),
        message: "",
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    }
  }

  Future<ApiResponse<PropertyListModelResponse?>> propertyNearAPI(
    String propertyType,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.propertySimilarApi,
        queryParameters: {'id': propertyType},
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<PropertyListModelResponse>(
        success: true,
        data: PropertyListModelResponse.fromJson(fetchData.data),
        message: "",
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<PropertyModel?>> propertyDetailAPI(
    String propertyId,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.individualPropertyDetail,
        queryParameters: {'id': propertyId},
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<PropertyModel>(
        success: true,
        data: PropertyModel.fromJson(fetchData.data["data"]),
        message: "",

        //
        // ApiResponse<PropertyModel>.fromJson(
        // response.data,
        // fromJson: (data) => PropertyModel.fromJson(data),
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    }
  }

  Future<ApiResponse<Response?>> getLikePropertyAPI(String propertyId) async {
    try {
      Response response = await Api.createDio().post(
        ApiConstants.likePropertyAPI,
        data: {"property_id": "", "list_id": propertyId},
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<Response>(success: true, data: null, message: "");
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<Response?>> viewPropertyAPI(map) async {
    try {
      Response response = await Api.createDio().post(
        ApiConstants.propertyViewEventAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("viewPropertyAPI", fetchData.data.toString());
      return ApiResponse<Response>(success: true, data: null, message: "");
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<Response?>> recentPropertyAPi(
    String mlm,
    var deviceId,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.recentViewAPI,
        queryParameters: {
          'id': mlm,
          'x-device-id': deviceId, // ✅ Auto URL-encoded
        },
      );

      Response fetchData = Api().processResponse(response);
      printLog("viewPropertyAPI", fetchData.data.toString());
      return ApiResponse<Response>(success: true, data: null, message: "");
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<PropertyListModelResponse?>> getFavouriteAPI(
    int page,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.propertyLikesAPI,
        queryParameters: {
          'recLimit': 50,
          'pageNo': page, // ✅ Auto URL-encoded
        },
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<PropertyListModelResponse>(
        success: true,
        data: PropertyListModelResponse.fromJson(fetchData.data),
        message: "",
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    }
  }

  Future<ApiResponse<ClusterResponseModel?>> clusterDetail() async {
    try {
      Map<String, double> coordinationPoint = boundsFromCircle(
        PrefUtils().getLocationPerson()?.lat ?? 0.0,
        PrefUtils().getLocationPerson()?.lng ?? 0.0,
        50.4,
      );
      printLog(
        "coordinationPoint",
        PrefUtils().getLocationPerson()!.description.toString(),
      );
      String address = PrefUtils().getLocationPerson()?.description ?? "";

      Response response = await Api.createDio().get(
        ApiConstants.clusterOnMap,
        queryParameters: {
          'query': address,
          'lat_min': coordinationPoint["lat_min"],
          'lat_max': coordinationPoint["lat_max"],
          'lng_min': coordinationPoint["lng_min"],
          'lng_max': coordinationPoint["lng_max"],
        },
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<ClusterResponseModel>(
        success: true,
        data: ClusterResponseModel.fromJson(fetchData.data),
        message: "",
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<PropertyFilterModelResponse?>>
  propertyFilterModelResponse() async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.propertyFilterAPI,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<PropertyFilterModelResponse>(
        success: true,
        data: PropertyFilterModelResponse.fromJson(fetchData.data),
        message: "",
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<LocationModelResponse?>> locationSearchResponse(
    String query,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.locationSearchAPI,
        queryParameters: {"query": query},
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<LocationModelResponse>(
        success: true,
        data: LocationModelResponse.fromJson(fetchData.data),
        message: "",
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<PropertyListModelResponse?>> recentlyPropertyDetail(
    int page,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.recentViewedAPI, // Clean base path
        queryParameters: {'page_no': page, 'rec_limit': 20},
        // "lat=${lat}&lon=${lon}&distance=4,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<PropertyListModelResponse>(
        success: true,
        data: PropertyListModelResponse.fromJson(fetchData.data),
        message: "",
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<ShareMemberModelList?>> getShareMemberAPI(
    String search,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.shareMemberListApi, // Clean base path
        queryParameters: {
          'recLimit': 8,
          'search': search, // ✅ Auto URL-encoded
        },
      );
      Response fetchData = Api().processResponse(response);

      return ApiResponse<ShareMemberModelList>(
        success: true,
        data: ShareMemberModelList.fromJson(fetchData.data),
        message: "",
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<Response?>> sendLinkProperty(var map) async {
    try {
      Response response = await Api.createDio().post(
        ApiConstants.sendPropertyAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<Response>(
        success: true,
        data: null,
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }
}

String _buildCleanQuery({
  required String propertyType,
  required int page,
  Map<String, dynamic>? userFilter,
  Map<String, double>? bounds,
  String? placeId,
}) {
  final effectivePropertyType =
      userFilter?["selectPropertyName"] == null
          ? propertyType
          : userFilter!["selectPropertyName"];
  final baseParams = [
    'property_type=$effectivePropertyType',
    'recLimit=10',
    'pageNo=$page',
    'user_id=${PrefUtils().getUserModel()?.profile?.id}',
  ];

  // ✅ Location bounds (only if valid)
  if (bounds != null && placeId != null && placeId.isNotEmpty) {
    baseParams.addAll([
      'lat_min=${bounds['lat_min']}',
      'lat_max=${bounds['lat_max']}',
      'lng_min=${bounds['lng_min']}',
      'lng_max=${bounds['lng_max']}',
      'distance=$placeId',
    ]);
  }

  // ✅ Filters (only if present)
  if (userFilter != null && userFilter.isNotEmpty) {
    final filterParams = _buildFilterParams(userFilter);
    baseParams.addAll(filterParams);
  }

  return '${ApiConstants.propertyApi}?${baseParams.join('&')}';
}

List<String> _buildFilterParams(Map<String, dynamic> filter) {
  final List<String> params = [];

  // ✅ Numeric filters (in dollars, except property tax which is in cents)
  final nonTaxFields = {
    'min_price': filter['minPrice'],
    'max_price': filter['maxPrice'],

    'maintenance_fees_min': filter['minMaintenance'],
    'maintenance_fees_max': filter['maxMaintenance'],
  };

  nonTaxFields.forEach((key, value) {

    if (value != null) params.add('$key=$value');
  });

  if (filter['propertyTaxYearlyMin'] != "" ||
      filter['propertyTaxYearlyMax'] != "") {
    printLog(
      "${filter['propertyTaxYearlyMin']}",
      filter['propertyTaxYearlyMin'].runtimeType.toString(),
    );
    // ✅ Property tax: convert dollars → cents
    final Map<String, String> taxFields = {
      'property_tax_min': filter['propertyTaxYearlyMin'],
      'property_tax_max': filter['propertyTaxYearlyMax'],
    };

    taxFields.forEach((key, value) {
      params.add('$key=${value}');
    });
  }

  // ✅ Integer filters (skip 0/null)
  final intFields = {
    'storeys_min': filter['minStoreys'],
    'storeys_max': filter['maxStoreys'],
    'from_year_built': double.parse( filter['minYearBuilt']).toInt(),
    'to_year_built':  double.parse( filter['maxYearBuilt']).toInt(),
    'square_footage_min': filter['minSquare'],
    'square_footage_max': filter['maxSquare'],
  };

  intFields.forEach((key, value) {
    if (value is int && value > 0) {
      params.add('$key=$value');
    }
  });

  // ✅ String filters (skip empty / "0")
  final stringFields = {
    'common_interest': filter['ownerShipType'],
    'building_type': filter['buildingType'],
    'beds': filter['bedRoomsName'],
    'baths': filter['bathRoomsName'],
    'type':
        filter['transactionType']
            .toString()
            .replaceAll('For', '')
            .toLowerCase()
            .trim(),
    'land_max': filter['maxLandSize'],
    'land_min': filter['minLandSize'],
    'buildingSize': (filter['buildSized']?.toString() ?? '')
        .replaceAll('[', '')
        .replaceAll(']', ''),
    'keywords': filter['keywords'] ?? '',

  };

  stringFields.forEach((key, value) {
    final strValue = value?.toString() ?? '';
    if (strValue.isNotEmpty && strValue != '0') {
      params.add('$key=$strValue');
    }
  });

  // ✅ Special flags
  if (filter['ListingDetail']?.contains(headingListValue[0]) == true) {
    params.add('open_house_only=1');
  }
  if (filter['ListingDetail']?.contains(headingListValue[1]) == true) {
    params.add('livestream_only=1');
  }

  // ✅ Repeated params
  final included = buildRepeatedQuery('property_include', filter['included']);
  final views = buildRepeatedQuery('property_view', filter['viewProperty']);
  if (included.isNotEmpty) params.add(included);
  if (views.isNotEmpty) params.add(views);

  return params;
}

// List<String> _buildFilterParams(Map<String, dynamic> filter) {
//   final List<String> params = [];
// print("filter['propertyTaxYearlyMin']${filter['propertyTaxYearlyMin']}");
//   // ✅ Numeric filters - skip null/empty/zero
//   final numericFields = {
//     'min_price': filter['minPrice'],
//     'max_price': filter['maxPrice'],
//     'property_tax_min': filter['propertyTaxYearlyMin'],
//     'property_tax_max': filter['propertyTaxYearlyMax'],
//     'maintenance_fees_min': filter['minMaintenance'],
//     'maintenance_fees_max': filter['maxMaintenance'],
//   };
//
//   numericFields.forEach((key, value) {
//     final cleaned = _cleanNumber(value);
//     if (cleaned != null) params.add('$key=$cleaned');
//   });
//
//   // ✅ Integer filters - skip 0/null
//   final intFields = {
//     'storeys_min': filter['minStoreys'],
//     'storeys_max': filter['maxStoreys'],
//     'from_year_built': filter['minYearBuilt'],
//     'to_year_built': filter['maxYearBuilt'],
//     'square_footage_min': filter['minSquare'],
//     'square_footage_max': filter['maxSquare'],
//
//   };
//
//   intFields.forEach((key, value) {
//     if (value is int && value > 0) {
//       params.add('$key=$value');
//     }
//   });
//
//   // ✅ String filters - skip empty
//   final stringFields = {
//     'common_interest': filter['ownerShipType'],
//     'building_type': filter['buildingType'],
//     'beds': filter['bedRoomsName'],
//     'baths': filter['bathRoomsName'],
//     'type':
//         filter['transactionType']
//             .toString()
//             .replaceAll("For", "")
//             .toLowerCase(),
//
//     'land_max':filter['maxLandSize'],
//     'land_min':filter['minLandSize'],
//     "buildingSize":filter['buildSized'].toString().replaceAll("[", "").replaceAll("]", ""),
//     "keywords":filter['keywords']??""
//   };
//
//   stringFields.forEach((key, value) {
//     if (value?.toString() != "0" && value?.toString().isNotEmpty == true) {
//       params.add('$key=${value.toString()}');
//     }
//   });
//
//   // ✅ Special flags
//   if (filter['ListingDetail']?.contains(headingListValue[0]) == true) {
//     params.add('open_house_only=1');
//   }
//   if (filter['ListingDetail']?.contains(headingListValue[1]) == true) {
//     params.add('livestream_only=1');
//   }
//
//   // ✅ Repeated params
//   final included = buildRepeatedQuery("property_include", filter["included"]);
//   final views = buildRepeatedQuery("property_view", filter["viewProperty"]);
//   if (included.isNotEmpty) params.add(included);
//   if (views.isNotEmpty) params.add(views);
//
//   return params;
// }

String? _cleanNumber(dynamic value) {
  if (value == null || value == 0 || value == "") return null;
  final str = value.toString().replaceAll(RegExp(r'[^\d]'), '');
  return str.isNotEmpty ? str : null;
}

String generateMapUrl(double centerLat, double centerLng, {double zoom = 10}) {
  // Dynamic delta calculation (matches real map APIs)
  final latDelta = 360 / (256 * pow(2, zoom)) * 2; // Latitude span
  final lngDelta =
      latDelta /
      cos(centerLat * pi / 180); // Longitude span (accounts for latitude)

  return '?type=sale&zoom_level=${zoom.toInt()}'
      '&lat_min=${(centerLat - latDelta).toStringAsFixed(2)}'
      '&lat_max=${(centerLat + latDelta).toStringAsFixed(2)}'
      '&lng_min=${(centerLng - lngDelta).toStringAsFixed(2)}'
      '&lng_max=${(centerLng + lngDelta).toStringAsFixed(2)}'
      '&center_lat=${centerLat.toStringAsFixed(2)}'
      '&center_lng=${centerLng.toStringAsFixed(2)}';
}
