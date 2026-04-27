import '../../ChatScreen/MediaScreen/Controller/media_controller.dart';

import '../../AppUtils/app_export_file.dart';
import '../../InviteScreen/invite_page.dart';

class MediaPage extends StatelessWidget {
  const MediaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      appBar: customAppBar(title: "Media, Links & Docs"),
      body: Consumer<MediaController>(
        builder:
            (context, controller, child) => Column(
              children: [
                commonVerticalSpace(0.02),
                Container(
                  height: 50,
                  margin: EdgeInsets.only(left: 10, right: 10),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        PillTab(label: "Media", onTap: () {
                          controller.setValueTab("Media");

                        }, isSelected: controller.taber.contains("Media")?true:false),
                        PillTab(label: "Links", onTap: () {
                          controller.setValueTab("Link");
                        },
                          isSelected:  controller.taber.contains("Link")?true:false),
                        PillTab(label: "Docs", onTap: () {
                          controller.setValueTab("Document");
                        }, isSelected:  controller.taber.contains("Document")?true:false),
                        PillTab(label: "Request Docs", onTap: () {
                          controller.setValueTab("Request Docs");
                        }, isSelected:  controller.taber.contains("Request Docs")?true:false),
                      ],
                    ),
                  ),
                ),
                commonVerticalSpace(0.02),
                Expanded(child: controller.openPage()),
              ],
            ),
      ),
    );
  }
}
