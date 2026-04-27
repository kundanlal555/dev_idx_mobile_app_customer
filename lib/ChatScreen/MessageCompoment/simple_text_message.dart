import '../../AppUtils/app_export_file.dart';
import '../../helper/date_helper.dart';

class SimpleMessageText extends StatelessWidget {
  final String firstName;
  final String lastName;
  final String content;
  final DateTime dateNow;
  final String? replayMessage;
  final String ?replayFirstName;

  const SimpleMessageText({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.content,
    required this.dateNow,
    this.replayMessage,
    this.replayFirstName,
  });

  @override
  Widget build(BuildContext context) {
    return replayMessage != null ?
    // Align(
    //   alignment: Alignment.centerLeft,
    //   child: ConstrainedBox(
    //     constraints: BoxConstraints(
    //       maxWidth: MediaQuery.of(context).size.width - 45,
    //     ),
    //     child: Card(
    //       elevation: 1,
    //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    //       // color: Color(0xffdcf8c6),
    //       margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
    //       child: Stack(
    //         children: [
    //           Padding(
    //             padding: const EdgeInsets.only(
    //               left: 8,
    //               right: 50,
    //               top: 5,
    //               bottom: 10,
    //             ),
    //             child: Text(
    //               content,
    //               style: TextStyle(
    //                 fontSize: 16,
    //               ),
    //             ),
    //           ),
    //           Positioned(
    //             bottom: 4,
    //             right: 10,
    //             child: Text(
    //               "time",
    //               style: TextStyle(
    //                 fontSize: 13,
    //                 color: Colors.grey[600],
    //               ),
    //             ),
    //           ),
    //         ],
    //       ),
    //     ),
    //   ),
    // ):

    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Container(

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border(
                left: BorderSide(
                    width: 5,
                    color: Theme
                        .of(context)
                        .primaryColor),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    text: replayFirstName ?? "",
                    textSize: 16.0,
                    letterSpacing: 1.4,
                  ),
                  commonVerticalSpace(0.004),
                  AppText(
                    text: replayMessage ?? "",
                    textSize: 16.0,
                  ),
                ],
              ),
            ),
          ),
        ),
        commonVerticalSpace(0.01),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              text: "$firstName $lastName",
              style: AppTextStyle.regular,
              textSize: 14.0,
              lineHeight: 1.5,
              maxlines: 1,
            ),
            AppText(
              text: content,
              style: AppTextStyle.regular,
              textSize: 14.0,
              lineHeight: 1.5,
            ),
            AppText(
              text: DateHelper.getTimeHHMMA(dateNow),
              style: AppTextStyle.regular,
              textSize: 10.0,
              lineHeight: 1.5,
            ),
          ],
        )

      ],
    ):

    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: "$firstName $lastName",
          style: AppTextStyle.regular,
          textSize: 14.0,
          lineHeight: 1.5,
          maxlines: 1,
        ),
        AppText(
          text: content,
          style: AppTextStyle.regular,
          textSize: 14.0,
          lineHeight: 1.5,
        ),
        AppText(
          text: DateHelper.getTimeHHMMA(dateNow),
          style: AppTextStyle.regular,
          textSize: 10.0,
          lineHeight: 1.5,
        ),
      ],
    );
  }
}
