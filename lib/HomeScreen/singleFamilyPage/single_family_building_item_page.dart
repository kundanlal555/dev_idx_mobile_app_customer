import '../../AppUtils/app_export_file.dart';

class SingleFamilyBuildingItemPage extends StatelessWidget {
  HomeDetailProvider detailProvider;

  SingleFamilyBuildingItemPage({required this.detailProvider, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(padding:EdgeInsets.only(left: 10,right: 10) ,child:ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: NeverScrollableScrollPhysics(),
      itemCount: detailProvider.propertyBuildingElement.length,
      itemBuilder: (context, index) {
        final keys = detailProvider.propertyBuildingElement.keys.toList();

        final key = keys[index];
        final List<dynamic> items = detailProvider.propertyBuildingElement[key];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [

            displayHeading(keys[index]),

            ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, subIndex) {
                final mapItem = items[subIndex];
                final mapKey = mapItem.keys.first;
                final mapValue = mapItem[mapKey];

                return displayShowText(mapKey, mapValue.toString());
              },
            ),
            commonVerticalSpace(0.02),
          ],
        );
      },
    ));
    // return Padding(
    //   padding: EdgeInsets.only(left: 10, right: 10),
    //   child:
    //   // child: Column(
    //   //   crossAxisAlignment: CrossAxisAlignment.start,
    //   //   children: [
    //   //     displayHeading("Bedrooms"),
    //   //     displayShowText("Above Grade", "${ detailProvider.propertyModel.bedroomsAboveGrade??""}"),
    //   //     commonVerticalSpace(0.02),
    //   //     displayHeading("Bathrooms"),
    //   //     displayShowText("Total", "${ detailProvider.propertyModel.bedroomsTotal??""}"),
    //   //     displayShowText("Partial", "${ detailProvider.propertyModel.bathroomsPartial??""}"),
    //   //     commonVerticalSpace(0.02),
    //   //     displayHeading("Building Features"),
    //   //     displayShowText("Foundation Type", "${detailProvider.propertyModel.foundationDetails!.toList().join(",")}"),
    //   //     displayShowText("Architecture Style","${detailProvider.propertyModel.architecturalStyle!.toList().join(",")}"),
    //   //     displayShowText("Rental Equipment", "value"),
    //   //     displayShowText("Structures", "value"),
    //   //     commonVerticalSpace(0.02),
    //   //     displayHeading("Heating & Cooling"),
    //   //     displayShowText("Heating Type","${detailProvider.propertyModel.heating!.toList().join(",")}"),
    //   //     commonVerticalSpace(0.02),
    //   //     displayHeading("Utilities"),
    //   //     displayShowText("Utility Sewer","${detailProvider.propertyModel.sewer!.toList().join(",")}"),
    //   //     displayShowText("Water","${detailProvider.propertyModel.waterSource!.toList().join(",")}"),
    //   //     commonVerticalSpace(0.02),
    //   //     displayHeading("Exterior Features"),
    //   //     displayShowText("Maintenance Fees","${detailProvider.propertyModel.exteriorFeatures!.toList().join(",")}"),
    //   //     commonVerticalSpace(0.02),
    //   //     displayHeading("Parking"),
    //   //     displayShowText("Parking Type","${detailProvider.propertyModel.parkingFeatures!.toList().join(",")}"),
    //   //     commonVerticalSpace(0.02),
    //   //
    //   //   ],
    //   // ),
    // );
  }
}
