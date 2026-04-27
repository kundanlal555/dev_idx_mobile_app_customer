import '../../ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class BuildingMapLoadingItem extends StatelessWidget {
  const BuildingMapLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        commonVerticalSpace(0.09),
        Padding(
          padding: const EdgeInsets.only(left: 10, right: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width / 1.4,
                height: 44,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, right: 10),
                  child: Container(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: ShimmerWidget.rectangular(height: 25, width: 120),
                  ),
                ),
              ),

              CircleAvatar(
                radius: 24,
                child: ShimmerWidget.circular(height: 120, width: 120),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: 10,
            top: 10,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerWidget.rectangular(height: 25, width: 120),
              Container(
                width: MediaQuery.of(context).size.width / 3.5,
                padding: EdgeInsetsGeometry.only(top: 3, bottom: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  border: Border.all(color: Color(0xffEBEBEB)),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: ShimmerWidget.rectangular(height: 25, width: 120),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
