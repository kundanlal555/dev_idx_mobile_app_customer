import '../../AppUtils/app_export_file.dart';
import '../../helper/date_helper.dart';

class ChatImageMessageComponent extends StatelessWidget {
  final String   imageUrl;
  final DateTime dateTimeNow;
  const ChatImageMessageComponent({super.key, required this.imageUrl, required this.dateTimeNow});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.all(5.0),
          child: Container(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            width: 250,
            height: 240,
            child: NetworkImageWidget(
              lastName: "",
              imageUrl:
              imageUrl,
              firstName: "E",
            ),
          ),
        ),
        commonVerticalSpace(0.008),
        AppText(
          text: DateHelper.getTimeHHMMA(dateTimeNow),
          textSize: 15.0,

          style: AppTextStyle.regular,
        ),
      ],
    );
  }
}
