import '../../common_grid_view_item.dart';

import '../AppUtils/app_export_file.dart';
import '../CommonWidget/common_grid_view_widget.dart';

class ShowProductPageComponent extends StatelessWidget {
  List<PropertyModel> propertyList;

  ShowProductPageComponent({required this.propertyList, super.key});

  @override
  Widget build(BuildContext context) {
    return




      CommonCourseGridView(
      itemCount: propertyList.length,
      childAspectRatio: 0.75,
      itemBuilder: (BuildContext p1, int index) {
        return CommonGridViewItem(
          onCLick: () {
            Navigator.pushNamed(
              context,
              dashboardItemDetailRoute,
              arguments: {
                "propertyType":  propertyList[index].propertyType??"",
                "buildingPrice":  propertyList[index].price,
                "numberOfBathRoom": propertyList[index].baths,
                "numberOfBedRoom": propertyList[index].beds,
                "numberOfArea": propertyList[index].squareFootageMin == null ? "sqft" : "${propertyList[index].squareFootageMin} sqft",
                "index": index,
                "address": propertyList[index].address,
                "postTime": calculateDaysBetween(propertyList[index].listedDate ?? DateTime.now()).toString(),

                "isLike": propertyList[index].like,
                "propertyId": propertyList[index].id.toString(),

                "description": propertyList[index].description,
                "propertyList":propertyList[index],
                "mls":propertyList[index].mlmNumber,
                "status":
                    propertyList[index]
                    .standardStatus,
                "threeViewMedia":
                propertyList[index].threeViewMedia??[],
                "videoMedia":
                propertyList[index].videoMedia??[],
                "buildingMedia":
                propertyList[index].imageMedia,
              },
            );
          },
          price: "\$${propertyList[index].price}",
          location: propertyList[index].address ?? "",
          like: propertyList[index].like ?? false,
          totalNumberBed: propertyList[index].beds ?? 0,
          totalNumberBathRoom: propertyList[index].baths ?? 0,
          squareFeet: "${propertyList[index].squareFootageMin ?? ""} sqft",
          imageUrl:propertyList[index].media!.isEmpty?"": propertyList[index].media?[0].mediaUrl ?? "",
        );
      },
    );
  }
}
