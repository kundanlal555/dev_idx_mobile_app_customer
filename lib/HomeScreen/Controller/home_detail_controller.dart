import 'dart:async';
import 'dart:math' as math;

import '../../AppUtils/app_export_file.dart';
import '../../Model/property_list_model_response.dart';

class HomeDetailProvider extends ChangeNotifier with WidgetsBindingObserver {
  int selectValue = -1;
  int heroTag = -1;
  final PropertyModel? _propertyModel;
  String propertyId = "";
  bool isLike = false;
  DateTime? _pageStartTime;
  bool _isPageActive = false;
  int _totalTimeOnPage = 0;

  PropertyModel? get propertyModel => _propertyModel;

  int get timeSpentOnPage => _totalTimeOnPage;
  Map<String, dynamic> propertyElement = {};

  List<dynamic> propertyItemElement = [];
  Map<String, dynamic> propertyBuildingElement = {};
  Map<String, dynamic> propertyMeasurementElement = {};
  Map<String, dynamic> propertyLandElement = {};
  Map<String, List<Room>> propertyRoomsElement = {};

  bool _loading = false;

  bool get loading => _loading;

  HomeDetailProvider(
    this.propertyId,
    this.heroTag,
    this.isLike,
    this._propertyModel,
  ) {
    WidgetsBinding.instance.addObserver(this);
    _startPageTimer();
    callAllFunctionsInParallel();
  }

  @override
  void dispose() {
    _pageStartTime = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  List<PropertyModel> propertyNearList = [];
  final _myRepo = PropertyProviderAPI();

  Future<void> callAllFunctionsInParallel() async {
    // await propertyHomeDetail();
    await propertyDetail();
    // Call setPropertyItem after all async operations complete

    setPropertyValue();
    setPropertyItem();
  }

  // 🔥 TIME TRACKING METHODS
  void _startPageTimer() {
    if (_isPageActive) return;
    _pageStartTime = DateTime.now();
    _isPageActive = true;
    debugPrint('⏱️ Started tracking MLS: ${_propertyModel?.mlmNumber}');
  }

  void _pausePageTime() {
    if (_isPageActive && _pageStartTime != null) {
      _totalTimeOnPage += DateTime.now().difference(_pageStartTime!).inSeconds;
      _isPageActive = false;
      _pageStartTime = null;
      debugPrint('⏸️ Paused: $_totalTimeOnPage seconds');
      notifyListeners();
    }
  }

  void _resumePageTime() {
    if (!_isPageActive) {
      _pageStartTime = DateTime.now();
      _isPageActive = true;
      debugPrint('▶️ Resumed tracking');
    }
  }

  int _getTotalTimeSpent() {
    return _totalTimeOnPage +
        (_isPageActive && _pageStartTime != null
            ? DateTime.now().difference(_pageStartTime!).inSeconds
            : 0);
  }

  Widget openPageListView(String index, HomeDetailProvider Provider) {
    switch (index) {
      case "Building":
        return SingleFamilyBuildingItemPage(detailProvider: Provider);
      case "Measurements":
        return SingleFamilyMeasurementPage(detailProvider: Provider);
      case "Land":
        return SingleFamilyLandItemPage(detailProvider: Provider);
      case "Rooms":
        return SingleFamilyRoomsItemPage(detailProvider: Provider);

      default:
        return SizedBox();
    }
  }

  void setSelectValue(int value) {
    if (selectValue != value) {
      selectValue = value;
    } else {
      selectValue = -1;
    }
    notifyListeners();
  }

  void setPropertyValue() {
    PropertyItem["Property Type"] =
        _propertyModel?.propertyType.toString() ?? "";
    PropertyItem["Annual Property Taxes"] =
        _propertyModel?.taxAnnualAmount == null
            ? ""
            : "\$${_propertyModel?.taxAnnualAmount.toString()}" ?? "";
    PropertyItem["Community Name"] =
        _propertyModel?.communityName.toString() ?? "";
    // PropertyItem["Square Footage"] =
    //     _propertyModel?.livingArea == null
    //         ? ""
    //         : "${_propertyModel?.livingArea} ${_propertyModel?.livingAreaUnits}";
    // PropertyItem["Title"] = _propertyModel?.commonInterest ?? "";
    PropertyItem["Building Type"] =
        _propertyModel?.structureType?.toList().join(",") ?? "";
    PropertyItem["Land Size"] =
        _propertyModel?.squareFootageMin == null
            ? ""
            : "${_propertyModel?.squareFootageMin ?? ""} ${"sqft"}" ?? "";
    PropertyItem["Neighbourhood Name"] = _propertyModel?.city.toString() ?? "";
    PropertyItem["Built in"] = _propertyModel?.yearBuilt.toString() ?? "";
    PropertyItem["Subdivision Name"] =
        _propertyModel?.subDivisionName.toString() ?? "";

    PropertyItem["Parcel Number"] = _propertyModel?.parcelNumber ?? "";
    PropertyItem["Parking Type"] =
        _propertyModel?.parkingFeatures?.toList().join(",") ?? "";
    // PropertyItem["Age Of Building"] = _propertyModel.yearBuilt.toString()  ?? "";
    // PropertyItem["Storeys"] = _propertyModel?.stories.toString() ?? "";
    PropertyItem["Total Parking Spaces"] =
        _propertyModel?.totalParkingSpaces ?? "";
    printLog("key", PropertyItem.toString());
    propertyElement = Map.fromEntries(
      PropertyItem.entries.where((entry) {
        final value = entry.value;
        return value != null &&
            value.trim().isNotEmpty &&
            value.toLowerCase() != 'null' &&
            value.toString().toLowerCase() != "0" &&
            value != "";
      }),
    );

    printLog("propertyElement", propertyElement.toString());
    notifyListeners();
  }

  void setBuildingValue() {
    propertyBuildingItem["Bathrooms"][0]["Bathroom"] =
        _propertyModel?.baths ?? 0;
    propertyBuildingItem["Bedrooms"][0]["Bedroom"] = _propertyModel?.beds ?? 0;
    // propertyBuildingItem["Bathrooms"][1]["Partial"] =
    //     _propertyModel?.bathroomsPartial ?? 0;
    // ;
    propertyBuildingItem["Building Feature"][0]["Features"] =
        _propertyModel?.buildingFeatures?.toList().join(",") ?? "";
    propertyBuildingItem["Building Feature"][1]["Foundation Type"] =
        _propertyModel?.foundationDetails?.toList().join(",") ?? "";
    // propertyBuildingItem["Building Feature"][2][""] =
    //     _propertyModel?.constructionMaterials?.toList().join(",") ?? "";
    propertyBuildingItem["Building Feature"][3]["Present Use"] = "";
    propertyBuildingItem["Building Feature"][4]["Structures"] =
        _propertyModel?.structureType?.toList().join(",") ?? "";
    propertyBuildingItem["Building Feature"][5]["Building Amenities"] = "";

    // propertyBuildingItem["Interior Feature"][0]["Appliances Included"] =
    //     _propertyModel?.appliances?.toList().join(",") ?? "";
    propertyBuildingItem["Heating & Cooling"][0]["Heating Type"] =
        _propertyModel?.heatingType ?? "";
    propertyBuildingItem["Heating & Cooling"][1]["Cooling"] =
        _propertyModel?.coolingType ?? "";

    propertyBuildingItem["Utilities"][0]["Utility Sewer"] =
        _propertyModel?.utilitySewer ?? "";
    // propertyBuildingItem["Utilities"][1]["Utility Type"] =
    //     _propertyModel?.utilities?.toList().join(",") ?? "";
    propertyBuildingItem["Utilities"][2]["Water"] =
        _propertyModel?.waterType ?? "";

    propertyBuildingItem["Exterior Features"][0]["Roof Style"] =
        _propertyModel?.roof?.toList().join(",") ?? "";
    propertyBuildingItem["Exterior Features"][1]["Exterior Finish"] =
        _propertyModel?.exteriorFinish ?? "";
    // propertyBuildingItem["Exterior Features"][2]["Pool Type"] =
    //     _propertyModel?.poolFeatures?.toList().join(",") ?? "";
    propertyBuildingItem["Neighbourhood Features"][0]["Community Features"] =
        _propertyModel?.communityFeatures?.toList().join(",") ?? "";
    propertyBuildingItem["Neighbourhood Features"][1]["Amenities Nearby"] =
        _propertyModel?.communityFeatures?.toList().join(",") ?? "";

    propertyBuildingItem["Maintenance or Condo Information"][0]["Maintenance Fees"] =
        "${_propertyModel?.associationFees ?? ""} ${_propertyModel?.associationFeeFrequency ?? ""}";
    // propertyBuildingItem["Maintenance or Condo Information"][1]["Maintenance Fees Include"] =
    //     _propertyModel?.associationFeeIncludes?.toList().join(",") ?? "";
    propertyBuildingItem["Parking"][0]["Total Parking Spaces"] =
        _propertyModel?.totalParkingSpaces.toString() ?? "";
    propertyBuildingItem["Parking"][0]["Parking Type"] =
        _propertyModel?.parkingFeatures?.toList().join(",") ?? "";

    propertyBuildingElement = cleanPropertyData(propertyBuildingItem);
    notifyListeners();
  }

  void setMeasurementValue() {
    // propertyMeasurementItem["Measurement"][0]["Square Footage"] =
    //     _propertyModel?.aboveGradeFinishedArea == null
    //         ? ""
    //         : "${_propertyModel?.aboveGradeFinishedArea} ${_propertyModel?.aboveGradeFinishedAreaUnits}";
    //
    // propertyMeasurementItem["Measurement"][1]["Total Finished Area"] =
    //     _propertyModel?.buildingAreaTotal == null
    //         ? ""
    //         : "${_propertyModel?.buildingAreaTotal} ${_propertyModel?.buildingAreaUnits}";

    propertyMeasurementElement = cleanPropertyData(propertyMeasurementItem);
    printLog(
      "cleanPropertyData(propertyMeasurementItem) $propertyMeasurementElement",
      cleanPropertyData(propertyMeasurementItem).toString(),
    );
  }

  void setLandValue() {
    propertyLandItem["Other Property Information"][0]["Zoning Description"] =
        _propertyModel?.zoningDescription ?? "";
    // propertyLandItem["Other Property Information"][1]["Lease Type"] =
    //     _propertyModel?.existingLeaseType?.toList().join(",") ?? "";
    propertyLandItem["Other Property Information"][2]["Access"] =
        _propertyModel?.accessibilityFeatures?.toList().join(",") ?? "";
    propertyLandItem["Other Property Information"][3]["Zoning Type"] =
        _propertyModel?.lotFeatures?.toList().join(",") ?? "";
    // propertyLandItem["Other Property Information"][4]["View"] =
    //     _propertyModel?.view?.toList().join(",") ?? "";

    propertyLandItem["Lot Feature"][0]["Landscape Features"] =
        _propertyModel?.lotFeatures?.toList().join(",") ?? "";
    // propertyLandItem["Lot Feature"][1]["Lease Type"] =
    //     _propertyModel?.existingLeaseType?.toList().join(",") ?? "";
    // propertyLandItem["Lot Feature"][2]["View"] =
    //     _propertyModel?.view?.toList().join(",") ?? "";

    // propertyLandItem["Waterfront Feature"][0]["Waterfront Name"] =
    //     _propertyModel?.waterfrontFeatures?.toList().join(",") ?? "";

    propertyLandElement = cleanPropertyData(propertyLandItem);
  }

  void setRoomsValue() {
    for (var room in _propertyModel?.rooms ?? []) {
      printLog("room.}", room.toString());
      propertyRoomsElement.putIfAbsent(room.roomLevel, () => []).add(room);
    }
  }

  void setPropertyItem() {
    if (propertyBuildingElement.isNotEmpty) {
      propertyItemElement.add("Building");
    }
    if (propertyMeasurementElement.isNotEmpty) {
      propertyItemElement.add("Measurements");
    }
    if (propertyLandElement.isNotEmpty) {
      propertyItemElement.add("Land");
    }
    if (propertyRoomsElement.isNotEmpty) {
      propertyItemElement.add("Rooms");
    }
    printLog("propertyRoomsElement", propertyRoomsElement.toString());
    printLog("propertyRoomsElement", propertyMeasurementElement.toString());
    printLog("propertyRoomsElement", propertyBuildingElement.toString());
    printLog("propertyItemElement", propertyItemElement.toString());
  }

  Future<void> propertyDetail() async {
    _loading = true;
    propertyNearList.clear();
    notifyListeners();
    var deviceId = await getDeviceId();
    final results = await Future.wait([
      _myRepo.propertyNearAPI(_propertyModel?.mlmNumber ?? ""),
      _myRepo.recentPropertyAPi(_propertyModel?.mlmNumber ?? "", deviceId),
    ]);
    final viewResponse = results[0] as ApiResponse<PropertyListModelResponse?>;
    final recentResponse = results[1] as ApiResponse<Response?>;

    if (viewResponse.success == false) {
    } else {
      var propertyModel = viewResponse.data;

      propertyNearList.addAll(propertyModel!.data!);
    }

    //
    // Future<void> propertyHomeDetail() async {
    //   _loading = true;
    //
    //   notifyListeners();
    //   ApiResponse<PropertyResponseModel?> response = await _myRepo
    //       .propertyDetailAPI(propertyId);
    //
    //   if (response.success == false) {
    //     showValidationDialog(response.message);
    //   } else {
    //     _propertyModel = response.data!.data[0];

    setBuildingValue();
    setMeasurementValue();
    setLandValue();
    // await setRoomsValue();
    //   }
    //
    _loading = false;
    notifyListeners();
  }

  Future<void> setLikeAPI(int index) async {
    if (isLike ?? false) {
      isLike = false;
    } else {
      isLike = true;
    }
    likePropertyAPI(index);
    notifyListeners();
  }

  Future<void> likePropertyAPI(index) async {
    ApiResponse<Response?> response = await _myRepo.getLikePropertyAPI(
      propertyId,
    );

    if (response.success == false) {
      showValidationDialog(response.message);
      if (isLike ?? false) {
        isLike = false;
      } else {
        isLike = true;
      }
    }
    printLog("isLike", isLike.toString());
    final homeModel = PrefUtils().getHomeModel();
    if (homeModel != null) {
      print(homeModel[index].address);
      homeModel[index].like = isLike;
      PrefUtils().homeDetailClear();
      PrefUtils().saveHomeModel(homeModel);
    }

    notifyListeners();
  }

  Future<void> viewProperty() async {
    try {
      final mlsNumber = _propertyModel?.mlmNumber ?? "";
      if (mlsNumber.isEmpty) {
        printLog("viewProperty", "MLS number is empty, skipping API calls");
        return;
      }

      final totalSeconds = math.max(1, _getTotalTimeSpent());
      printLog("viewProperty", "totalSeconds: $totalSeconds, mls: $mlsNumber");
      var deviceId = await getDeviceId();
      ApiResponse<Response?> response = await _myRepo.viewPropertyAPI({
        "mls_number": mlsNumber,
        "type": "system",
        "time_seconds": totalSeconds,
      });

      // Reset page tracking only if viewPropertyAPI succeeds
      if (response.success) {
        // Assuming isSuccess getter/method
        _pageStartTime = null;
        _isPageActive = false;
      }
    } catch (e, stackTrace) {
      printLog("viewProperty", "Error: $e\n$stackTrace");
      // Optionally rethrow or handle UI feedback
    } finally {
      notifyListeners();
    }
  }

  void setSimilarLike(int i) {
    if (propertyNearList[i].like ?? false) {
      propertyNearList[i].like = false;
    } else {
      propertyNearList[i].like = true;
    }
    likeSimilarPropertyAPI(i);
    notifyListeners();
  }

  Future<void> likeSimilarPropertyAPI(int i) async {
    ApiResponse<Response?> response = await _myRepo.getLikePropertyAPI(
      propertyNearList[i].id.toString() ?? "",
    );

    if (response.success == false) {
      showValidationDialog(response.message);
      if (propertyNearList[i].like ?? false) {
        propertyNearList[i].like = false;
      } else {
        propertyNearList[i].like = true;
      }
    }

    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('📱 AppLifecycle: $state');

    switch (state) {
      case AppLifecycleState.inactive:
        // Pause socket (don't disconnect - fast resume)
        viewProperty();
        break;

      case AppLifecycleState.resumed: // App to foreground
        viewProperty();
        break;
      case AppLifecycleState.detached: // App killed
        viewProperty();
        break;
      default:
        break;
    }
  }

  Future<void> exitPage({required int index, required bool like}) async {
    viewProperty();
  }
}
