import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class LinkLoadingItem extends StatelessWidget {
  const LinkLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return  ListView.separated(
      padding: const EdgeInsets.only(left: 15, right: 15),
      itemCount: 30,
      // Number of items to display in the list.
      // Builds each item in the list dynamically based on the index.
      itemBuilder: (BuildContext context, int index) {
        return Container(
          padding: const EdgeInsets.all(10),

          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerWidget.rectangular(
                height: 25,
                width: MediaQuery.of(context).size.width ,
              ),
              commonVerticalSpace(0.01),
              Align(
                alignment: Alignment.bottomRight,
                child: ShimmerWidget.rectangular(
                  height: 25,
                  width: MediaQuery.of(context).size.width / 4,
                ),
              ),
            ],
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return Padding(padding: EdgeInsets.all(5));
      },
    );
  }
}
