import '../../AppUtils/text_style.dart';

import '../../AppUtils/app_export_file.dart';
import '../../Model/property_filter_Model_response.dart';
import '../Controller/filter_building_controller.dart';

class ViewPropertyFilter extends StatelessWidget {
  Filters filter;
  FilterBuildingController controller;
  ViewPropertyFilter({required this.filter,required this.controller,super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: NeverScrollableScrollPhysics(),
      itemCount: filter.propertyViews.length, // Number of items to display in the list.
      // Builds each item in the list dynamically based on the index.
      itemBuilder: (BuildContext context, int index) {
        return Row(

          children: [
            SizedBox(
              width:40,
              height: 35,
              child: Checkbox(

                value: controller.selectViewPropertyList.contains(filter.propertyViews[index].label)?true:false,
                onChanged: (value) {
                  controller.setViewPropertyValue(filter.propertyViews[index].label??"");
                },
              ),
            ),
            commonHorizontalSpace(0.01),

            displayDropDownText("${filter.propertyViews[index].label}")

          ],
        );


      },
    );
  }
}
