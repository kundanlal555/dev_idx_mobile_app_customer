import 'dart:convert';
import 'dart:io';
import 'package:apple_maps_flutter/apple_maps_flutter.dart' as apple;
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import '../../ManageNeighborhoodScreen/Controller/apple_place_controller.dart';

import '../../AppUtils/app_export_file.dart';
import '../../Model/location_model_response.dart';

class SelectedPlace {
  final String description;
  final String placeId;
  final double? lat;
  final double? lng;
  final String? propertyType;

  SelectedPlace({
    required this.description,
    required this.placeId,
    this.lat,
    this.lng,
    this.propertyType,
  });

  factory SelectedPlace.fromMap(Map<String, dynamic> map) {
    return SelectedPlace(
      description: map['description'] as String,
      placeId: map['placeId'] as String,
      lat: map['lat'] != null ? (map['lat'] as num).toDouble() : null,
      lng: map['lng'] != null ? (map['lng'] as num).toDouble() : null,
      propertyType:
          map['propertyType'] != null ? (map['propertyType'] as String) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'placeId': placeId,
      'lat': lat,
      'lng': lng,
      "propertyType": propertyType,
    };
  }

  String toJson() => json.encode(toMap());

  factory SelectedPlace.fromJson(String source) =>
      SelectedPlace.fromMap(json.decode(source));
}

class PlaceProvider with ChangeNotifier {

  bool isSuggestList = false;
  final _myRepo = PropertyProviderAPI();
  final SuggestionsController<LocationModelResponseDatum>
  suggestionsController = SuggestionsController();
  TextEditingController searchTextController = TextEditingController();
  SelectedPlace? _selectedPlace;
  SelectedPlace? get selectedPlace => _selectedPlace;
  final TextEditingController controller = TextEditingController();
  List<LocationModel> locationSearchList = [];
  final double _sliderValue = 25;
  String address = "";
  String propertyType = "";
  final bool _loading = false;
  Map<String, List<LocationModel>> location = {};

  double get sliderValue => _sliderValue;

  Future<List<LocationModelResponseDatum>> getLocationSuggestions(
    String query,
  ) async {
    if( query.isNotEmpty) {
      ApiResponse<LocationModelResponse?> response = await _myRepo
          .locationSearchResponse(query);

      if (response.success == false) {
        showValidationDialog(response.message);
        return [];
      } else {
        return response.data?.data ?? [];
      }
    }
    return [];
  }

  void setSelectedPlace({
    required String description,
    required String placeId,
    required BuildContext context,
    double? lat,
    double? lng,
  }) {
    if (Platform.isIOS) {
      _selectedPlace = SelectedPlace(
        description: description,
        placeId: placeId,
        lat: lat,
        lng: lng,
      );
      Provider.of<ApplePlaceController>(
        context,
        listen: false,
      ).updatePosition(apple.LatLng(lat ?? 0.0, lng ?? 0.0));
    } else {
      printLog("key", description);
      _selectedPlace = SelectedPlace(
        description: description,
        placeId: placeId,
        lat: lat,
        lng: lng,
      );
      Provider.of<GooglePlaceController>(
        context,
        listen: false,
      ).updatePosition(google.LatLng(lat ?? 0.0, lng ?? 0.0));
    }

    notifyListeners();
  }

  void setValueSuggestValue(bool isSuggestList) {
    this.isSuggestList = isSuggestList;
  }

  void initcall(BuildContext context) {
    setSelectedPlace(
      context: context,
      description: PrefUtils().getLocationPerson()?.description ?? "",
      placeId: PrefUtils().getLocationPerson()?.placeId ?? "",
      lat: PrefUtils().getLocationPerson()?.lat,
      lng: PrefUtils().getLocationPerson()?.lng,
    );
  }

  void setClearSearch() {
    FocusManager.instance.primaryFocus?.unfocus();
    searchTextController.text = "";
    notifyListeners();
  }
}
