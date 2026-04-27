import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class NotificationLoadingItem extends StatelessWidget {
  const NotificationLoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 20,
      itemBuilder: (context, index) {
        return ListTile(
          horizontalTitleGap: 0,

          contentPadding: EdgeInsets.zero,

          leading: CircleAvatar(
            radius: 50,
            child: ShimmerWidget.circular(height: 120, width: 120),
          ),
          title:  ShimmerWidget.rectangular(
            height: 25,
            width: 100,
          ),
          trailing: Padding(
            padding: EdgeInsets.only(left: 15, right: 15),
            child: SizedBox(
              width: 50,
              child: ShimmerWidget.rectangular(height: 25, width: 50),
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
