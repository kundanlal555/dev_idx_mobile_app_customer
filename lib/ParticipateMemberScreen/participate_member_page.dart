import '../AppUtils/app_export_file.dart';
import '../AppUtils/app_style.dart';

import '../ShinnerLoader/new_member_loading_item.dart';

import '../helper/avatar_color_generator.dart';
import 'Controller/participate_member_controller.dart';

class ParticipateMemberPage extends StatelessWidget {
  const ParticipateMemberPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
      appBar: customAppBar(title: "Add Participate"),
      body: Padding(
        padding: const EdgeInsets.only(top: 15),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 5),
              child: Container(
                clipBehavior: Clip.antiAliasWithSaveLayer,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    AppStyle.borderRadiusButton,
                  ),
                ),
                child: Consumer<ParticipateMemberController>(
                  builder:
                      (context, controller, child) => CustomTextField(
                        controller: controller.searchController,
                        cPadding: EdgeInsets.only(left: 10, top: 10),
                        keyboardType: TextInputType.text,
                        decorationBox: InputDecoration(
                          hintText: "Search",
                          contentPadding: EdgeInsets.only(top: 5),
                          prefixIcon: Image.asset(
                            AssetsImage.searchIcon,
                            color: Theme.of(context).iconTheme.color,
                            // color: Color(0xff909090),
                          ),

                          suffixIcon: Visibility(
                            visible:
                                controller.searchController.text.isNotEmpty,
                            child: IconButton(
                              icon: Icon(Icons.close),
                              onPressed: () {
                                controller.resetSearch();
                              },
                            ),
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
                          fillColor:
                              Theme.of(context).appBarTheme.backgroundColor,

                          ///Color(0xffC3C3C3).withAlpha(50),
                          filled: true,
                        ),

                        onChanged: (value) {
                          controller.setSearch(value);
                        },
                        numberOfLines: 1,
                      ),
                ),
              ),
            ),

            commonVerticalSpace(0.025),
            Consumer<ParticipateMemberController>(
              builder: (context, controller, child) {
                if (controller.filteredMembers.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: controller.selectAll,
                        child: AppText(
                          text: "Select All",
                          textSize: 14.0,
                          style: AppTextStyle.medium,
                          color:
                              controller.isAllSelected
                                  ? AppColors.outLineGrayColor400
                                  : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      GestureDetector(
                        onTap:
                            controller.selectId.isEmpty
                                ? null
                                : controller.clearSelection,
                        child: AppText(
                          text: "Clear Selection",
                          textSize: 14.0,
                          style: AppTextStyle.medium,
                          color:
                              controller.selectId.isEmpty
                                  ? AppColors.outLineGrayColor400
                                  : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            commonVerticalSpace(0.025),
            Expanded(
              child: Consumer<ParticipateMemberController>(
                builder: (context, controller, child) {
                  if (controller.filteredMembers.isEmpty) {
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
                  } // Pagination loader

                  // Fixed: Single ListView for list + pagination loader
                  return ListView.separated(
                    itemCount: controller.filteredMembers.length ?? 0,

                    // +1 for loader
                    controller: controller.scrollController,
                    itemBuilder: (context, i) {
                      return ListTile(
                        onTap: () {
                          controller.setValueContactList(i);
                        },
                        leading: Container(
                          width: 60,
                          height: 60,
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AvatarColorGenerator.getColor(
                              controller.filteredMembers[i].firstName,
                            ),
                          ),
                          child: NetworkImageWidget(
                            imageUrl: controller.filteredMembers[i].image ?? "",
                            firstName:
                                controller.filteredMembers[i].firstName ??
                                "N/A",
                            lastName:
                                controller.filteredMembers[i].lastName ?? "N/A",
                            fit: BoxFit.cover,
                            textSize: 25.0,
                          ),
                        ),
                        title: AppText(
                          text:
                              "${controller.filteredMembers[i].firstName} ${controller.filteredMembers[i].lastName}",
                          style: AppTextStyle.medium,
                          textSize: 16.0,
                          maxlines: 2,
                          lineHeight: 1.5,
                        ),
                        trailing:
                            controller.filteredMembers[i].id ==
                                    PrefUtils().getUserModel()!.profile!.id
                                ? AppText(
                                  text: "You",
                                  style: AppTextStyle.medium,
                                  textSize: 16.0,
                                  maxlines: 2,
                                  lineHeight: 1.5,
                                )
                                : circleCheck(
                                  controller.filteredMembers[i].isSelect == true
                                      ? true
                                      : false,
                                ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 15.0),
                        child: Divider(indent: 80),
                      );
                    },
                  );
                },
              ),
            ),
            commonVerticalSpace(0.01),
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
            height: AppStyle.heightButton,
            child: Consumer<ParticipateMemberController>(
              builder:
                  (context, controller, child) => ElevatedButton(
                    onPressed: () {
                      if (controller.selectId.isNotEmpty) {
                        Navigator.pop(context, {
                          "ids": controller.selectId,
                          "member": controller.filteredMembers,
                        });
                      } else {
                        getFailedMessage("Please select user");
                      }

                      // controller.inviteMemberAPI();
                    },
                    child: Text(
                      "Done",
                      style: Theme.of(
                        context,
                      ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                    ),
                  ),
            ),
          ),
          commonVerticalSpace(0.03),
        ],
      ),
    );
  }
}
