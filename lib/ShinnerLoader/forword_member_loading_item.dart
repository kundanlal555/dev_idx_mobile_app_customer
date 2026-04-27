import 'package:idx_client_app/ShinnerLoader/shimmer_widget.dart';

import '../AppUtils/app_export_file.dart';

class ForwardMemberLoadingItem extends StatelessWidget {
  bool ?isVisualButton;
   ForwardMemberLoadingItem({
     this.isVisualButton=true,
    super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: isVisualButton??true?NeverScrollableScrollPhysics():null,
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
            width: MediaQuery.of(context).size.width / 1.2,
          ),
          trailing:
          isVisualButton??true?
          SizedBox(
            width: 70,
            child: CircleAvatar(
              radius: 15,
              child: ShimmerWidget.circular(height: 25, width: 25),
            ),
          ):SizedBox.shrink()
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
