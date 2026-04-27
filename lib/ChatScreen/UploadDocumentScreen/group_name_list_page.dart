import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/single_chat_profile_response_model.dart';
import '../../helper/avatar_color_generator.dart';

class GroupNameListPage extends StatelessWidget {
  List<Group> groupMember;
  String chatId, otherUserId;

  GroupNameListPage({
    super.key,
    required this.groupMember,
    required this.otherUserId,
    required this.chatId,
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
                Navigator.pushNamed(
                  context,
                  conversationRoute,
                  arguments: {
                    "chatModel": ChatModel(
                      id: groupMember[index].id,

                      firstName: groupMember[index].name,
                      lastName: "",
                      email: "",
                      phone: "",
                      countryCode: "",
                      deviceName: "",
                      deviceType: "",
                      deviceToken: "",
                      address: "",

                      imageFile: ImageFile(id: groupMember[index].groupIconFile?.id??0, fileName: groupMember[index].groupIconFile?.fileName??"", fileUrl: groupMember[index].groupIconFile?.fileUrl??""),
                    ),
                    "chatId": groupMember[index].chat!.id,
                    "chatGroupId": groupMember[index].chat!.id,
                    "isOnline": false,
                    "block": false,
                    "isGroup": false,


                  },
                );
              },
              minVerticalPadding: 20,
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 60,
                height: 60,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AvatarColorGenerator.getColor(groupMember[index].name),
                ),
                child: NetworkImageWidget(
                  lastName: "",
                  textSize: 40.0,
                  imageUrl: groupMember[index].groupIconFile?.fileUrl??"",
                  firstName: groupMember[index].name,
                  fit: BoxFit.cover,
                ),
              ),

              title: AppText(
                text: groupMember[index].name,
                style: AppTextStyle.medium,
                textSize: 14.0,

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
