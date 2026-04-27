import '../AppUtils/app_export_file.dart';
import 'Controller/add_member_list_controller.dart';

class AddMemberPage extends StatelessWidget {
  const AddMemberPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Add Member"),
      body: Consumer<AddMemberListController>(
        builder:
            (context, controller, child) => Column(
              children: [
                commonVerticalSpace(0.01),
                if (controller.selectMember.isEmpty)
                  SizedBox.shrink()
                else
                  Padding(
                    padding: EdgeInsets.only(left: 10, right: 10),
                    child: Container(
                      height: 100,
                      width: double.infinity,
                      alignment: Alignment.center,
                      child: ListView.builder(
                        itemCount: controller.selectMember.length,
                        padding: EdgeInsets.zero,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (BuildContext context, int index) {
                          return Padding(
                            padding: const EdgeInsets.all(3),
                            child: SizedBox(
                              width: 75,

                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        width: 55,
                                        height: 55,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.whiteColor,
                                        ),
                                        clipBehavior:
                                            Clip.antiAliasWithSaveLayer,
                                        child: Image.asset(
                                          AssetsImage.imageIcon,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Positioned(
                                        top: -5,
                                        right: -5,
                                        child: InkWell(
                                          onTap: () {
                                            controller.deleteMember(index);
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
                                              height: 25,
                                              width: 25,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  AppText(
                                    text: "${controller.selectMember[index].firstName}",
                                    textSize: 15.0,
                                    maxlines: 1,
                                    style: AppTextStyle.medium,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                commonVerticalSpace(0.03),
                Expanded(
                  child: ListView.separated(
                    itemCount: controller.chatList.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        onTap: () {
                          controller.setValueMember(index);
                        },
                        leading: Container(
                          width: 70,
                          height: 70,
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
                        title: AppText(
                          text:
                              "${controller.chatList[index].firstName} ${controller.chatList[index].lastName}",
                          style: AppTextStyle.medium,
                          textSize: 16.0,
                        ),
                        subtitle: AppText(
                          text: "We are searching a home",
                          style: AppTextStyle.regular,
                          textSize: 12.0,
                        ),
                        trailing: circleCheck(
                          controller.chatList[index].isSelect,
                        ),
                      );
                    },
                    separatorBuilder:
                        (context, index) => Padding(
                          padding: EdgeInsets.only(left: 20, right: 20),
                          child: Divider(thickness: 1.5, height: 10.0),
                        ),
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
      child: Consumer<AddMemberListController>(
        builder:
            (context, controller, child) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, controller.selectMember);
                    },
                    child: Text(
                      "Add",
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
