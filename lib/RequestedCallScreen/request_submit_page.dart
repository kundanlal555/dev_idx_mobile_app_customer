import '../AppUtils/app_export_file.dart';

class RequestSubmitPage extends StatelessWidget {
  const RequestSubmitPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      body: Padding(
        padding: EdgeInsets.only(left: 15, right: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,

          children: [
            SvgPicture.asset(
              AssetsImage.requestedSubmitSvg,

              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).iconTheme.color,
            ),
            commonVerticalSpace(0.03),
          Padding(padding: EdgeInsets.all(10),child:  AppText(
            text: "Your request has been submitted ",
            textSize: 22.0,
            style: AppTextStyle.medium,
            textAlign: TextAlign.center,
            lineHeight: 1.5,
          ),),

            Padding(padding: EdgeInsets.only(left: 10,right: 10),child:  AppText(
              text: "Request is submitted and \n will be connect shortly",
              textSize: 14.0,
              style: AppTextStyle.medium,
              textAlign: TextAlign.center,
              color: AppColors.charcoalGrayColor,
              lineHeight: 1.5,
            ),)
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
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.6,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                HomeRoute,
                arguments: {"selectTable": "Home"},
                (Route<dynamic> route) => false,
              );
            },
            child: Text(
              "Back To Homepage",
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
