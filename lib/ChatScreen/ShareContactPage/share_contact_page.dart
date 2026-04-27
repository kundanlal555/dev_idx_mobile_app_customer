import '../../AppUtils/app_style.dart';
import '../../ShinnerLoader/forword_member_loading_item.dart';
import '../../ShinnerLoader/message_loading_item.dart';

import '../../ChatScreen/ShareContactPage/Controller/share_contact_controller.dart';

import '../../AppUtils/app_export_file.dart';
import '../../CommonWidget/common_pagination_widget.dart';
import '../../helper/avatar_color_generator.dart';

class ShareContactPage extends StatelessWidget {
  const ShareContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(title: "Share Contact"),
      body: Padding(
        padding: const EdgeInsets.only(top: 10,left: 20,right: 20),
        child: Column(
          children: [
            Container(
              clipBehavior: Clip.antiAliasWithSaveLayer,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
              ),
              child: CustomTextField(
                cPadding: EdgeInsets.only(left: 10, top: 10),
                keyboardType: TextInputType.text,
                decorationBox: InputDecoration(
                  hintText: "Search",
                  prefixIcon: Image.asset(
                    AssetsImage.searchIcon,
                    color: Theme.of(context).iconTheme.color,
                    // color: Color(0xff909090),
                  ),
                  suffixIconColor: Theme.of(context).iconTheme.color,
                  //AppColors.grayLightTextColor,
                  hintStyle: TextStyle(
                    color: AppColors.outLineGrayColor400,
                    fontFamily: fontfamily,
                    fontSize: 14.0,
                  ),
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  fillColor: Theme.of(context).colorScheme.onPrimary,

                  ///Color(0xffC3C3C3).withAlpha(50),
                  filled: true,
                ),

                onChanged: (value) {
                  context.read<ShareContactController>().setSearch(value);
                },
                numberOfLines: 1,
              ),
            ),
            commonVerticalSpace(0.04),
            Consumer<ShareContactController>(
              builder: (context, controller, child) {
                if (controller.isLoading) {
                  return Expanded(child: ForwardMemberLoadingItem(
                    isVisualButton: false,
                  ));
                }
                return Expanded(
                  child: ListView.separated(
                    controller: controller.scrollController,
                    padding: EdgeInsets.zero,
                    itemCount:
                        controller.pagination
                            ? controller.contactList.length + 1
                            : controller.contactList.length,

                    itemBuilder: (context, i) {
                      if (controller.contactList.isEmpty) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            commonVerticalSpace(0.4),
                            Center(
                              child: AppText(
                                text: "No Record Found",
                                style: AppTextStyle.medium,
                                textSize: 20.0,
                              ),
                            ),
                          ],
                        );
                      }
                      // Pagination loader row at the end of the list
                      // when we're appending the next page.
                      if (i == controller.contactList.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }
                      if (i < controller.contactList.length) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: () {
                            Navigator.pop(context, {
                              "contact_id": controller.contactList[i].id,
                              "name": controller.contactList[i].name,
                              "phone": controller.contactList[i].phoneNumber,
                              "email": controller.contactList[i].email,
                              // fixed incorrect field here
                            });
                            // _showBottomSheet(context);
                          },
                          minVerticalPadding: 7,
                          leading: Container(
                            width: 60,
                            height: 60,

                            clipBehavior: Clip.none,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AvatarColorGenerator.getColor(
                                controller.contactList[i].name??"",
                              ),
                            ),
                            child: NetworkImageWidget(
                              imageUrl: "",
                              lastName: "",
                              firstName: controller.contactList[i].name??"",
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                              textSize: 35.0,
                            ),
                          ),

                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                text: controller.contactList[i].name??"",
                                style: AppTextStyle.medium,
                                textSize: 15.0,
                                lineHeight: 1.5,
                              ),

                              controller.contactList[i].email!.isEmpty
                                  ? AppText(
                                    text:
                                        controller
                                                .contactList[i]
                                                .phoneNumber!
                                                .isEmpty
                                            ? ""
                                            : controller
                                                .contactList[i]
                                                .phoneNumber??"",
                                    style: AppTextStyle.medium,
                                    textSize: 11.0,
                                    lineHeight: 1.5,
                                  )
                                  : AppText(
                                    text:
                                        controller.contactList[i].email!.isEmpty
                                            ? ""
                                            : controller.contactList[i].email??"",
                                    style: AppTextStyle.medium,
                                    textSize: 13.0,
                                    lineHeight: 1.5,
                                  ),

                              controller.contactList[i].email!.isNotEmpty &&
                                      controller
                                          .contactList[i]
                                          .phoneNumber!.isNotEmpty
                                  ? AppText(
                                    text:
                                        controller
                                                .contactList[i]
                                                .phoneNumber!
                                                .isEmpty
                                            ? ""
                                            : controller
                                                .contactList[i]
                                                .phoneNumber??"",
                                    style: AppTextStyle.medium,
                                    textSize: 11.0,
                                    lineHeight: 1.5,
                                  )
                                  : SizedBox.shrink(),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                    separatorBuilder: (context, index) {
                      return Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(left: 15, right: 15),
                            child: Divider(
                              //     color:
                              // Color(0xffE0E0E0)
                            ),
                          ),

                          // If you want to show a loader at the end (pagination scenario)
                        ],
                      );
                    },
                  ),
                );
              },
            ),


          ],
        ),
      ),
    );
  }
}
