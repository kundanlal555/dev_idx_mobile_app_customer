import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class MessageLoadingItem extends StatelessWidget {
  const MessageLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
  return ListView.separated(
      padding: EdgeInsets.zero,

      itemCount: 20,
      itemBuilder: (context, index) {
        return       ListTile(
          horizontalTitleGap: 0,

          contentPadding: EdgeInsets.zero,

          leading: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 50,
                child: ShimmerWidget.circular(height: 120, width: 120),
              ),

              Positioned(
                right: 20,
                bottom: -1,
                child:   CircleAvatar(
                  radius: 8,
                  child: ShimmerWidget.circular(height: 15, width: 15),
                ),
              ),
            ],
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,

            children: [
              ShimmerWidget.rectangular(
                height: 25,
                width: MediaQuery.of(context).size.width / 2.2,
              ),
              commonVerticalSpace(0.005),
              ShimmerWidget.rectangular(
                height: 25,
                width: MediaQuery.of(context).size.width/2.2,
              )

            ],
          ),
          trailing: SizedBox(
            width:100,
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShimmerWidget.rectangular(
                    height: 25,
                    width: MediaQuery.of(context).size.width ,
                  ),

                ],
              ),
            ),
          ),
        );
      },
    separatorBuilder: (context, index) {
      return Padding(
        padding: EdgeInsets.only(left: 15, right: 15),
        child: Divider(
          //     color:
          // Color(0xffE0E0E0)
        ),
      );
    },
    );



  }
}
