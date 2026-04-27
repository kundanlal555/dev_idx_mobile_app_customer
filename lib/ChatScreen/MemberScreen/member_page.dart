import 'package:flutter/material.dart';
import '../../AppUtils/app_style.dart';
import '../../ShinnerLoader/new_member_loading_item.dart';
import 'package:provider/provider.dart';

import '../../AppUtils/app_colors.dart';
import '../../AppUtils/app_constant.dart';
import '../../AppUtils/app_image.dart';
import '../../AppUtils/debouncer.dart';
import '../../CommonWidget/common_network_image_widget.dart';
import '../../CommonWidget/common_vertical_spacer.dart';
import '../../CommonWidget/custom_text_field.dart';
import '../../CommonWidget/custom_text_page.dart';
import '../../Model/ChatModel/chat_model.dart';
import '../../RouteGenerate/route_name.dart';

import '../../ShinnerLoader/shimmer_widget.dart';
import '../../helper/avatar_color_generator.dart';
import 'Controller/member_controller.dart';

// Main Member Page widget
class MemberPage extends StatelessWidget {
  MemberPage({super.key});

  final Debouncer _debouncer = Debouncer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onSecondaryFixed,
      appBar: customAppBar(title: "New Chat"),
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
                child: Consumer<MemberController>(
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
                              Theme.of(
                                navigatorGlobalKey.currentState!.context,
                              ).appBarTheme.backgroundColor,

                          ///Color(0xffC3C3C3).withAlpha(50),
                          filled: true,
                        ),

                        onChanged: (value) {
                          controller
                              .notifyListeners(); // updates UI (e.g., Provider/ChangeNotifier)
                          _debouncer.run(() {
                            controller.setSearch(value);
                          });
                        },
                        numberOfLines: 1,
                      ),
                ),
              ),
            ),
            commonVerticalSpace(0.01),
            Consumer<MemberController>(
              builder: (context, controller, child) {
                if (controller.loading) {
                  return NewMemberLoadingItem();
                }
                if (controller.chatList.isEmpty) {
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
                return Expanded(
                  child:  RefreshIndicator(
                      onRefresh: () async {
                        await controller.chat();
                      },
                    child: ListView.separated(
                      itemCount:
                          controller.chatList.length +
                          (controller.pagination ? 1 : 0),
                      physics: BouncingScrollPhysics(),
                      controller: controller.scrollController,
                      itemBuilder: (context, i) {
                        // Pagination loader
                        if (i == controller.chatList.length &&
                            controller.pagination) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 20,
                            ),
                            child: Row(
                              children: [
                                ShimmerWidget.circular(width: 64, height: 64),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ShimmerWidget.rectangular(
                                        height: 18,
                                        width: 200,
                                      ),
                                      const SizedBox(height: 4),
                                      ShimmerWidget.rectangular(
                                        height: 14,
                                        width: 160,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final item = controller.chatList[i];

                        return InkWell(
                          onTap: () {
                            Navigator.pushReplacementNamed(
                              navigatorGlobalKey.currentState!.context,
                              conversationRoute,
                              arguments: {
                                "chatModel": ChatModel(
                                  id: item.id ?? -1,
                                  firstName: item.firstName ?? "",
                                  lastName: item.lastName ?? "",
                                  email: "",
                                  phone: "",
                                  countryCode: "",
                                  deviceName: "",
                                  deviceType: "",
                                  deviceToken: "",
                                  address: "",
                                  imageFile: ImageFile(
                                    id: item.image?.id ?? 0,
                                    fileName: item.image?.fileName ?? "",
                                    fileUrl: item.image?.fileUrl ?? "",
                                  ),
                                ),
                                "chatId": item.chatId ?? 0,
                                "chatGroupId": null,
                                "isOnline": item.isOnline,
                                "groupImage": item.image?.fileUrl ?? "",
                                "isGroup": false,
                              },
                            ).then((value) {
                              Navigator.pushNamedAndRemoveUntil(
                                navigatorGlobalKey.currentState!.context,
                                HomeRoute,
                                (Route<dynamic> route) => false,
                                arguments: {"selectTable": "Chat"},
                              );
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Avatar - clickable for profile
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacementNamed(
                                      context,
                                      chatProfileRoute,
                                      arguments: {
                                        "chatId": item.chatId,
                                        "otherUserId": item.id,
                                        "isMessagePage": true,
                                      },
                                    );
                                  },
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    alignment: Alignment.center,
                                    clipBehavior: Clip.hardEdge,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AvatarColorGenerator.getColor(
                                        item.firstName ?? "",
                                      ),
                                    ),
                                    child: NetworkImageWidget(
                                      imageUrl: item.image?.fileUrl ?? "",
                                      firstName: item.firstName ?? "",
                                      lastName: item.lastName ?? "",
                                      fit: BoxFit.cover,
                                      alignment: Alignment.center,
                                      textSize: 22.0,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 16), // ✅ Screenshot gap
                                // Name + Email - takes remaining space
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Name - single line, ellipsis for long names
                                      AppText(
                                        text:
                                            "${item.firstName ?? ""} ${item.lastName ?? ""}"
                                                .trim(),
                                        style: AppTextStyle.medium,
                                        textSize: 16.0,
                                        // ✅ Screenshot size
                                        maxlines: 1,
                                        // ✅ Single line
                                        overflow: TextOverflow.ellipsis,
                                        lineHeight: 1.3,
                                      ),

                                      const SizedBox(height: 4),
                                      // ✅ Tight spacing

                                      // Email - single line, ellipsis
                                      AppText(
                                        text: item.email ?? "",
                                        style: AppTextStyle.regular,
                                        textSize: 12.5,
                                        // ✅ Screenshot size
                                        maxlines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        color:
                                            Theme.of(
                                              context,
                                            ).textTheme.bodySmall?.color,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 96, right: 16),
                          // ✅ Avatar+gap aligned
                          child: Divider(height: 1, thickness: 0.5),
                        );
                      },
                    ),
                  ),
                );
                // Fixed: Single ListView for list + pagination loader
                // return Expanded(
                //   child: ListView.separated(
                //     physics: const ClampingScrollPhysics(),
                //     itemCount:
                //         controller.chatList.length +
                //         (controller.pagination ? 5 : 0),
                //
                //     // +1 for loader
                //     controller: controller.scrollController,
                //     itemBuilder: (context, i) {
                //       final totalCount =
                //           controller.chatList.length +
                //           (controller.pagination ? 1 : 0);
                //       if (i >= totalCount) {
                //         return const SizedBox.shrink();
                //       }
                //       if (i == controller.chatList.length &&
                //           controller.pagination) {
                //         return ListTile(
                //           horizontalTitleGap: 0,
                //
                //           contentPadding: EdgeInsets.zero,
                //
                //           leading: CircleAvatar(
                //             radius: 50,
                //             child: ShimmerWidget.circular(
                //               height: 120,
                //               width: 120,
                //             ),
                //           ),
                //           title: Column(
                //             crossAxisAlignment: CrossAxisAlignment.start,
                //             mainAxisAlignment: MainAxisAlignment.start,
                //
                //             children: [
                //               ShimmerWidget.rectangular(
                //                 height: 20,
                //                 width: MediaQuery.of(context).size.width / 1.6,
                //               ),
                //               commonVerticalSpace(0.007),
                //               ShimmerWidget.rectangular(
                //                 height: 20,
                //                 width: MediaQuery.of(context).size.width / 1.6,
                //               ),
                //             ],
                //           ),
                //         );
                //       }
                //
                //       return ListTile(
                //         onTap: () {
                //           Navigator.pushReplacementNamed(
                //             navigatorGlobalKey.currentState!.context,
                //             conversationRoute,
                //             arguments: {
                //               "chatModel": ChatModel(
                //                 id: controller.chatList[i].id ?? -1,
                //
                //                 firstName:
                //                     controller.chatList[i].firstName ?? "",
                //                 lastName: controller.chatList[i].lastName ?? "",
                //                 email: "",
                //                 phone: "",
                //                 countryCode: "",
                //                 deviceName: "",
                //                 deviceType: "",
                //                 deviceToken: "",
                //                 address: "",
                //
                //                 imageFile: ImageFile(
                //                   id: controller.chatList[i].image?.id ?? 0,
                //                   fileName:
                //                       controller
                //                           .chatList[i]
                //                           .image
                //                           ?.fileName ??
                //                       "",
                //                   fileUrl:
                //                       controller
                //                           .chatList[i]
                //                           .image
                //                           ?.fileUrl ??
                //                       "",
                //                 ),
                //               ),
                //               "chatId": controller.chatList[i].chatId ?? 0,
                //               "chatGroupId": null,
                //               "isOnline": controller.chatList[i].isOnline,
                //               "groupImage":
                //                   controller.chatList[i].image?.fileUrl ??
                //                   "",
                //               "isGroup": false,
                //             },
                //           ).then((value) {
                //             Navigator.pushNamedAndRemoveUntil(
                //               navigatorGlobalKey.currentState!.context,
                //               arguments: {"selectTable": "Chat"},
                //               HomeRoute,
                //               (Route<dynamic> route) => false,
                //             );
                //           });
                //           // Navigator.pushReplacementNamed(
                //           //   context,
                //           //   conversationRoute,
                //           //   arguments: {
                //           //     "chatId": controller.chatList[i].chatId,
                //           //     "chatModel": controller.chatList[i],
                //           //     "isOnline": controller.chatList[i].isOnline,
                //           //     "block": false,
                //           //     "groupImage":
                //           //         controller.chatList[i].image?.fileUrl ?? "",
                //           //     "isGroup": false,
                //           //     "isLeft": 0,
                //           //   },
                //           // ).
                //           //
                //           // then((value) {
                //           //   Navigator.pushNamedAndRemoveUntil(
                //           //     navigatorGlobalKey.currentState!.context,
                //           //     arguments: {"selectTable": "Chat"},
                //           //     HomeRoute,
                //           //     (Route<dynamic> route) => false,
                //           //   );
                //           // });
                //         },
                //         leading: InkWell(
                //           onTap: () {
                //             Navigator.pushReplacementNamed(
                //               context,
                //               chatProfileRoute,
                //               arguments: {
                //                 "chatId": controller.chatList[i].chatId,
                //                 "otherUserId": controller.chatList[i].id,
                //                 "isMessagePage": true,
                //               },
                //             );
                //           },
                //           child: Container(
                //             width: 60,
                //             height: 60,
                //             clipBehavior: Clip.antiAliasWithSaveLayer,
                //             decoration: BoxDecoration(
                //               shape: BoxShape.circle,
                //               color: AvatarColorGenerator.getColor(
                //                 "${controller.chatList[i].firstName}",
                //               ),
                //             ),
                //             child: NetworkImageWidget(
                //               imageUrl:
                //                   controller.chatList[i].image?.fileUrl ?? "",
                //               firstName:
                //                   controller.chatList[i].firstName ?? "N/A",
                //               lastName:
                //                   controller.chatList[i].lastName ?? "N/A",
                //               fit: BoxFit.cover,
                //               textSize: 25.0,
                //             ),
                //           ),
                //         ),
                //         title: Column(
                //           crossAxisAlignment: CrossAxisAlignment.start,
                //           mainAxisAlignment: MainAxisAlignment.start,
                //           children: [
                //             AppText(
                //               text:
                //                   "${controller.chatList[i].firstName} ${controller.chatList[i].lastName}",
                //               style: AppTextStyle.medium,
                //               textSize: 16.0,
                //               maxlines: 2,
                //               lineHeight: 1.5,
                //             ),
                //             commonVerticalSpace(0.004),
                //             AppText(
                //               text: controller.chatList[i].email ?? "",
                //               style: AppTextStyle.regular,
                //               textSize: 12.0,
                //               color:
                //                   Theme.of(context).textTheme.bodySmall!.color,
                //             ),
                //           ],
                //         ),
                //       );
                //     },
                //     separatorBuilder: (context, index) {
                //       final totalCount =
                //           controller.chatList.length +
                //           (controller.pagination ? 1 : 0);
                //       if (index >= totalCount) {
                //         return const SizedBox.shrink();
                //       }
                //       if (index == controller.chatList.length &&
                //           controller.pagination) {
                //         return const SizedBox.shrink();
                //       }
                //       return const Padding(
                //         padding: EdgeInsets.symmetric(horizontal: 15.0),
                //         child: Divider(indent: 80),
                //       );
                //     },
                //   ),
                // );
              },
            ),

            commonVerticalSpace(0.01),
          ],
        ),
      ),
    );
  }
}
