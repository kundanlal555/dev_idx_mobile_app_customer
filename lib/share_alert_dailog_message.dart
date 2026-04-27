import 'package:share_plus/share_plus.dart';

import 'AppUtils/app_export_file.dart';

class ShareAlertDialogMessage extends StatelessWidget {
  const ShareAlertDialogMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: StatefulBuilder(
        builder: (context, setState) {
          return Container(
            width: 360,
            padding: const EdgeInsets.all(15),

            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onPrimaryContainer,

              borderRadius: const BorderRadius.all(Radius.circular(16)),
            ),

            child: Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        commonHorizontalSpace(0.14),
                        AppText(
                          text: "Share",
                          textSize: 20.0,
                          style: AppTextStyle.medium,
                          textAlign: TextAlign.center,
                          lineHeight: 1.5,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Icon(Icons.close),
                        ),
                      ],
                    ),
                    commonVerticalSpace(0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        GestureDetector(
                          onTap: () async {
                            await Clipboard.setData(ClipboardData(text: ""));
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CircleAvatar(
                                backgroundColor: Theme.of(context).primaryColor,
                                child: Icon(Icons.people, size: 25),
                              ),
                              commonVerticalSpace(0.01),
                              AppText(
                                text: "Member",
                                textSize: 16.0,
                                style: AppTextStyle.medium,
                                textAlign: TextAlign.center,
                                lineHeight: 1.5,
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            Navigator.pop(context);
                            await Clipboard.setData(ClipboardData(text: ""));
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CircleAvatar(
                                backgroundColor: Theme.of(context).primaryColor,
                                child: Icon(Icons.link, size: 25),
                              ),
                              commonVerticalSpace(0.01),
                              AppText(
                                text: "Copy Link",
                                textSize: 16.0,
                                style: AppTextStyle.medium,
                                textAlign: TextAlign.center,
                                lineHeight: 1.5,
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            Navigator.pop(context);
                            final params = ShareParams(text: 'Great picture');
                            final result = await SharePlus.instance.share(
                              params,
                            );
                            if (result.status == ShareResultStatus.success) {
                              printLog("",'Thank you for sharing the picture!');
                            }
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CircleAvatar(
                                backgroundColor: Theme.of(context).primaryColor,
                                child: Icon(Icons.share, size: 25),
                              ),
                              commonVerticalSpace(0.01),
                              AppText(
                                text: "Share",
                                textSize: 16.0,
                                style: AppTextStyle.medium,
                                textAlign: TextAlign.center,
                                lineHeight: 1.5,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    commonVerticalSpace(0.02),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
