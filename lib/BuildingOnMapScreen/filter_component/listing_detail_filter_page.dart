import '../../AppUtils/app_export_file.dart';
import '../../AppUtils/text_style.dart';
import '../../Model/property_filter_Model_response.dart';
import '../Controller/filter_building_controller.dart';

class ListingDetailFilterPage extends StatelessWidget {
  Filters filter;
  FilterBuildingController controller;
  ListingDetailFilterPage({required this.filter,required this.controller,super.key});


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AppText(
        //   text: "Listed Since",
        //   textSize: 18.0,
        //   style: AppTextStyle.medium,
        //   color: AppColors.charcoalGrayLightColor,
        // ),
        // commonVerticalSpace(0.01),
        // CustomTextField(
        //   autofocus: true,
        //   keyboardType: TextInputType.emailAddress,
        //   hintText: "mm/dd/yyyy",
        //   cPadding: EdgeInsets.only(left: 10, top: 10),
        //
        //   numberOfLines: 1,
        // ),

        ListView.builder(
          shrinkWrap: true,

          padding: EdgeInsets.zero,
          physics: NeverScrollableScrollPhysics(),
          itemCount: headingListValue.length,
          // Number of items to display in the list.
          // Builds each item in the list dynamically based on the index.
          itemBuilder: (BuildContext context, int index) {
            return Row(
              children: [
                SizedBox(
                  width:35,
                  height: 35,
                  child: Checkbox(value:controller.selectListingDetail.contains(headingListValue[index]) , onChanged: (value) {

                    controller.setListDetailValue(index, value);
                  }),
                ),
                commonHorizontalSpace(0.01),

                displayDropDownText("${filter.propertyViews[index].label}")
              ],
            );
          },
        ),
        commonVerticalSpace(0.02),
      ],
    );
  }
}
