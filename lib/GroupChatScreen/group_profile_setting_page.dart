import '../AppUtils/app_export_file.dart';
class GroupProfileSettingPage extends StatelessWidget {
  const GroupProfileSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      resizeToAvoidBottomInset: false,
      // assign true
      bottomNavigationBar: _buildActionButtons(context),
      backgroundColor: Colors.white38.withAlpha(249),
      appBar: AppBar(
        elevation: 1,
        title: Row(
          children: [
            Container(
              width: 43,
              height: 43,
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
            commonHorizontalSpace(0.035),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: "The spaces",
                  style: AppTextStyle.medium,
                  textSize: 16.0,
                  lineHeight: 1.4,
                ),
                AppText(
                  text: "8 members",
                  style: AppTextStyle.regular,
                  textSize: 12.0,
                  lineHeight: 1.5,
                ),
              ],
            ),
            commonHorizontalSpace(0.25),
            // Image.asset(AssetsImage.calendarIcon),
            commonHorizontalSpace(0.05),
            // Image.asset(AssetsImage.phoneIcon),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20),
        child: Column(
          children: [
            commonVerticalSpace(0.02),
            Expanded(
              child: ListView.builder(
                itemCount: 6,
                itemBuilder: (context, index) {
                  return Align(
                    alignment:
                    (index % 2 == 0)
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(

                      margin: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (index % 2 == 0) ? Color(0xffF7F7F7) : AppColors.whiteLightColor,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(5),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                            (index % 2 == 0)
                                ? Colors.black12.withAlpha(20)
                                : Colors.black12,
                            blurRadius: 5,
                            offset: Offset(5, 5),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: "Subh Kapoor",
                              style: AppTextStyle.regular,
                              textSize: 14.0,
                              lineHeight: 1.5,
                            ),
                            AppText(
                              text: "Hello! How can I help you?",
                              style: AppTextStyle.regular,
                              textSize: 14.0,
                              lineHeight: 1.5,
                            ),
                            AppText(
                              text: '08:53 AM',
                              style: AppTextStyle.regular,
                              textSize: 10.0,
                              lineHeight: 1.5,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  // return Container(
                  //   alignment: Alignment.topRight,
                  //   margin: EdgeInsets.all(4),
                  //   padding: EdgeInsets.only(left: 4, right: 4,top: 8,bottom: 8),
                  //   decoration: index%2==0?BoxDecoration(
                  //     color: AppColors.redColor.withAlpha(50),
                  //     // color: AppColors.darkGreen,
                  //     borderRadius: BorderRadius.circular(10),
                  //   ):BoxDecoration(
                  //     color: AppColors.darkGreen.withAlpha(50),
                  //     // color: AppColors.darkGreen,
                  //     borderRadius: BorderRadius.circular(10),
                  //   ),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       commonVerticalSpace(0.01),
                  //       AppText(text: "Subh Kapoor", color: AppColors.redColor),
                  //       commonVerticalSpace(0.01),
                  //       AppText(text: "Hello! How can I help you?"),
                  //       Align(
                  //         alignment: Alignment.topRight,
                  //         child: AppText(text: "08:53 AM"),
                  //       ),
                  //       commonVerticalSpace(0.01),
                  //     ],
                  //   ),
                  // );
                },
              ),
            ),
          ],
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(
              width: 300,
              clipBehavior: Clip.antiAliasWithSaveLayer,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.charcoalGrayColor.withAlpha(50),
                ),
                borderRadius: BorderRadius.circular(100),
              ),

              child: CustomTextField(
                hintText: "Current",
                keyboardType: TextInputType.text,
                preffixicon: Icon(Icons.add),
                decorationBox: InputDecoration(
                  prefixIcon: Icon(Icons.add),
                  hintText: "Message",
                  hintStyle: TextStyle(
                    color: AppColors.charcoalGrayColor.withAlpha(100),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 0,
                    vertical: 10,
                  ),
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                numberOfLines: 1,
              ),
            ),
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,

                border: Border.all(
                  color: AppColors.charcoalGrayColor,
                  width: 0.1,
                ),
              ),
              child: Icon(
                Icons.mic_none_outlined,
                color: AppColors.charcoalGrayColor.withAlpha(150),
              ),
            ),
          ],
        ),
        commonVerticalSpace(0.03),
      ],
    ),
  );
}