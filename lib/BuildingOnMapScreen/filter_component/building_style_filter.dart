import '../../AppUtils/app_export_file.dart';
import '../../Model/property_filter_Model_response.dart';

class BuildingStyleFilter extends StatelessWidget {
  Filters filter;
  BuildingStyleFilter({required this.filter,super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: NeverScrollableScrollPhysics(),
      itemCount: filter.buildingStyles.length, // Number of items to display in the list.
      // Builds each item in the list dynamically based on the index.
      itemBuilder: (BuildContext context, int index) {
        return Row(
          children: [
            Checkbox(
              value: false,
              onChanged: (value) {},
            ),
            AppText(
              text:"${filter.buildingStyles[index].label}" ,

            ),
          ],
        );


      },
    );
  }
}
