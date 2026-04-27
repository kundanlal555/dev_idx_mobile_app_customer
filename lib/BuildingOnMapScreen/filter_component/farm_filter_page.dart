import '../../AppUtils/text_style.dart';

import '../../AppUtils/app_export_file.dart';
import '../../Model/property_filter_Model_response.dart';
import '../Controller/filter_building_controller.dart';

class FarmFilterPage extends StatelessWidget {
  Filters filter;
  FilterBuildingController controller;
  FarmFilterPage({required this.filter,required this.controller,super.key});


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        commonVerticalSpace(0.015),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: displayFilterHeading("Farm type"),
        ),
       commonVerticalSpace(0.01),
       ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: NeverScrollableScrollPhysics(),
      itemCount: filter.farmTypes!.length, // Number of items to display in the list.
      // Builds each item in the list dynamically based on the index.
      itemBuilder: (BuildContext context, int index) {
        return Row(
          children: [
            SizedBox(
              width: 40,
              height: 35,
              child: Checkbox(
                value: false,
                onChanged: (value) {},
              ),
            ),
            commonHorizontalSpace(0.01),
            displayDropDownText("${filter.propertyViews[index].label}")
          ],
        );


      },
    )
      ],
    );
  }
}
