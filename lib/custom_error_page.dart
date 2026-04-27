import 'AppUtils/app_export_file.dart';
import 'AppUtils/app_style.dart';

class CustomErrorPage extends StatelessWidget {
  final String errorTitle;
  // final String subTitle;
  final VoidCallback? onClick;

  const CustomErrorPage({
    super.key,
    required this.errorTitle,
    // required this.subTitle,
    required
    this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: Container(
          margin: EdgeInsets.only(left: 20),
          child: AppBar(
            backgroundColor: AppColors.transparentColor,
            centerTitle: true,
            leadingWidth: 35,

            leading: GestureDetector(
              onTap: () {
                Navigator.pop(navigatorGlobalKey.currentState!.context, false);
              },
              child: CircleAvatar(
                minRadius: 35,

                backgroundColor:
                Theme
                    .of(
                  navigatorGlobalKey.currentState!.context,
                )
                    .scaffoldBackgroundColor,
                child: Padding(
                  padding: EdgeInsets.only(left: 5),
                  child: Icon(
                    Icons.arrow_back_ios,
                    color:
                    Theme
                        .of(
                      navigatorGlobalKey.currentState!.context,
                    )
                        .iconTheme
                        .color,
                    size: 15,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: _buildActionButtons(context),
      body: SafeArea(

        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              commonVerticalSpace(0.02),
              Center(
                child: SvgPicture.asset(
                  AssetsImage.robotErrorPage,
                  width: 150,
                  height: 200,
                ),
              ),
              commonVerticalSpace(0.07),
              AppText(
                text: errorTitle,
                textSize: 21.0,
                style: AppTextStyle.title,
              ),
              commonVerticalSpace(0.012),
              Center(
                child: AppText(
                  text: "The Page you are looking for couldn't be loaded.Please check you internet connection or try again later",
                  lineHeight: 1.5,
                  textSize: 16.0,
                  style: AppTextStyle.regular,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildActionButtons(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: MediaQuery
                .of(context)
                .size
                .width * 0.9,
            height: AppStyle.heightButton,
            child: ElevatedButton(
              onPressed: onClick,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.refresh,
                    size: 20,
                    color:
                    AppColors.whiteColor == Theme
                        .of(context)
                        .brightness
                        ? AppColors.blackColor
                        : AppColors.whiteColor,
                  ),
                  commonHorizontalSpace(0.03),
                  Text(
                    "Try Again",
                    style: Theme
                        .of(
                      context,
                    )
                        .elevatedButtonTheme
                        .style
                        ?.textStyle
                        ?.resolve({}),
                  ),
                ],
              ),
            ),
          ),

          commonVerticalSpace(0.01),
          SizedBox(
            width: MediaQuery
                .of(context)
                .size
                .width * 0.9,
            height: AppStyle.heightButton,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  navigatorGlobalKey.currentState!.context,
                  HomeRoute,
                      (route) => false,
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.home,
                    size: 20,
                    color:
                    AppColors.whiteColor == Theme
                        .of(context)
                        .brightness
                        ? AppColors.blackColor
                        : AppColors.whiteColor,
                  ),
                  commonHorizontalSpace(0.03),
                  Text(
                    "Go Back Home",
                    style: Theme
                        .of(
                      context,
                    )
                        .elevatedButtonTheme
                        .style
                        ?.textStyle
                        ?.resolve({}),
                  ),
                ],
              ),
            ),
          ),
          commonVerticalSpace(0.08),
        ],
      ),
    );
  }
}