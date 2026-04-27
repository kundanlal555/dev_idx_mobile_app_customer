import '../../AppUtils/app_export_file.dart';

class ContactMessagePage extends StatelessWidget {
  const ContactMessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 60,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(0xffEAEAEA),
                    child: Icon(Icons.person, color: AppColors.blackColor, size: 20),
                  ),
                  commonHorizontalSpace(0.02),
                  AppText(
                    text: "Roshni Dudhwala",
                    style: AppTextStyle.regular,
                    textSize: 14.0,
                    lineHeight: 1.5,
                  ),

                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(Icons.arrow_forward_ios,size: 18,),
                  commonVerticalSpace(0.02),
                  AppText(
                    text: "View ALL",
                    style: AppTextStyle.regular,
                    textSize: 14.0,
                    lineHeight: 1.5,
                  ),
                ],
              )
            ],
          ),


        ],
      ),
    );
  }
}
