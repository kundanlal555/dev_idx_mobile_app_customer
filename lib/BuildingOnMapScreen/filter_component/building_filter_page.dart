import '../../AppUtils/app_export_file.dart';
import '../../AppUtils/app_string.dart';
import '../../AppUtils/text_style.dart';
import '../../CommonWidget/common_form_dropDown.dart';
import '../../Model/property_filter_Model_response.dart';
import '../Controller/filter_building_controller.dart';
import 'building_style_filter.dart';

class BuildingFilterPage extends StatelessWidget {
  Filters filter;
  FilterBuildingController controller;

  BuildingFilterPage({
    required this.filter,
    required this.controller,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          commonVerticalSpace(0.02),
          displayFilterHeading("Building type"),
          commonVerticalSpace(0.01),
          SizedBox(
            height: 45,
            child: FormDropDown(
              selectedItem: (val) {
                controller.setValueBuildingType(val);
              },
              multiOption:
                  filter.buildingTypes!.map((data) {
                    return DropdownMenuItem<String>(
                      value: data.value,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: displayDropDownText(data.label.toString()),
                      ),
                    );
                  }).toList(),
              selectValue: controller.buildingType,

              title: 'Property Type',
            ),
          ),
          commonVerticalSpace(0.02),
          controller.buildingType.toString().trim().toLowerCase().contains(
                "row/townhouse",
              )
              ? displayFilterHeading("Building style")
              : SizedBox(),
          controller.buildingType.toString().trim().toLowerCase().contains(
                "row/townhouse",
              )
              ? BuildingStyleFilter(filter: filter)
              : SizedBox(),

          controller.buildingType.toString().trim().toLowerCase().contains(
                "row/townhouse",
              )
              ? commonVerticalSpace(0.02)
              : commonVerticalSpace(0.0),
          displayFilterHeading("Maintenance Fees-Monthly"),
          commonVerticalSpace(0.01),
          Row(
            children: [
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width / 2.6,
                child: FormDropDown(
                  selectedItem: (val) {
                    controller.setMinMaintenanceFeeMonthly(val);
                  },

                  multiOption:
                      filter.maintenanceFeesMonthly!.min!
                          .where((data) => !data.visual) // 🔥 Filter FIRST
                          .map((data) {
                            return DropdownMenuItem<String>(
                              value: data.value.toString(),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: displayDropDownText(
                                  data.label.toString(),
                                ),
                              ),
                            );
                          })
                          .toList(),
                  selectValue: controller.maintenanceFeeMMonthlyMin,

                  title: noMinText,
                ),
              ),
              commonHorizontalSpace(0.02),
              AppText(text: toText),
              commonHorizontalSpace(0.02),
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width / 2.6,
                child: FormDropDown(
                  selectedItem: (val) {
                    controller.setMaxMaintenanceFeeMonthly(val);
                  },

                  multiOption:
                      filter.maintenanceFeesMonthly!.max!
                          .where((data) => !data.visual) // 🔥 Add filter
                          .map(
                            (data) => DropdownMenuItem<String>(
                              value:
                                  data.value
                                      .toString(), // 🔥 Use value, not label
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: displayDropDownText(
                                  data.label.toString(),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                  selectValue: controller.maintenanceFeeMonthlyMax,

                  title: noMaxText,
                ),
              ),
            ],
          ),
          commonVerticalSpace(0.02),
          displayFilterHeading("Property Tax-Yearly"),
          commonVerticalSpace(0.01),
          Row(
            children: [
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width / 2.6,
                child: FormDropDown(
                  selectedItem: (val) {
                    controller.setMinPropertyTax(val);
                  },
                  multiOption:
                      filter.propertyTaxYearly!.min!.map((data) {
                        return DropdownMenuItem<String>(
                          value: data.value.toString(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: displayDropDownText(data.label.toString()),
                          ),
                        );
                      }).toList(),
                  selectValue: controller.propertyTaxYearlyMin,

                  title: noMinText,
                ),
              ),
              commonHorizontalSpace(0.02),
              AppText(text: toText),
              commonHorizontalSpace(0.02),
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width / 2.6,
                child: FormDropDown(
                  selectedItem: (val) {
                    controller.setMaxPropertyTax(val);
                  },

                  multiOption:
                      filter.propertyTaxYearly!.max!
                          .where((data) => !data.visual) // 🔥 Filter FIRST
                          .map((data) {
                            return DropdownMenuItem<String>(
                              value: data.value.toString(),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: displayDropDownText(
                                  data.label.toString(),
                                ),
                              ),
                            );
                          })
                          .toList(),
                  selectValue: controller.propertyTaxYearlyMax,

                  title: noMaxText,
                ),
              ),
            ],
          ),
          commonVerticalSpace(0.02),
          displayFilterHeading("Year Built"),
          commonVerticalSpace(0.01),
          Row(
            children: [
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width / 2.6,
                child: FormDropDown(
                  selectedItem: (val) {
                    controller.setYearBuildMin(val);
                  },

                  multiOption:
                  filter.yearBuilt!.min!
                      .where((data) => !data.visual) // 🔥 Filter FIRST
                      .map((data) {
                    return DropdownMenuItem<String>(
                      value: data.value.toString(),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: displayDropDownText(
                          data.label.toString(),
                        ),
                      ),
                    );
                  })
                      .toList(),
                  selectValue: controller.yearlyBuildMin,

                  title: noMaxText,
                ),
              ),
              commonHorizontalSpace(0.02),
              AppText(text: toText),
              commonHorizontalSpace(0.02),
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width / 2.6,
                child: FormDropDown(
                  selectedItem: (val) {
                    controller.setYearBuildMax(val);
                  },

                  multiOption:
                  filter.yearBuilt!.max!
                      .where((data) => !data.visual) // 🔥 Filter FIRST
                      .map((data) {
                    return DropdownMenuItem<String>(
                      value: data.value.toString(),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: displayDropDownText(
                          data.label.toString(),
                        ),
                      ),
                    );
                  })
                      .toList(),
                  selectValue: controller.yearlyBuildMax,

                  title: noMaxText,
                ),
              ),
            ],
          ),
          commonVerticalSpace(0.02),
          displayFilterHeading("Storeys(total,above ground)"),
          commonVerticalSpace(0.01),
          Row(
            children: [
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width / 2.6,
                child: FormDropDown(
                  selectedItem: (val) {
                    controller.setStoreysBuildMin(val);
                  },
                  multiOption:
                      filter.storeyMinOptions!.map((data) {
                        return DropdownMenuItem<String>(
                          value: data.value.toString(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: displayDropDownText(data.label.toString()),
                          ),
                        );
                      }).toList(),
                  selectValue: controller.storeysMin,

                  title: noMinText,
                ),
              ),
              commonHorizontalSpace(0.02),
              AppText(text: toText),
              commonHorizontalSpace(0.02),
              SizedBox(
                height: 40,
                width: MediaQuery.of(context).size.width / 2.6,
                child: FormDropDown(
                  selectedItem: (val) {
                    controller.setStoreysBuildMax(val);
                  },

                  multiOption:
                  filter.storeyMaxOptions!
                      .where((data) => !data.visual) // 🔥 Filter FIRST
                      .map((data) {
                    return DropdownMenuItem<String>(
                      value: data.value.toString(),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: displayDropDownText(
                          data.label.toString(),
                        ),
                      ),
                    );
                  })
                      .toList(),
                  selectValue: controller.storeysMax,

                  title: noMaxText,
                ),
              ),
            ],
          ),
          commonVerticalSpace(0.02),
          displayFilterHeading("Exterior Building Size"),
          commonVerticalSpace(0.01),
          SizedBox(
            height: 40,

            child: FormDropDown(
              selectedItem: (val) {
                controller.setBuildingSize(val);
              },
              multiOption:
              filter.buildingSizeRangesSqft!.map((data) {
                return DropdownMenuItem<String>(
                  value: data.value.toString(),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: displayDropDownText(data.label.toString()),
                  ),
                );
              }).toList(),
              selectValue: controller.buildingSize,

              title: noMinText,
            ),
          ),
        ],
      ),
    );
  }
}
