import '../../AppUtils/app_style.dart';
import '../../AppUtils/debouncer.dart';
import '../../ShinnerLoader/forword_member_loading_item.dart';
import '../../InviteScreen/Controller/invite_controller.dart';
import '../AppUtils/app_export_file.dart';
import '../CommonWidget/common_pagination_widget.dart';
import '../ShinnerLoader/shimmer_widget.dart';
import '../helper/avatar_color_generator.dart';

class InvitePage extends StatelessWidget {
  InvitePage({super.key});

  final Debouncer _debouncer = Debouncer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondaryFixed,
      appBar: customAppBar(title: "Invite User"),
      bottomNavigationBar: _buildActionButtons(context),
      body: Consumer<InviteController>(
        builder:
            (context, controller, child) => Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              commonVerticalSpace(0.01),
              Container(
                height: AppStyle.textInputHeight,
                margin: EdgeInsets.only(left: 10, right: 10, bottom: 5),
                clipBehavior: Clip.antiAliasWithSaveLayer,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    AppStyle.borderRadiusButton,
                  ),
                ),
                child: CustomTextField(
                  controller: controller.searchController,
                  cPadding: EdgeInsets.only(left: 10, top: 10),
                  keyboardType: TextInputType.text,
                  decorationBox: InputDecoration(
                    hintText: "Search ",
                    contentPadding: EdgeInsets.only(top: 5),
                    suffixIcon:
                    controller.searchController.text.isEmpty
                        ? SizedBox()
                        : IconButton(
                      onPressed: () {
                        controller.resetSearch();
                      },
                      icon: Icon(Icons.close),
                    ),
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
                    fillColor:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).colorScheme.primaryContainer,

                    ///Color(0xffC3C3C3).withAlpha(50),
                    filled: true,
                  ),

                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      _debouncer.run(() {
                        controller.contactListAPI(
                          isLoadMore: false,
                          search: value,
                        );
                      });
                    }
                  },
                  numberOfLines: 1,
                ),
              ),
              InkWell(
                onTap: () {
                  controller.shareInvite(context);
                },
                child: Container(
                  height: AppStyle.textInputHeight,
                  padding: EdgeInsets.only(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    top: 10,
                  ),
                  margin: EdgeInsets.only(
                    left: 12,
                    right: 12,
                    bottom: 5,
                    top: 5,
                  ),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  decoration: BoxDecoration(
                    color:
                    Theme.of(
                      navigatorGlobalKey.currentState!.context,
                    ).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(
                      AppStyle.borderRadiusButton,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.share_rounded),
                      commonHorizontalSpace(0.035),
                      AppText(
                        text: "Share Via Link",
                        style: AppTextStyle.medium,
                        textSize: 13.0,
                        lineHeight: 1.5,
                      ),
                    ],
                  ),
                ),
              ),
              commonVerticalSpace(0.015),
              Expanded(
                child: controller.isLoading && controller.contactList.isEmpty
                    ? ForwardMemberLoadingItem(isVisualButton: true)
                    : controller.contactList.isEmpty
                    ? Center(
                  child: AppText(
                    text: "No Record Found",
                    textSize: 17.0,
                  ),
                )
                    : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount:
                  controller.contactList.length +
                      (controller.hasMore ? 1 : 0),
                  controller: controller.scrollController,
                  itemBuilder: (context, i) {

                    // ✅ 3. PAGINATION SHIMMER LINE (last item = loader)
                    if (controller.hasMore &&
                        i == controller.contactList.length) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        horizontalTitleGap: 10,
                        leading: CircleAvatar(
                          radius: 40,
                          child: ShimmerWidget.circular(
                            height: 120,
                            width: 120,
                          ),
                        ),
                        title: ShimmerWidget.rectangular(
                          height: 25,
                          width: MediaQuery.of(context).size.width,
                        ),
                        trailing: SizedBox(
                          width: 70,
                          child: CircleAvatar(
                            radius: 15,
                            child: ShimmerWidget.circular(
                              height: 25,
                              width: 25,
                            ),
                          ),
                        ),
                      );
                    } else if (i == controller.contactList.length) {
                      return ListTile(
                        horizontalTitleGap: 10,

                        contentPadding: EdgeInsets.zero,

                        leading: CircleAvatar(
                          radius: 40,
                          child: ShimmerWidget.circular(
                            height: 120,
                            width: 120,
                          ),
                        ),
                        title: ShimmerWidget.rectangular(
                          height: 25,
                          width: MediaQuery.of(context).size.width / 1,
                        ),
                        trailing: SizedBox(
                          width: 70,
                          child: CircleAvatar(
                            radius: 15,
                            child: ShimmerWidget.circular(
                              height: 25,
                              width: 25,
                            ),
                          ),
                        ),
                      );
                    } else {
                      final contactName =
                          controller
                              .contactList[i]
                              .name; // e.g., "Anna Haro"
                      final nameParts = contactName!.trim().split(
                        RegExp(r'\s+'),
                      );
                      return ListTile(
                        contentPadding: EdgeInsets.all(7),
                        selected: controller.contactList[i].isSelectValue,
                        selectedTileColor:
                        Theme.of(
                          navigatorGlobalKey.currentState!.context,
                        ).colorScheme.primaryContainer,

                        onTap: () {
                          controller.toggleContact(i);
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
                            firstName:
                            nameParts.isNotEmpty ? nameParts.first : "",
                            lastName:
                            nameParts.length > 1 ? nameParts.last : "",
                            // "Haro"
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            textSize: 25.0,
                          ),
                        ),

                        title: AppText(
                          text: controller.contactList[i].name??"",
                          style: AppTextStyle.medium,
                          textSize: 15.0,
                          lineHeight: 1.4,
                        ),
                        // title: Column(
                        //   crossAxisAlignment: CrossAxisAlignment.start,
                        //   children: [
                        //     AppText(
                        //       text: controller.contactList[i].name,
                        //       style: AppTextStyle.medium,
                        //       textSize: 15.0,
                        //       lineHeight: 1.4,
                        //     ),
                        //
                        //     controller.contactList[i].email.isEmpty
                        //         ? AppText(
                        //           text:
                        //               controller
                        //                       .contactList[i]
                        //                       .phoneNumber
                        //                       .isEmpty
                        //                   ? ""
                        //                   : controller
                        //                       .contactList[i]
                        //                       .phoneNumber,
                        //           style: AppTextStyle.medium,
                        //           textSize: 13.0,
                        //           lineHeight: 1.5,
                        //         )
                        //         : AppText(
                        //           text:
                        //               controller
                        //                       .contactList[i]
                        //                       .email
                        //                       .isEmpty
                        //                   ? ""
                        //                   : controller.contactList[i].email,
                        //           style: AppTextStyle.medium,
                        //           textSize: 13.0,
                        //           lineHeight: 1.5,
                        //         ),
                        //
                        //     controller.contactList[i].email.isNotEmpty &&
                        //             controller
                        //                 .contactList[i]
                        //                 .phoneNumber
                        //                 .isNotEmpty
                        //         ? AppText(
                        //           text:
                        //               controller
                        //                       .contactList[i]
                        //                       .phoneNumber
                        //                       .isEmpty
                        //                   ? ""
                        //                   : controller
                        //                       .contactList[i]
                        //                       .phoneNumber,
                        //           style: AppTextStyle.medium,
                        //           textSize: 13.0,
                        //           lineHeight: 1.5,
                        //         )
                        //         : SizedBox.shrink(),
                        //   ],
                        // ),
                        trailing: GestureDetector(
                          onTap: () {},
                          child: circleCheck(
                            controller.contactList[i].isSelectValue
                                ? true
                                : false,
                          ),
                        ),
                      );
                    }
                  },
                  separatorBuilder: (context, index) {
                    return Padding(padding: EdgeInsets.all(5));
                  },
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
            width: MediaQuery.of(context).size.width * 0.5,
            height: AppStyle.heightButton,
            child: Consumer<InviteController>(
              builder:
                  (context, controller, child) => ElevatedButton(
                onPressed: () {
                  if (controller.selectContact.isNotEmpty) {
                    controller.sendInvites();
                  } else {
                    getFailedMessage("Please select user");
                  }

                  // controller.inviteMemberAPI();
                },
                child: Text(
                  "Send",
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

class PillTab extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isSelected;

  const PillTab({
    super.key,
    required this.label,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).scaffoldBackgroundColor == AppColors.blackColor;
    final bgColor =
    isDark
        ? Theme.of(context).colorScheme.onPrimaryContainer
        : Theme.of(context).colorScheme.onPrimaryContainer;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppStyle.borderRadiusButton),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: !isSelected ? 10 : 15,
            vertical: 8,
          ),
          decoration:
          !isSelected
              ? BoxDecoration()
              : BoxDecoration(
            border: Border.all(
              color:
              Theme.of(context).scaffoldBackgroundColor ==
                  AppColors.whiteColor
                  ? Color(0xffC3C3C3)
                  : AppColors.transparentColor,
            ),
            borderRadius: BorderRadius.circular(
              AppStyle.borderRadiusButton,
            ),
            color: Theme.of(context).colorScheme.surface,
          ),
          child: AppText(
            text: label,
            textSize: 14.0,
            style: AppTextStyle.regular,
          ),
        ),
      ),
    );
  }
}
