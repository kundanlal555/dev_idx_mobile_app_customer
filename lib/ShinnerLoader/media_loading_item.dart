import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class MediaLoadingItem extends StatelessWidget {
  int itemCrossAxisCount;

   MediaLoadingItem({super.key, required this.itemCrossAxisCount});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: itemCrossAxisCount,
        childAspectRatio: 2 / 2, // Portrait media ratio
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 40,
      itemBuilder: (context, index) {

        return ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: SizedBox(
            width: 380,
            height: 300,
            child: ShimmerWidget.rectangular(
              height: 25,
              width: MediaQuery.of(context).size.width / 7.2,
            ),
          ),
        );
      },
    );
  }
}
