import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class NewMemberLoadingItem extends StatelessWidget {
  const NewMemberLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView.separated(

        padding: EdgeInsets.only(top: 10),
        itemCount: 20,
        itemBuilder: (context, index) {
          return       ListTile(

            horizontalTitleGap: 0,

            contentPadding: EdgeInsets.zero,

            leading:   CircleAvatar(
              radius: 50,
              child: ShimmerWidget.circular(height: 120, width: 120),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,

              children: [
                ShimmerWidget.rectangular(
                  height: 20,
                  width: MediaQuery.of(context).size.width / 1.6,
                ),
                commonVerticalSpace(0.007),
                ShimmerWidget.rectangular(
                  height: 20,
                  width: MediaQuery.of(context).size.width/ 1.6,
                )

              ],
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
      ),
    );
  }
}
