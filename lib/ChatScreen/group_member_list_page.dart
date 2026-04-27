import '../AppUtils/app_export_file.dart';
import '../Model/ChatModel/single_chat_profile_response_model.dart';
import '../helper/avatar_color_generator.dart';

class GroupMemberListPage extends StatelessWidget {
  List<GroupMember> groupMember;
  String chatId, otherUserId;

  GroupMemberListPage({
    required this.groupMember,
    required this.otherUserId,
    required this.chatId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(title: "Member"),
      body: Padding(
        padding: const EdgeInsets.only(left: 15, right: 5, bottom: 10, top: 10),
        child: ListView.separated(
          separatorBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.only(left: 15, right: 15),
              child: Divider(
                // color: Color(0xffE0E0E0)
              ),
            );
          },

          padding: EdgeInsets.zero,

          itemCount: groupMember.length,
          // Number of items to display in the list.
          // Builds each item in the list dynamically based on the index.
          itemBuilder: (BuildContext context, int index) {
            return ListTile(
              onTap: () {
                if (PrefUtils().getUserModel()!.profile!.id !=
                    groupMember[index].id) {
                  Navigator.pushNamed(
                    context,
                    conversationRoute,
                    arguments: {
                      "chatModel": ChatModel(
                        id: groupMember[index].id,

                        firstName: groupMember[index].firstName,
                        lastName: groupMember[index].lastName,
                        email: "",
                        phone: "",
                        countryCode: "",
                        deviceName: "",
                        deviceType: "",
                        deviceToken: "",
                        address: "",

                        imageFile: ImageFile(
                          id: 0,
                          fileName: "",
                          fileUrl: groupMember[index].image ?? "",
                        ),
                      ),
                      "chatId": groupMember[index].chatId,
                      "chatGroupId": null,
                      "isOnline": false,
                      "block": false,
                      "isGroup": true,
                    },
                  );
                }
              },
              minVerticalPadding: 20,
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 60,
                height: 60,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AvatarColorGenerator.getColor(
                    groupMember[index].firstName,
                  ),
                ),
                child: NetworkImageWidget(
                  textSize: 25.0,
                  imageUrl: groupMember[index].image ?? "",
                  firstName: groupMember[index].firstName,
                  lastName: groupMember[index].lastName,
                  fit: BoxFit.cover,
                ),
              ),

              title: AppText(
                text:
                    "${groupMember[index].firstName} ${groupMember[index].lastName}",
                style: AppTextStyle.medium,
                textSize: 14.0,

                lineHeight: 1.5,
                maxlines: 1,
              ),
              subtitle:
                  groupMember[index].isAdmin == 0
                      ? PrefUtils().getUserModel()!.profile!.id ==
                              groupMember[index].id
                          ? AppText(
                            text: "You",
                            style: AppTextStyle.medium,
                            textSize: 14.0,

                            lineHeight: 1.5,
                            maxlines: 1,
                          )
                          : SizedBox()
                      : AppText(
                        text: "Admin",
                        style: AppTextStyle.title,
                        textSize: 14.0,
color: AppColors.greenColor,
                        lineHeight: 1.5,
                        maxlines: 1,
                      ),
              trailing: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(Icons.arrow_forward_ios, size: 18),
              ),
            );
          },
        ),
      ),
    );
  }
}
