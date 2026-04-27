import '../../NotificationScreen/notification_controller.dart';

import '../AppUtils/app_export_file.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context).colorScheme.onSecondaryFixed,
      appBar: customAppBar(title: "Notifications"),
      body:  Consumer<NotificationController>(
        builder: (context, provider, child)=>Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            commonVerticalSpace(0.025),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        text: "Enable Notifications",
                        textSize: 16.0,
                        style: AppTextStyle.regular,
                        lineHeight: 1.5,
                      ),
                      commonVerticalSpace(0.005),
                      AppText(
                        text: "Enabling notifications will let you know the latest updates",
                        textSize: 12.0,
                        style: AppTextStyle.regular,
                        lineHeight: 1.5,
                        color: Color(0xff9A9A9A),
                      )
                    ],
                  ),
                ),
               Switch(value: provider.notificationEnable, onChanged: (value) {
                 provider.setNotificationValue(value);
               }),
              ],
            ),
            commonVerticalSpace(0.01),
            Divider(),
            commonVerticalSpace(0.01),
          ],
        ),
      )),
    );
  }
}
