import '../AppUtils/app_export_file.dart';
import 'package:custom_rating_bar/custom_rating_bar.dart';

class SendFeedBackPage extends StatelessWidget {
  const SendFeedBackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:Theme.of(context).scaffoldBackgroundColor==AppColors.whiteColor? Color(0xFFF7F7F7):null,
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Send Feedback"),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              commonVerticalSpace(0.02),
              AppText(
                text: "how did we do?",
                style: AppTextStyle.medium,
                textSize: 16.0,
              ),
              commonVerticalSpace(0.02),
              RatingBar(
                size: 40,
                filledIcon: Icons.star,
                emptyIcon: Icons.star_outlined,
                emptyColor: Color(0xffD9D9D9),
                onRatingChanged: (value) => debugPrint('$value'),
                initialRating: 0,
                maxRating: 5,
                alignment: Alignment.bottomLeft,

              ),
              commonVerticalSpace(0.02),
              AppText(
                text: "Care to share more about it?",
                style: AppTextStyle.medium,
                textSize: 16.0,
              ),
              commonVerticalSpace(0.02),
              Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(5)),
                child: TextField(
                  onTapOutside: (PointerDownEvent event) {
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  keyboardType: TextInputType.multiline,

                  maxLines: null,
                  minLines: 8,
                  decoration: InputDecoration(
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    fillColor: Theme.of(context).colorScheme.onPrimaryContainer,
                    filled: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildActionButtons(BuildContext context) {
  return SizedBox(
    width: double.maxFinite,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.5,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              "Submit",
              style: Theme.of(
                context,
              ).elevatedButtonTheme.style?.textStyle?.resolve({}),
            ),
          ),
        ),
        commonVerticalSpace(0.03),
      ],
    ),
  );
}
