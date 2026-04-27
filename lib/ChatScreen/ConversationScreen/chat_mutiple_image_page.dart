import '../../AppUtils/app_export_file.dart';
import '../../helper/date_helper.dart';

class ChatMultipleImagePage extends StatelessWidget {
  const ChatMultipleImagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Stack(
          children: [
            SizedBox(
              width: 300,
              height: 305,
              child: GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: 4,
                itemBuilder: (context, index) {
                  return Container(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    width: 50,
                    height: 50,
                    child: NetworkImageWidget(
                      lastName: "",
                      imageUrl:
                          "https://img.freepik.com/free-photo/observation-urban-building-business-steel_1127-2397.jpg?ga=GA1.1.721678164.1750323437&semt=ais_hybrid&w=740",
                      firstName: "F",
                    ),
                  );
                },
              ),
            ),

            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor.withAlpha(180),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: AppText(
                    text: "+3 More",
                    textSize: 18.0,
                    style: AppTextStyle.medium,
                  ),
                ),
              ),
            ),
          ],
        ),
        commonVerticalSpace(0.01),
        AppText(
          text: DateHelper.getTimeHHMMA(DateTime.now()),
          textSize: 12.0,
          style: AppTextStyle.regular,
        ),
      ],
    );
  }
}
