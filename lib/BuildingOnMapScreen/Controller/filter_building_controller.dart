import 'package:flutter/cupertino.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/src/material/range_slider_parts.dart';
import '../../AppUtils/app_data_item.dart';

import '../../AppUtils/app_constant.dart';
import '../../Model/property_filter_Model_response.dart';

class FilterBuildingController extends ChangeNotifier {
  Filters filter;
  List<String> transactionType = [];
  double minPrice = 0.0, maxPrice = 0.0;
  double minSquare = 0.0, maxSquare = 0.0;
  String selectBedrooms = "";
  String selectBathrooms = "";
  int selectPropertyType = -1;
  String selectSoldLast = "";
  List<String> selectedFilter = [];
  bool selectResidential = true;
  List<String> selectedSoldFilter = [
    "Property type",
    "Building",
    "Land",
    "Ownership type",
  ];
  List<String> selectListingDetail = [];
  String selectPropertyName = "";
  List<String> selectIncludedList = [];
  List<String> selectViewPropertyList = [];
  List<String> selectBuildingStyleList = [];
  String transactionTaber = "For Sale";

  // Controllers
  TextEditingController minPriceController = TextEditingController();
  TextEditingController maxPriceController = TextEditingController();
  TextEditingController minSquareController = TextEditingController();
  TextEditingController maxSquareController = TextEditingController();
  TextEditingController searchController = TextEditingController();

  String selectMinLandSize = "";
  String selectMaxLandSize = "";
  String selectOwnerShipType = "";
  String maintenanceFeeMMonthlyMin = "";
  String maintenanceFeeMonthlyMax = "";
  String propertyTaxYearlyMin = "";
  String propertyTaxYearlyMax = "";
  String yearlyBuildMin = "";
  String yearlyBuildMax = "";
  String storeysMin = "";
  String storeysMax = "";
  String buildingType = "";
  String buildingSize="";
  Map<String, dynamic> userFilter;

  FilterBuildingController({required this.filter, required this.userFilter}) {
    printLog("d",userFilter.toString());

    setTransactionType();
    selectedFilter.addAll(headingFilter);
    setValueUserFilter();
  }
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// 🔥 REUSABLE: Safe post-frame UI update
  void updateUI() {
    printLog("_disposed", _disposed.toString());
    if (_disposed) return;


      if (!_disposed) {
        notifyListeners();
      }

  }
  void setTransactionType() {
    selectPropertyType = -1;
    transactionType =
        filter.transactionTypes!.map((element) => element.label ?? "").toList();

    minPriceController.text = "";
    minSquareController.text = "";

    maxSquareController.text = "";

    minPrice = 0;
    maxPrice = filter.price!.max![filter.price!.max!.length - 1].value ?? 0.0;
    maxSquare =
        filter
            .squareFootage!
            .max![filter.squareFootage!.max!.length - 1]
            .value ??
        0.0;
  }

  void setPriceRangeValue(RangeValues value) {
    minPrice = value.start;
    printLog("value", value.toString());
    maxPrice = value.end;
    minPriceController.text = minPrice.toInt().toString();
    maxPriceController.text = maxPrice.toInt().toString();
    updateUI();
  }

  void setPriceMax(String value) {
    if (value != "" &&
        filter.price!.max![filter.price!.max!.length - 1].value! > maxPrice) {
      maxPrice = double.parse(value);
      updateUI();
    }
  }

  void setPriceMin(String value) {
    if (value != "" && minPrice < double.parse(value)) {
      minPrice = double.parse(value);
      updateUI();
    }
  }

  void setBedroomsValue(int index) {
    selectBedrooms = filter.bedroomOptions?[index].value ?? "0";
    updateUI();
  }

  void setBathrooms(int index) {
    selectBathrooms = filter.bathroomOptions?[index].value ?? "0";
    updateUI();
  }

  void setFilterByType(String type) {
    if (selectResidential == true) {
      switch (type) {
        case "Condo":
          selectedFilter.clear();
          selectedFilter.addAll(condoFilter);
          break;
        case "Residential":
          selectedFilter.clear();
          selectedFilter.addAll(ResidentialFilter);

          break;
        case "Vacant Land":
          selectedFilter.clear();
          selectedFilter.addAll(vacantLandFilter);
          break;
        case "Recreational":
          selectedFilter.clear();
          selectedFilter.addAll(recreationalFilter);

          break;
        case "Multi Family":
          selectedFilter.clear();
          selectedFilter.addAll(multiFamilyFilter);
          break;
        case "Parking":
          selectedFilter.clear();
          selectedFilter.addAll(parkingFilter);

          break;
        case "Agriculture":
          selectedFilter = [];
          print(agricultureFilter);
          selectedFilter.clear();
          selectedFilter.addAll(agricultureFilter);

          break;
        case "Condo Sold":
          selectedFilter.clear();
          selectedFilter.addAll(condoSoldFilter);
          break;

        case "Residential Sold":
          selectedFilter.clear();
          selectedFilter.addAll(recreationalSoldFilter);

          break;
        case "Vacant Land Sold":
          selectedFilter.clear();
          selectedFilter.addAll(vacantLandSoldFilter);
          break;
        case "Recreational Sold":
          selectedFilter.clear();
          selectedFilter.addAll(recreationalSoldFilter);

          break;
        case "Multi Family Sold":
          selectedFilter.clear();
          selectedFilter.addAll(multiFamilySoldFilter);
          break;
        case "Parking Sold":
          selectedFilter.clear();
          selectedFilter.addAll(parkingSoldFilter);

          break;
        case "Agriculture Sold":
          selectedFilter.clear();
          selectedFilter.addAll(agricultureSoldFilter);

          break;
        default:
          selectedFilter.clear();
          selectedFilter.addAll(headingFilter);

          break;
      }
    } else {
      switch (type) {
        case "Condo":
          selectedFilter.clear();
          selectedFilter.addAll(condoFilter);
          break;
        case "Residential":
          selectedFilter.clear();
          selectedFilter.addAll(ResidentialFilter);
          break;
        case "Vacant Land":
          selectedFilter.clear();
          selectedFilter.addAll(commercialVacantLandFilter);
          break;
        case "Recreational":
          selectedFilter.clear();
          selectedFilter.addAll(commercialMultiFamilyFilter);

          break;
        case "Multi Family":
          selectedFilter.clear();
          selectedFilter.addAll(commercialMultiFamilyFilter);
          break;
        case "Parking":
          selectedFilter.clear();
          selectedFilter.addAll(parkingFilter);
          break;
        case "Agriculture":
          selectedFilter.clear();
          selectedFilter.addAll(commercialMultiFamilyFilter);

          break;
        case "Condo Sold":
          selectedFilter.clear();
          selectedFilter.addAll(condoSoldFilter);
          break;

        case "Residential Sold":
          selectedFilter.clear();
          selectedFilter.addAll(recreationalSoldFilter);

          break;
        case "Vacant Land Sold":
          selectedFilter.clear();
          selectedFilter.addAll(commercialVacantLandFilter);
          break;
        case "Recreational Sold":
          selectedFilter.clear();
          selectedFilter.addAll(recreationalSoldFilter);

          break;
        case "Multi Family Sold":
          selectedFilter.clear();
          selectedFilter.addAll(commercialMultiFamilyFilter);
          break;
        case "Parking Sold":
          selectedFilter.clear();
          selectedFilter.addAll(parkingSoldFilter);

          break;
        case "Agriculture Sold":
          selectedFilter.clear();
          selectedFilter.addAll(commercialAgricultureFilter);

          break;
        default:
          selectedFilter.clear();
          selectedFilter.addAll(headingFilter);

          break;
      }
    }
    selectPropertyName = type;
    // ✅ Post-frame notification
    SchedulerBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void setSoldLastValue(String value) {
    selectSoldLast = value;
    updateUI();
  }

  void setPropertyValue(int index) {
    printLog("setPropertyValue", index.toString());

    if (selectPropertyType == index) {
      selectPropertyType = -1;
    } else {
      selectPropertyType = index;
    }

    updateUI();
  }

  void setSquareValue(RangeValues value) {
    minSquare = value.start;
    maxSquare = value.end;
    minSquareController.text = minSquare.toInt().toString();
    maxSquareController.text = maxSquare.toInt().toString();
    updateUI();
  }

  void setBuildingStyleValue(String value) {
    if (!selectBuildingStyleList.contains(value)) {
      selectBuildingStyleList.add(value);
    } else {
      selectBuildingStyleList.remove(value);
    }
    updateUI();
  }

  void setIncludedValue(String value) {
    if (!selectIncludedList.contains(value)) {
      selectIncludedList.add(value);
    } else {
      selectIncludedList.remove(value);
    }
    updateUI();
  }

  void setViewPropertyValue(String value) {
    if (!selectViewPropertyList.contains(value)) {
      selectViewPropertyList.add(value);
    } else {
      selectViewPropertyList.remove(value);
    }
    updateUI();
  }

  void setMinLandSize(String? value) {
    selectMinLandSize = value ?? "";
    selectMaxLandSize = "";

    final minValue = double.tryParse(value ?? '0') ?? 0.0;
    filter.landSizeAcres?.max?.forEach((element) {
      if (minValue > 0 && element.value! < minValue) {
        element.visual = true; // Hide smaller values
      } else {
        element.visual = false; // Show
      }
    });
    updateUI();
  }


  void setMaxLandSize(String value) {
    selectMaxLandSize = value;
    updateUI();
  }

  void setOwnerShipType(String value) {
    if (selectOwnerShipType != value) {
      selectOwnerShipType = value;
      updateUI();
    }
  }

  void setMaxMaintenanceFeeMonthly(String value) {
    maintenanceFeeMonthlyMax = value;

    updateUI();
  }

  void setMinMaintenanceFeeMonthly(String? value) {
    maintenanceFeeMMonthlyMin = value!;

    maintenanceFeeMonthlyMax = "";
    final minValue = double.tryParse(value ?? '0') ?? 0.0;
    filter.maintenanceFeesMonthly?.max?.forEach((element) {
      if (minValue > 0 && element.value! < minValue) {
        element.visual = true; // Hide smaller values
      } else {
        element.visual = false; // Show
      }
    });

    updateUI();
  }

  void setMaxPropertyTax(String value) {
    propertyTaxYearlyMax = value;
    updateUI();
  }

  void setMinPropertyTax(String value) {
    propertyTaxYearlyMin = value;

    propertyTaxYearlyMax = "";
    final minValue = double.tryParse(value ?? '0') ?? 0.0;

    filter.propertyTaxYearly?.max?.forEach((element) {
      if (minValue > 0 && element.value! < minValue) {
        element.visual = true; // Hide smaller values
      } else {
        element.visual = false; // Show
      }
    });
    updateUI();
  }

  void setYearBuildMin(String value) {
    yearlyBuildMin = value;
    yearlyBuildMax = "";





    updateUI();
  }

  void setYearBuildMax(String value) {
    yearlyBuildMax = value;
    updateUI();
  }

  void setBuildingSize(String value) {
    buildingSize = value;
    updateUI();
  }


  void setStoreysBuildMin(String value) {
    storeysMin = value;
    storeysMax = "";



    final minValue = double.tryParse(value ?? '0') ?? 0.0;
    final maxOptions = filter.storeyMaxOptions;

    if (maxOptions != null) {
      for (final element in maxOptions) {
        // Safe parsing for dynamic/mixed types from JSON
        final elementValue = double.tryParse(
            element.value?.toString() ?? '0') ?? 0.0;
        element.visual = (minValue > 0 && elementValue < minValue);
      }
      }
    updateUI();
  }


  void setStoreysBuildMax(String value) {
    storeysMax = value;
    updateUI();
  }

  void setValueBuildingType(String value) {
    if (buildingType != value) {
      buildingType = value;
      updateUI();
    }
  }

  void resetFilter() {
    selectMinLandSize = "";
    selectMaxLandSize = "";
    selectOwnerShipType = "";
    maintenanceFeeMMonthlyMin = "";
    selectBathrooms = "";
    selectBedrooms = "";
    transactionTaber = "For Sale";
    maintenanceFeeMonthlyMax = "";
    propertyTaxYearlyMin = "";
    propertyTaxYearlyMax = "";
    yearlyBuildMin = "";
    yearlyBuildMax = "";
    storeysMin = "";
    storeysMax = "";
    buildingType = "";
    selectPropertyName = "";
    selectIncludedList = [];
    selectViewPropertyList = [];
    selectBuildingStyleList = [];
    minPriceController.text = "";
    maxPriceController.text = "";
    selectSoldLast = "";
    buildingSize="";
    searchController.text="";
    minPrice = 0;
    minSquare=0.0;
    minSquareController.text="";
    maxPrice = filter.price!.max![filter.price!.max!.length - 1].value ?? 0.0;
    maxSquare =
        filter
            .squareFootage!
            .max![filter.squareFootage!.max!.length - 1]
            .value ??
        0.0;
    notifyListeners();
  }

  void setValueUserFilter() {

    setTransactionTabberValue(userFilter["transactionType"]??"For Sale");
    if (userFilter.isNotEmpty) {
      final minPrice = userFilter["minPrice"];
      final maxPrice = userFilter["maxPrice"];
      if (minPrice != null &&
          maxPrice != null && maxPrice!=0.0 && maxPrice!=0.0   ) {
        setPriceRangeValue(RangeValues(minPrice, maxPrice));
      }

      buildingType = userFilter["buildingType"] ?? buildingType;

      final minSquare = userFilter["minSquare"];
      final maxSquare = userFilter["maxSquare"];
      if (minSquare != null &&
          maxSquare != null
          && minSquare!=0.0 && maxSquare!=0.0) {
        setSquareValue(RangeValues(minSquare, maxSquare));
      }

      final maxMaintenance = userFilter["maxMaintenance"];
      if (maxMaintenance != null) {
        setMinMaintenanceFeeMonthly(maxMaintenance);
      }

      final minMaintenance = userFilter["minMaintenance"];
      if (minMaintenance != null) {
        setMaxMaintenanceFeeMonthly(minMaintenance);
      }

      final minYearBuilt = userFilter["minYearBuilt"];
      if (minYearBuilt != null) {
        setYearBuildMin(minYearBuilt);
      }

      final maxYearBuilt = userFilter["maxYearBuilt"];
      if (maxYearBuilt != null) {
        setYearBuildMax(maxYearBuilt);
      }

      final minStoreys = userFilter["minStoreys"];
      if (minStoreys != null) {
        setStoreysBuildMin(minStoreys);
      }

      final maxStoreys = userFilter["maxStoreys"];
      if (maxStoreys != null) {
        setStoreysBuildMax(maxStoreys);
      }

      final viewProperty = userFilter["viewProperty"];
      if (viewProperty is Iterable) {
        selectViewPropertyList
          ..clear()
          ..addAll(viewProperty.cast());
      }

      final included = userFilter["included"];
      if (included is Iterable) {
        selectIncludedList
          ..clear()
          ..addAll(included.cast());
      }

      final minLandSize = userFilter["minLandSize"];
      if (minLandSize != null) {
        selectMinLandSize = minLandSize.toString();
      }

      final maxLandSize = userFilter["maxLandSize"];
      if (maxLandSize != null) {
        selectMaxLandSize = maxLandSize.toString();
      }

      final selectProperty = userFilter["selectPropertyName"];
      if (selectProperty != null) {
        selectPropertyName = selectProperty.toString();
      }

      final taxMin = userFilter["propertyTaxYearlyMin"];
      if (taxMin != null) {
        setMinPropertyTax(taxMin.toString());
      }

      final taxMax = userFilter["propertyTaxYearlyMax"];
      if (taxMax != null) {
        setMaxPropertyTax(taxMax.toString());
      }

      final soldLast = userFilter["selectSoldLast"];
      if (soldLast != null) {
        selectSoldLast = soldLast;
      }

      final bedRoomsSized = userFilter["bedRooms"];
      if (bedRoomsSized != null) {
        selectBedrooms = bedRoomsSized;
      }
      final bathroomRoomsSized = userFilter["Bathrooms"];
      if (bathroomRoomsSized != null) {
        selectBathrooms = bathroomRoomsSized;
      }
      final keywords = userFilter["keywords"];
      if (keywords != "") {
        searchController.text = keywords;
      }

      final buildSized = userFilter["buildSized"];
      if (buildSized != null) {
        buildingSize = buildSized;
      }
      final listingDetail = userFilter["ListingDetail"];
      if (listingDetail != null && listingDetail != []) {
        if (listingDetail.contains(headingListValue[0])) {
          userFilter["openHousesOnly"] = true;
        } else {
          userFilter["openHousesOnly"] = false;
        }
        if (listingDetail.contains(headingListValue[1])) {
          userFilter["liveStreamsOnly"] = true;
        } else {
          userFilter["openHousesOnly"] = false;
        }
      }
    }
    notifyListeners();
  }

  void setTransactionTabberValue(String value) {
    transactionTaber = value;
    updateUI();
  }

  void setResidentialValue(bool value) {
    selectResidential = value;
    selectedFilter.clear();
    if (selectResidential == true) {
      selectedFilter.addAll(headingFilter);
    } else {
      selectedFilter.addAll(headingCommerciaFilter);
    }
    resetFilter();
    updateUI();
  }

  void setListDetailValue(int index, value) {
    if (index == 0) {
      userFilter["openHousesOnly"] = value;
    } else if (index == 1) {
      userFilter["liveStreamsOnly"] = value;
    } else {
      userFilter["listingWithVisible"] = value;
    }
    selectListingDetail.contains(headingListValue[index])
        ? selectListingDetail.remove(headingListValue[index])
        : selectListingDetail.add(headingListValue[index]);
    notifyListeners();
  }
}
