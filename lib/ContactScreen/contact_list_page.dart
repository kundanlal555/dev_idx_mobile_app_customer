import '../AppUtils/app_export_file.dart';

class ContactListPage extends StatelessWidget {
  const ContactListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Share Contact"),
      body: Consumer<ContactController>(
        builder:
            (context, controller, child) => Column(
              children: [
                commonVerticalSpace(0.02),
                Expanded(
                  child: ListView.separated(
                    itemCount: controller.contactList.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        minVerticalPadding: 7,
                        leading: Container(
                          width: 60,
                          height: 60,

                          clipBehavior: Clip.none,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.backgroundColor,
                          ),
                          child: NetworkImageWidget(
                            imageUrl: "",
                            lastName: "",
                            firstName: controller.contactList[index].name??"",
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            textSize: 45.0,
                          ),
                        ),

                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: controller.contactList[index].name??"",
                              style: AppTextStyle.medium,
                              textSize: 15.0,
                              lineHeight: 1.5,
                            ),

                            AppText(
                              text:
                                  controller.contactList[index].email!.isEmpty
                                      ? ""
                                      : controller.contactList[index].email??"",
                              style: AppTextStyle.medium,
                              textSize: 13.0,
                              lineHeight: 1.5,
                            ),

                            AppText(
                              text:
                                  controller
                                          .contactList[index]
                                          .phoneNumber!
                                          .isEmpty
                                      ? ""
                                      : controller
                                          .contactList[index]
                                          .phoneNumber??"",
                              style: AppTextStyle.medium,
                              textSize: 11.0,
                              lineHeight: 1.5,
                            ),
                          ],
                        ),
                        trailing: GestureDetector(
                          onTap: () {
                            // controller.setValueContactList(
                            //   controller.contacts.contains(
                            //         controller.contacts[index],
                            //       )
                            //       ? true
                            //       : false,
                            //   controller.contacts[index],
                            // );
                          },
                          child: circleCheck(false),
                        ),
                      );
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 25, right: 25),
                        child: Divider(),
                      );
                    },
                  ),
                ),
              ],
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
            width: MediaQuery.of(context).size.width * 0.5,
            height: 54,
            child: ElevatedButton(
              onPressed: () {},
              child: Text(
                "Share",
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
}
