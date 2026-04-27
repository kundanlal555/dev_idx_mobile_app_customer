import '../AppUtils/app_export_file.dart';

class AddGroupMemberPage extends StatelessWidget {
  const AddGroupMemberPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      // assign true
      backgroundColor: Colors.white38.withAlpha(249),
      appBar: AppBar(
        elevation: 1,
        title: AppText(
          text: "The spaces",
          style: AppTextStyle.medium,
          textSize: 16.0,
          lineHeight: 1.4,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              commonVerticalSpace(0.04),
              Center(
                child: Container(
                  width: 120,
                  height: 120,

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
              ),
              commonVerticalSpace(0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    text: "The spaces",
                    textSize: 16.0,
                    style: AppTextStyle.medium,
                  ),
                  commonHorizontalSpace(0.02),
                ],
              ),
              commonVerticalSpace(0.015),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    text: "Group ",

                    textSize: 14.0,
                    style: AppTextStyle.regular,
                  ),
                  commonHorizontalSpace(0.02),
                  AppText(
                    text: "8 members",
                    textSize: 14.0,
                    style: AppTextStyle.regular,
                  ),
                ],
              ),
              commonVerticalSpace(0.015),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  displayContainer(Icons.message_rounded),
                  commonHorizontalSpace(0.03),
                  displayContainer(Icons.calendar_month),
                  commonHorizontalSpace(0.03),
                  displayContainer(Icons.search_rounded),
                ],
              ),
              commonVerticalSpace(0.02),
              Container(
                margin: EdgeInsets.all(5),
                padding: EdgeInsets.all(15),

                decoration: BoxDecoration(
                  color: Color(0xff414141).withAlpha(15),

                  borderRadius: BorderRadius.circular(11),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.star),

                        commonHorizontalSpace(0.05),
                        AppText(
                          text: "Media, Links & Docs",
                          style: AppTextStyle.regular,
                          textSize: 18.0,
                          lineHeight: 1.4,
                        ),
                      ],
                    ),
                    Divider(color: Color(0xff414141).withAlpha(50)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.star),

                        commonHorizontalSpace(0.05),
                        AppText(
                          text: "Media, Links & Docs",
                          style: AppTextStyle.regular,
                          textSize: 18.0,
                          lineHeight: 1.4,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              commonVerticalSpace(0.01),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  AppText(
                    text: "8 members",
                    textSize: 14.0,
                    style: AppTextStyle.regular,
                    lineHeight: 1.4,
                  ),

                  commonHorizontalSpace(0.05),
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.charcoalGrayColor.withAlpha(80),
                      ),
                    ),
                    child: Image.asset(
                      AssetsImage.searchIcon,
                      width: 18,
                      height: 18,
                    ),
                  ),
                ],
              ),
              commonVerticalSpace(0.01),
              Container(
                margin: EdgeInsets.all(5),
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Color(0xff414141).withAlpha(15),

                  borderRadius: BorderRadius.circular(11),
                ),
                child: Column(
                  children: [
                    ListView.separated(
                      itemCount: 3,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),

                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.whiteColor,
                                  ),
                                  clipBehavior: Clip.antiAliasWithSaveLayer,
                                  child: Image.asset(
                                    AssetsImage.imageIcon,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                commonHorizontalSpace(0.03),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      text: "Anshul Gupta",
                                      style: AppTextStyle.medium,
                                      textSize: 16.0,
                                    ),
                                    commonVerticalSpace(0.004),
                                    AppText(
                                      text: "We are searching a home",
                                      style: AppTextStyle.regular,
                                      textSize: 12.0,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    AppText(
                                      text: "Admin",
                                      style: AppTextStyle.medium,
                                      textSize: 10.0,
                                    ),
                                    commonHorizontalSpace(0.01),
                                    Icon(Icons.arrow_forward_ios, size: 18),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        );
                      },

                      separatorBuilder:
                          (context, index) => Padding(
                            padding: EdgeInsets.only(
                              left: 10,
                              right: 10,
                              top: 10,
                              bottom: 5,
                            ),
                            child: Divider(
                              color: Color(0xffE0E0E0),
                              thickness: 1.5,
                              height: 10.0,
                            ),
                          ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 10,
                        right: 10,
                        top: 10,
                        bottom: 5,
                      ),
                      child: Divider(
                        color: Color(0xffE0E0E0),
                        thickness: 1.5,
                        height: 10.0,
                      ),
                    ),
                    commonVerticalSpace(0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText(
                          text: "See all",
                          style: AppTextStyle.medium,
                          textSize: 16.0,
                        ),
                        Icon(Icons.arrow_forward_ios, size: 18),
                      ],
                    ),
                  ],
                ),
              ),
              commonVerticalSpace(0.01),
            GestureDetector(
              onTap: ()
              {
                DialogUtils.showMyDialog(
                  onCancelTap: () {},
                  onDoneTap: () {},
                  title: "Are you sure you want to Exit the group “The Spaces”?",
                  subTitle: "Once you exit the group you won’t be able to access the chat.",
                  cancelButtonName: "Don’t Allow",
                  submitButtonName: "Allow",
                );
              },
              child:   Container(
                margin: EdgeInsets.all(5),
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Color(0xff414141).withAlpha(15),

                  borderRadius: BorderRadius.circular(11),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.logout,size: 30,),
                        commonHorizontalSpace(0.03),
                        AppText(
                          text: "Block",
                          style: AppTextStyle.regular,
                          textSize: 16.0,
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 10,
                        right: 10,
                        top: 5,
                        bottom: 5,
                      ),
                      child: Divider(
                        color: Color(0xffE0E0E0),
                        thickness: 1.5,
                        height: 10.0,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.logout,size: 30,  color: AppColors.redColor,),
                        commonHorizontalSpace(0.03),
                        AppText(
                          text: "Exit Group",
                          style: AppTextStyle.regular,
                          textSize: 16.0,
                          color: AppColors.redColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
              commonVerticalSpace(0.03),
            ],
          ),
        ),
      ),
    );
  }
}

Container displayContainer(IconData icon) {
  return Container(
    padding: EdgeInsets.only(left: 14, right: 14, bottom: 8, top: 8),
    decoration: BoxDecoration(
      shape: BoxShape.rectangle,
      border: Border.all(color: Color(0xffE0E0E0)),

      borderRadius: BorderRadius.circular(18),
    ),
    child: Icon(icon),
  );
}
