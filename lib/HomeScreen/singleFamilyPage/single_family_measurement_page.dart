import '../../AppUtils/app_export_file.dart';

class SingleFamilyMeasurementPage extends StatelessWidget {

  HomeDetailProvider detailProvider;

  SingleFamilyMeasurementPage({required this.detailProvider, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(padding:EdgeInsets.only(left: 10,right: 10) ,
      child:

      ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: NeverScrollableScrollPhysics(),
      itemCount: detailProvider.propertyMeasurementElement.length,
      itemBuilder: (context, index) {
        final keys = detailProvider.propertyMeasurementElement.keys.toList();

        final key = keys[index];
        final List<dynamic> items = detailProvider.propertyMeasurementElement[key];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [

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
  }
}
