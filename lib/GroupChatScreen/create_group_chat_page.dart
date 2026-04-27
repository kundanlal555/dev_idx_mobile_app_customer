import 'dart:io';

import '../AppUtils/app_export_file.dart';
import 'Controller/create_group_controller.dart';

class CreateChatGroupPage extends StatelessWidget {
  const CreateChatGroupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Group Name"),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20),
        child: Consumer<CreateGroupController>(
          builder:
              (context, controller, child) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  commonVerticalSpace(0.035),
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        InkWell(
                          onTap: () {
                            controller.cameraHelper.openImagePicker();
                          },
                          child: Container(
                            width: 120,
                            height: 120,
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child:
                                  controller.imageFile == null
                                      ? NetworkImageWidget(
                                    lastName: "",
                                        firstName:
                                            PrefUtils()
                                                .getUserModel()
                                                ?.profile
                                                ?.firstName ??
                                            "2",
                                        imageUrl: controller.imageUrl,
                                        fit: BoxFit.cover,
                                      )
                                      : Image.file(
                                        File(controller.imageFile!.path),
                                        fit: BoxFit.cover,
                                      ),
                            ),
                          ),

                          // Container(
                          //   width: 120,
                          //   height: 120,
                          //   clipBehavior: Clip.antiAliasWithSaveLayer,
                          //   decoration: BoxDecoration(shape: BoxShape.circle),
                          //   child: NetworkImageWidget(
                          //     imageUrl:
                          //         "https://pinnacle.works/wp-content/uploads/2022/06/dummy-image.jpg",
                          //     firstName: "firstName",
                          //     fit: BoxFit.cover,
                          //   ),
                          // ),
                        ),
                        Positioned(
                          bottom: -4,
                          right: 15,
                          child: InkWell(
                            onTap: () {
                              controller.cameraHelper.openImagePicker();
                            },
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.charcoalGrayColor,
                              ),
                              child: Icon(
                                Icons.camera_alt,
                                color: AppColors.whiteColor,
                                size: 20.0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  commonVerticalSpace(0.02),
                  CommonHeadingText(name: "Group Name"),
                  Container(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: CustomTextField(
                      keyboardType: TextInputType.text,
                      controller: controller.groupNameController,
                      textInputAction: TextInputAction.next,
                      decorationBox: customInputDecoration("Group Name"),

                      cPadding: EdgeInsets.only(left: 10, top: 10),
                      isValidation:
                          controller.isGroupNameFocused == false &&
                                  controller.validationMap["groupName"] != ""
                              ? true
                              : false,
                      error: controller.validationMap["groupName"],

                      numberOfLines: 1,
                    ),
                  ),
                  commonVerticalSpace(0.02),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      controller.selectMember.isEmpty
                          ? SizedBox.shrink()
                          : AppText(
                            text: "Members: ${controller.selectMember.length}",
                            textSize: 12.0,
                            style: AppTextStyle.regular,
                          ),
                      Row(
                        children: [
                          groupIconBackgroundColor(
                            AssetsImage.searchIcon,
                            () {},
                          ),
                          commonHorizontalSpace(0.02),
                          // groupIconBackgroundColor(
                          //   AssetsImage.addMemberIcon,
                          //   () {
                          //     Navigator.pushNamed(
                          //       context,
                          //       addMemberRoute,
                          //       arguments: {
                          //         "selectMemberList": controller.selectMember,
                          //       },
                          //     ).then((value) {
                          //       if (value is List<ChatModel>) {
                          //         controller.setMemberListValue(value);
                          //       }
                          //     });
                          //   },
                          // ),
                        ],
                      ),
                    ],
                  ),
                  commonVerticalSpace(0.02),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 5,
                      crossAxisSpacing: 10,
                      padding: EdgeInsets.zero,
                      mainAxisSpacing: 2,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      childAspectRatio: 0.7,
                      // smaller value increases cell height
                      children: List.generate(controller.selectMember.length, (
                        index,
                      ) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10, top: 10),
                          child: SizedBox(
                            width: 85,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.center,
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
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: -6,
                                      right: -5,
                                      child: InkWell(
                                        onTap: () {
                                          controller.setDeleteValue(index);
                                        },
                                        child: Container(
                                          width: 25,
                                          height: 25,
                                          decoration: BoxDecoration(
                                            color: Color(0xffFFC8C8),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Image.asset(
                                            AssetsImage.deleteIcon,
                                            height: 20,
                                            width: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                commonVerticalSpace(0.002),
                                AppText(
                                  text:
                                      "${controller.selectMember[index].firstName} ${controller.selectMember[index].firstName}",
                                  textSize: 11.0,
                                  lineHeight: 1.4,
                                  maxlines: 1,
                                  style: AppTextStyle.medium,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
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
      child: Consumer<CreateGroupController>(
        builder:
            (context, controller, child) =>

            controller.groupNameController.text.isEmpty && controller.selectMember.isEmpty?SizedBox.shrink():
                Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.5,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  controller.closeButton();

                },
                child: Text(
                  "Create",
                  style: Theme.of(
                    context,
                  ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                ),
              ),
            ),
            commonVerticalSpace(0.03),
          ],
        ),
      ),
    );
  }
}

InkWell groupIconBackgroundColor(String imageIcon, VoidCallback onTap) {
  return InkWell(
    onTap: onTap,
    child: Container(
      width: 45,
      height: 37,
      decoration: BoxDecoration(
        color: Color(0xffC3C3C3).withAlpha(50),

        borderRadius: BorderRadius.circular(12),
      ),
      child: Image.asset(
        imageIcon,
        width: 15,
        height: 15,
        color:
            Theme.of(navigatorGlobalKey.currentState!.context).iconTheme.color,
      ),
    ),
  );
}
