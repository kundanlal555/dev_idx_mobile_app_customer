import '../../AppUtils/app_string.dart';

import '../../AppUtils/app_export_file.dart';
import '../../AppUtils/text_style.dart';
import '../../CommonWidget/common_form_dropDown.dart';
import '../../Model/property_filter_Model_response.dart';
import '../Controller/filter_building_controller.dart';

class LandFilterPage extends StatelessWidget {
  Filters filter;
  FilterBuildingController controller;

  LandFilterPage({required this.filter, required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    return controller.selectPropertyName == "Parking"
        ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            commonVerticalSpace(0.02),

            Padding(
              padding: EdgeInsets.only(left: 10),
              child: displayFilterHeading("Parking type"),
            ),
            commonVerticalSpace(0.01),
            ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: NeverScrollableScrollPhysics(),
              itemCount: filter.parkingTypes!.length,
              // Number of items to display in the list.
              // Builds each item in the list dynamically based on the index.
              itemBuilder: (BuildContext context, int index) {
                return Row(
                  children: [
                    SizedBox(
                        width: 40,
                        height: 35,
                        child: Checkbox(value: false, onChanged: (value) {})),

                    commonHorizontalSpace(0.01),

                    displayDropDownText("${filter.parkingTypes![index].label}")
                  ],
                );
              },
            ),
            commonVerticalSpace(0.02),
          ],
        )
        : controller.selectPropertyName == "Vacant Land"
        ? Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              commonVerticalSpace(0.02),
              displayFilterHeading("Land Size"),
              commonVerticalSpace(0.01),
              Row(
                children: [
                  SizedBox(
                    height: 40,
                    width: MediaQuery.of(context).size.width / 2.6,
                    child: FormDropDown(
                      selectedItem: (val) {
                        controller.setMinLandSize(val);
                      },
                      multiOption:
                          filter.landSizeAcres!.min!.map((data) {
                            return DropdownMenuItem<String>(
                              value: data.value.toString(),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: displayDropDownText(
                                  data.label.toString(),
                                ),
                              ),
                            );
                          }).toList(),
                      selectValue: controller.selectMinLandSize,

                      title: noMinText,
                    ),
                  ),
                  commonHorizontalSpace(0.015),
                  AppText(text: toText),
                  commonHorizontalSpace(0.015),
                  SizedBox(
                    height: 40,
                    width: MediaQuery.of(context).size.width / 2.6,
                    child: FormDropDown(
                      selectedItem: (val) {
                        controller.setMaxLandSize(val);
                      },
                      multiOption:
                      filter.landSizeAcres!.max!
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
                      selectValue: controller.selectMaxLandSize,
                      title: noMaxText,
                    ),
                  ),
                ],
              ),
              commonVerticalSpace(0.02),
              displayFilterHeading("Zoning type"),
              commonVerticalSpace(0.01),
              ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: NeverScrollableScrollPhysics(),
                itemCount: filter.zoningTypes!.length,
                // Number of items to display in the list.
                // Builds each item in the list dynamically based on the index.
                itemBuilder: (BuildContext context, int index) {
                  return Row(
                    children: [
                      SizedBox(
                        width: 35,
                        height: 35,
                        child: Checkbox(value: false, onChanged: (value) {}),
                      ),

                      displayDropDownText( filter.zoningTypes![index].value.toString())

                    ],
                  );
                },
              ),
              commonVerticalSpace(0.02),
            ],
          ),
        )
        : Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              commonVerticalSpace(0.01),
              displayFilterHeading("Land Size"),
              commonVerticalSpace(0.01),
              Row(
                children: [
                  SizedBox(
                    height: 40,
                    width: MediaQuery.of(context).size.width / 2.6,
                    child: FormDropDown(
                      selectedItem: (val) {
                        controller.setMinLandSize(val);
                      },
                      multiOption:
                          filter.landSizeAcres!.min!.map((data) {
                            return DropdownMenuItem<String>(
                              value: data.value.toString(),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child:displayDropDownText(data.label.toString(),),

                              ),
                            );
                          }).toList(),
                      selectValue: controller.selectMinLandSize,

                      title: noMinText,
                    ),
                  ),
                  commonHorizontalSpace(0.015),
                  AppText(text: toText),
                  commonHorizontalSpace(0.015),
                  SizedBox(
                    height: 40,
                    width: MediaQuery.of(context).size.width / 2.6,
                    child: FormDropDown(
                      selectedItem: (val) {
                        controller.setMaxLandSize(val);
                      },
                      multiOption:
                      filter.landSizeAcres!.max!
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

                      selectValue: controller.selectMaxLandSize,
                      title: noMaxText,
                    ),
                  ),
                ],
              ),
              commonVerticalSpace(0.02),
            ],
          ),
        );
  }
}
