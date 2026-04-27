import '../AppUtils/app_export_file.dart';
class ChatNotificationPage extends StatelessWidget {
  const ChatNotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: chatSettingIcon.length,

      itemBuilder: (context, i) {
        return ListTile(
          leading: Container(
            width: 45,
            height: 45,
            clipBehavior: Clip.antiAliasWithSaveLayer,
            decoration: BoxDecoration(shape: BoxShape.circle),
            child: NetworkImageWidget(
              lastName: "",
              imageUrl:
              "https://pinnacle.works/wp-content/uploads/2022/06/dummy-image.jpg",
              firstName: "firstName",
              fit: BoxFit.cover,
            ),
          ),

          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                text: "Subah Kapoor",
                style: AppTextStyle.medium,
                textSize: 16.0,

                lineHeight: 1.5,

              ),
              commonVerticalSpace(0.004),
              AppText(
                text: "Sent a message",
                style: AppTextStyle.regular,

                textSize: 12.0,
                color: Theme.of(context).textTheme.bodySmall!.color,
              ),
            ],
          ),

          trailing:AppText(
            text: "Today",
            style: AppTextStyle.regular,
            textSize: 12.0,
            color: Theme.of(context).textTheme.bodySmall!.color,
          ),
        );
      },
      separatorBuilder: (context, index) {
        return Padding(padding: EdgeInsets.only(left: 15,right: 15),child: Divider(
          // color: Color(0xffE0E0E0),
        ),);
      },
    );
  }
}
