import 'dart:io';

import 'package:geolocator/geolocator.dart';

import '../../AppUtils/app_apple_location_service.dart';
import '../../AppUtils/app_export_file.dart';
import '../../AppUtils/google_Location_service.dart';
import '../../Model/property_list_model_response.dart';

class DashBoardController extends ChangeNotifier {
  bool _loading = false, _pagination = false;

  bool get loading => _loading;

  bool get pagination => _pagination;
  int _page = 1;
  int count = 100;
  final _myRepo = PropertyProviderAPI();
  List<PropertyModel> propertyList = [];

  String radius = "25";
  String address = "";
  LatLng? _currentPosition;
  var scrollController = ScrollController();

  Future<void> initCall() async {
    await determineLocation();
    await setAddress();
  }

  Future<void> call() async {

    await determineLocation();
    // await setAddress();
  }

  Future<void> propertyDetail(bool isRefresh) async {
    if (!_pagination) {
      if (isRefresh == false) {
        _loading = true;
        PrefUtils().homeDetailClear();
        propertyList.clear();
      }
      if (isRefresh == true) {
        _page=1;
      }
    }


    ApiResponse<PropertyListModelResponse?> response = await _myRepo
        .propertyAPI(_page, {});

    if (response.success == false) {
      showValidationDialog(
        response.message,

        onClick: () {
          propertyDetail(false);
        },
      );
    } else {
      var propertyModel = response.data;
      if (isRefresh == true) {
        PrefUtils().homeDetailClear();
        propertyList.clear();
      }
      propertyList.addAll(propertyModel!.data!);
      count = propertyModel.meta!.total ?? 0;
      PrefUtils().saveHomeModel(propertyList);

      printLog("propertyListpropertyList", "${propertyList.length}");
    }
    _pagination = false;
    _loading = false;
    notifyListeners();
  }

  void setScrollListener() {
    double itemHeight = 150; // Replace with actual item height

    scrollController.addListener(() {
      double triggerOffset = itemHeight * 10; // Scroll to item at index 5

      if (!_pagination && scrollController.position.pixels >= triggerOffset) {
        _pagination = true;
        _page++;
        printLog("Current page", _page.toString());
        printLog("Total count", count.toString());
        printLog("Current list size", propertyList.length.toString());
        if (propertyList.length < count) {
          propertyDetail(false); // API call for next page
        }
      }
    });
  }

  Future<void> setAddress() async {
    propertyList.clear();

    propertyList.addAll(PrefUtils().getHomeModel() ?? []);
    if (propertyList.isNotEmpty) {
      count = 100;
    }
    if (PrefUtils().getLocationPerson() == null) {
      address = "";

      propertyDetail(false);
    } else if (PrefUtils().getLocationPerson()!.description == "Clear") {
      address = "";
      radius = "25";
      propertyDetail(false);
    } else {
      address = "";
      radius = PrefUtils().getLocationPerson()?.placeId ?? "";
      PrefUtils().getLocationPerson()?.description == ""
          ? ""
          : address = PrefUtils().getLocationPerson()?.description ?? "";
      propertyList.isNotEmpty ? "" : propertyDetail(false);
      if (PrefUtils().getLocationPerson()?.description == "") {
        address = "";
      }
    }

    notifyListeners();
  }
  Future<void> determineLocation() async {
    _loading = true;
    notifyListeners();

    try {


      if (Platform.isIOS) {
       final result = await AppAppleLocationService().initializeLiveLocation();
        _currentPosition= result['latLng'];
        address = result['address'] as String? ?? result['description'] ?? "Amritsar";
        radius = result['placeId'] as String? ?? PrefUtils().getLocationPerson()?.placeId ?? "25";


      } else {
        final  result = await AppGoogleLocationService().initializeLiveLocation();
        final latLngData = result['latLng'];
        _currentPosition = LatLng(
          latLngData.latitude,   // Extracts double from ANY LatLng
          latLngData.longitude,  // Works for apple/google/any LatLng
        );

        address = result['address'] as String? ?? result['description'] ?? "Amritsar";
        radius = result['placeId'] as String? ?? PrefUtils().getLocationPerson()?.placeId ?? "25";


      }





      printLog("location", "✅ Location set: $_currentPosition | $address");

    } catch (e) {
      printLog("location", "❌ determineLocation error: $e");
      _currentPosition = null;
    } finally {
      _loading = false;
      notifyListeners();
      await propertyDetail(false);
    }
  }









  Future<void> setLikeAPI(String id, int index) async {
    if (propertyList[index].like ?? false) {
      propertyList[index].like = false;

      PrefUtils().getHomeModel()![index].like = false;
    } else {
      PrefUtils().getHomeModel()![index].like = true;
      propertyList[index].like = true;
    }
    likePropertyAPI(index, id);

    notifyListeners();
  }

  Future<void> likePropertyAPI(int index, String id) async {
    ApiResponse<Response?> response = await _myRepo.getLikePropertyAPI(id);

    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () {
          likePropertyAPI(index, id);
        },
      );
      if (propertyList[index].like ?? false) {
        propertyList[index].like = false;
      }
    }

    final homeModel = PrefUtils().getHomeModel();
    if (homeModel != null) {
      final targetId = propertyList[index].id;
      final elementIndex = homeModel.indexWhere(
        (element) => element.id == targetId,
      );
      if (elementIndex != -1) {
        homeModel[elementIndex].like = propertyList[index].like;
        PrefUtils().homeDetailClear();
        PrefUtils().saveHomeModel(homeModel);
      }
    }

    notifyListeners();
  }

  void setValueSinglePost(int index, bool isLike) {
    propertyList[index].like = isLike;
    notifyListeners();
  }

  void setRefreshFavourite() {
    if (PrefUtils().getHomeModel() != null) {
      propertyList.clear();
      propertyList.addAll(PrefUtils().getHomeModel()!);
      notifyListeners();
    }
  }

  void initializeLocationAndProperty() {
    call();
  }


}
