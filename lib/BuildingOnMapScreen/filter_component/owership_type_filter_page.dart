import '../../AppUtils/text_style.dart';

import '../../AppUtils/app_export_file.dart';
import '../../CommonWidget/common_form_dropDown.dart';
import '../../Model/property_filter_Model_response.dart';
import '../Controller/filter_building_controller.dart';

class OwnershipTypeFilterPage extends StatelessWidget {
  Filters filter;
  FilterBuildingController controller;

  OwnershipTypeFilterPage({
    required this.filter,
    required this.controller,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return  Padding(
      padding: const EdgeInsets.only(left: 10,top: 10,right: 10,bottom: 10),
      child: SizedBox(
        height: 45,
        child: FormDropDown(
          selectedItem: (val) {
            controller.setOwnerShipType(val);

          },
          multiOption:
          filter.ownershipTypes!.map((data) {
            return DropdownMenuItem<String>(
              value: data.label,
              child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: displayDropDownText(data.label.toString())
              ),
            );
          }).toList(),
          selectValue: controller.selectOwnerShipType,

          title: 'OwnerShip Type',
        ),
      ),
    );
  }
}
