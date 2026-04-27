import '../../ChatScreen/Controller/select_member_controller.dart';

import '../AppUtils/app_export_file.dart';
import '../ShinnerLoader/forword_member_loading_item.dart';
import '../helper/avatar_color_generator.dart';

class SelectMemberPage extends StatelessWidget {
  const SelectMemberPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Select Member"),
      body: Consumer<SelectMemberController>(
        builder:
            (context, controller, child) => Column(
              children: [
                commonVerticalSpace(0.02),
                // Container(
                //   margin: EdgeInsets.only(left: 10,right: 10),
                //   clipBehavior: Clip.antiAliasWithSaveLayer,
                //   decoration: BoxDecoration(
                //     borderRadius: BorderRadius.circular(100),
                //   ),
                //   child: CustomTextField(
                //     cPadding: EdgeInsets.only(left: 10, top: 10),
                //     keyboardType: TextInputType.text,
                //     decorationBox: InputDecoration(
                //       hintText: "Search",
                //       prefixIcon: Image.asset(
                //         AssetsImage.searchIcon,
                //         color: Theme.of(context).iconTheme.color,
                //         // color: Color(0xff909090),
                //       ),
                //       suffixIconColor: Theme.of(context).iconTheme.color,
                //       //AppColors.grayLightTextColor,
                //       hintStyle: TextStyle(
                //         color: AppColors.outLineGrayColor400,
                //         fontFamily: fontfamily,
                //         fontSize: 14.0,
                //       ),
                //       enabledBorder: InputBorder.none,
                //       focusedBorder: InputBorder.none,
                //       fillColor: Theme.of(context).colorScheme.onPrimary,
                //
                //       ///Color(0xffC3C3C3).withAlpha(50),
                //       filled: true,
                //     ),
                //     numberOfLines: 1,
                //   ),
                // ),
                commonVerticalSpace(0.02),
                Expanded(
                  child: ListView.separated(
                    controller: controller.scrollController,
                    padding: EdgeInsets.zero,
                    itemCount:
                        controller.chatList.length +
                        (controller.hasMore ? 1 : 0),

                    itemBuilder: (context, i) {
                      // Load more trigger
                      if (i == controller.chatList.length) {
                        controller.loadMore();
                        return ForwardMemberLoadingItem();
                      }
                      return ListTile(
                        horizontalTitleGap: 10,
                        minLeadingWidth: 50.0,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        onTap: () {
                          controller.setValueMember(i);
                        },
                        leading: Container(
                          width: 75,
                          height: 75,
                          alignment: Alignment.center,
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            color: AvatarColorGenerator.getColor(
                              controller.chatList[i].name??"",
                            ),
                          ),
                          child: NetworkImageWidget(
                            imageUrl:
                                controller.chatList[i].image?.fileUrl ?? "",
                            firstName: controller.chatList[i].name??"",
                            lastName: controller.chatList[i].name??"",
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            textSize: 25.0,
                          ),
                        ),
                        title: AppText(
                          text: controller.chatList[i].name??"",
                          textSize: 16.0,
                          lineHeight: 1.4,
                          maxlines: 1,
                          style: AppTextStyle.title,
                        ),

                        trailing: SizedBox(
                          width: 80,
                          child: InkWell(
                            onTap: () {
                              controller.setValueMember(i);
                            },
                            child: Container(
                              width: 24,
                              height: 24,
                              padding: EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    controller.chatList[i].isSelectMember
                                        ? Theme.of(context).iconTheme.color
                                        : null,
                                border: Border.all(
                                  color:
                                      Theme.of(context).iconTheme.color ??
                                      AppColors.gray20Color,
                                ),
                              ),
                              child:
                                  controller.chatList[i].isSelectMember
                                      ? Icon(
                                        Icons.check,
                                        size: 16,
                                        color: AppColors.whiteColor,
                                        fontWeight: FontWeight.bold,
                                      )
                                      : SizedBox.shrink(),
                            ),
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return Padding(
                        padding: EdgeInsets.only(left: 15, right: 0),
                        child: Divider(
                          indent: 85,

                          //     color:
                          // Color(0xffE0E0E0)
                        ),
                      );
                    },
                  ),
                ),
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
          width: MediaQuery.of(context).size.width * 0.5,
          height: 54,
          child: Consumer<SelectMemberController>(
            builder:
                (context, controller, child) => ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, controller.selectMemberList);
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
        commonVerticalSpace(0.05),
      ],
    ),
  );
}
