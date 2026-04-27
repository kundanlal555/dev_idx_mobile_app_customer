import '../../AppUtils/app_export_file.dart';

class FullImageMessageComponent extends StatelessWidget {
  List<String> imageUrl = [];
  final String name;

  FullImageMessageComponent({required this.imageUrl, super.key, required this.name});

  int selectPage = 0;
  final PageController _pageController = PageController(
    initialPage: 0,
    keepPage: true,
    viewportFraction: 1,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Theme.of(
            navigatorGlobalKey.currentState!.context,
          ).colorScheme.secondaryContainer,
      bottomNavigationBar: _buildActionButtons(context, imageUrl),
      appBar: customAppBarBoxDecoration(
        appBarChild: AppBar(
          title: Column(
            children: [
              AppText(
                text: name,
                style: AppTextStyle.medium,
                textSize: 16.0,
              ),
              commonVerticalSpace(0.008),
              AppText(
                text: "${imageUrl.length} items",
                style: AppTextStyle.regular,
                textSize: 12.0,
                
                color: Color(0xff9A9A9A),
              ),
            ],
          ),

          actions: [
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, memberListRoute);
              },
              child: Image.asset(
                AssetsImage.threeDotIcon,
                color: Theme.of(context).iconTheme.color,
                width: 40,
                height: 40,
              ),
            ),

            SizedBox(width: 20),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          commonVerticalSpace(0.2),
          SizedBox(
            width: double.infinity,
            height: 400,
            child: PageView.builder(
              itemCount: imageUrl.length,
              onPageChanged: (value) {
                selectPage = value;
              },
              controller: _pageController,
              itemBuilder: (BuildContext context, int itemIndex) {
                return NetworkImageWidget(
                  lastName: "",
                  fit: BoxFit.cover,
                  imageUrl: imageUrl[itemIndex],
                  firstName: "Property Unavailable",
                  errorWidget: Center(
                    child: AppText(
                      text: "Property Unavailable",
                      style: AppTextStyle.medium,
                      textSize: 14.0,
                    ),
                  ),
                  loadingWidget: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(AssetsImage.buildingLoading, width: 300),
                      commonVerticalSpace(0.02),
                      CircularProgressIndicator(color: AppColors.gray20Color),
                    ],
                  ),

                  // errorWidget: SvgPicture.asset(
                  //   AssetsImage.document,
                  //   width: 15,
                  //   height: 15,
                  //   colorFilter: ColorFilter.mode(
                  //     AppColors.grayColor400,
                  //     BlendMode.srcIn,
                  //   ),
                  // ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildActionButtons(BuildContext context, List<String> imageUrl) {
  return Container(
    clipBehavior: Clip.antiAliasWithSaveLayer,
    decoration: BoxDecoration(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.circular(10),
    ),
    width: double.maxFinite,
    child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          commonVerticalSpace(0.008),
          SizedBox(
            width: double.infinity,
            height: 90,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: imageUrl.length,
              scrollDirection: Axis.horizontal,
              itemBuilder: (BuildContext context, int index) {
                return Container(
                  width: 85,
                  height: 90,
                  margin: EdgeInsets.all(5),
                  clipBehavior: Clip.antiAlias,
                  decoration:
                      index != 0
                          ? BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                          )
                          : BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: AppColors.blackColor,
                              width: 7,
                            ),
                          ),
                  // padding: EdgeInsets.all(10),
                  child: NetworkImageWidget(
                    lastName: "",
                    fit: BoxFit.cover,
                    imageUrl: imageUrl[0],
                    firstName: "firstName",
                  ),
                );
              },
            ),
          ),
          commonVerticalSpace(0.008),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset(
                AssetsImage.shareRectangleIcon,
                width: 40,
                height: 40,
              ),
              Image.asset(
                AssetsImage.forwardRectangleIcon,
                width: 40,
                height: 40,
              ),
            ],
          ),
          commonVerticalSpace(0.008),
        ],
      ),
    ),
  );
}
