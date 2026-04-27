import '../../AppUtils/app_style.dart';
import '../../AppUtils/debouncer.dart';

import '../AppUtils/app_export_file.dart';

class ChatListPage extends StatefulWidget {
  final int count;
  final Function(String)? onValueSelected;

  const ChatListPage({this.onValueSelected, required this.count, super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  ChatProvider? _chatProvider;
  final Debouncer _debouncer = Debouncer();

  @override
  Widget build(BuildContext context) {
    _chatProvider = context.read<ChatProvider>();
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(57.0),
        child: Selector<HomePageController, String>(
          selector: (_, provider) => provider.bottomNavigation,
          builder: (context, selectValueNavigation, child) {
            if (selectValueNavigation != "Chat") {
              return SizedBox();
            } else {
              return customAppBarBoxDecoration(
                appBarChild: AppBar(
                  title: Container(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppStyle.borderRadiusButton,
                      ),
                    ),

                    // Auto complete widget
                    child: Consumer<ChatMessageController>(
                      builder:
                          (context, controller, child) => CustomTextField(
                            cPadding: EdgeInsets.only(left: 10, top: 10),
                            keyboardType: TextInputType.text,
                            controller: controller.searchControllerText,
                            decorationBox: InputDecoration(
                              hintText: "Search contact",
                              prefixIcon: Transform.scale(
                                scale: 0.9,
                                child: Image.asset(
                                  AssetsImage.searchIcon,
                                  color: Theme.of(context).iconTheme.color,
                                  // color: Color(0xff909090),
                                ),
                              ),
                              suffixIconColor:
                                  Theme.of(context).iconTheme.color,
                              //AppColors.grayLightTextColor,
                              hintStyle: TextStyle(
                                color: AppColors.outLineGrayColor400,
                                fontFamily: fontfamily,
                                fontSize: 14.0,
                              ),

                              suffixIcon: Visibility(
                                visible:
                                    controller
                                        .searchControllerText
                                        .text
                                        .isNotEmpty,
                                child: IconButton(
                                  icon: Icon(Icons.close),
                                  onPressed: () {
                                    controller.resetSearch();
                                  },
                                ),
                              ),
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              fillColor:
                                  Theme.of(context).colorScheme.onPrimary,
                              contentPadding: EdgeInsets.only(top: 5),

                              ///Color(0xffC3C3C3).withAlpha(50),
                              filled: true,
                            ),
                            onChanged: (value) {
                              controller.notifyListeners();
                              _debouncer.run(() {
                                controller.searchChat(value);
                              });
                            },
                            numberOfLines: 1,
                          ),
                    ),
                  ),
                  actions: [
                    PopupMenuButton<String>(
                      menuPadding: const EdgeInsets.only(top: 10, bottom: 10),
                      color: Theme.of(context).scaffoldBackgroundColor,

                      onSelected: (value) {
                        _chatProvider!.setNavigatorPage(value);
                      },
                      itemBuilder: (BuildContext context) {
                        return List.generate(
                          chatHeading.length,

                          (index) => PopupMenuItem<String>(
                            padding: EdgeInsets.zero,
                            value: chatHeading[index][1],
                            height: 30,
                            child: displayRow(
                              chatHeading[index][1],
                              chatHeading[index][0],
                            ),
                          ),
                        );
                      },
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor:
                            Theme.of(context).scaffoldBackgroundColor ==
                                    AppColors.whiteColor
                                ? Color(0xffF7F7F7)
                                : null,
                        child: Icon(
                          Icons.filter_list_rounded,
                          color: Theme.of(context).iconTheme.color,
                        ),
                      ),
                    ),

                    // GestureDetector(
                    //   onTap: () {
                    //     Navigator.pushNamed(context, memberListRoute);
                    //   },
                    //   child: CircleAvatar(
                    //     radius: 20,
                    //     backgroundColor: Color(0xffF7F7F7),
                    //     child: Icon(Icons.filter_list_rounded),
                    //   ),
                    // ),
                    SizedBox(width: 10),
                    // InkWell(
                    //   child: CircleAvatar(
                    //     radius: 20,
                    //     backgroundColor: Color(0xffF7F7F7),
                    //     child: SvgPicture.asset(
                    //       AssetsImage.addIconSvg,
                    //       height: 30.0,
                    //       width: 30.0,
                    //       allowDrawingOutsideViewBox: true,
                    //       color: Color(0xff414141).withAlpha(150),
                    //     ),
                    //   ),
                    //   onTap: () {
                    //     Navigator.pushNamed(context, createChatGroupRoute).then(
                    //       (value) {
                    //         if (value != null && value is Map) {
                    //           var groupName = value['groupName'];
                    //           var memberList = value['memberList'];
                    //           _chatProvider!.setCreateGroup(
                    //             groupName,
                    //             memberList,
                    //           );
                    //         }
                    //       },
                    //     );
                    //   },
                    // ),
                    SizedBox(width: 10),
                  ],
                ),
              );
            }
          },
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: Selector<ChatProvider, int>(
              selector: (_, provider) => provider.selectIndex,
              builder: (context, selectValueNavigation, child) {
                return Padding(
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 2,
                    bottom: 2,
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    scrollDirection: Axis.horizontal,
                    itemCount: chatSettingIcon.length,
                    itemBuilder: (context, i) {
                      return Padding(
                        padding: EdgeInsets.all(3),
                        child: InkWell(
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () {
                            final msgController = context
                                .read<ChatMessageController>();
                            if (!msgController.loading) {
                              if (i == 2) {
                                widget.onValueSelected?.call('chat');
                              } else {
                                widget.onValueSelected?.call('');
                              }
                              _chatProvider!.setSelectIndexPage(i);
                            }
                          },
                          child:
                          i != selectValueNavigation
                              ? Padding(
                              padding: const EdgeInsets.only(
                                left: 5,
                                right: 12,
                              ),
                              child:

                              chatSettingIcon[i][1]=="Notification"?
                              Badge.count(
                                isLabelVisible:notificationCount==0?false:true ,
                                count: notificationCount>100?99:notificationCount,  // ✅ Proper Text label
                                backgroundColor: Colors.red,

                                child: CircleAvatar(
                                  backgroundColor:
                                  AppColors.transparentColor,
                                  child: Transform.scale(
                                    scale: 1.3,
                                    child: SvgPicture.asset(
                                      chatSettingIcon[i][0],

                                      width: 20,
                                      height: 20,
                                      color:
                                      Theme.of(
                                        context,
                                      ).iconTheme.color,
                                    ),
                                  ),
                                ),
                              ):   CircleAvatar(
                                backgroundColor:
                                AppColors.transparentColor,
                                child: Transform.scale(
                                  scale: 1.3,
                                  child: SvgPicture.asset(
                                    chatSettingIcon[i][0],

                                    width: 20,
                                    height: 20,
                                    color:
                                    Theme.of(
                                      context,
                                    ).iconTheme.color,
                                  ),
                                ),
                              )
                          )
                              : Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Color(0xffC3C3C3),
                              ),
                              color:
                              Theme.of(
                                context,
                              ).tabBarTheme.indicatorColor,
                              // color:
                              //         Theme.of(context).scaffoldBackgroundColor ==
                              //                 AppColors.blackColor
                              //             ? Colors.transparent
                              //             : Color(0xffE0E0E0),
                              //   ),
                              borderRadius: BorderRadius.circular(
                                AppStyle.borderRadiusButton,
                              ),
                              shape: BoxShape.rectangle,
                              // color:
                              //     Theme.of(context).scaffoldBackgroundColor ==
                              //             AppColors.blackColor
                              //         ? Theme.of(
                              //           context,
                              //         ).colorScheme.onPrimaryContainer
                              //         : i != selectValueNavigation
                              //         ? Theme.of(
                              //           context,
                              //         ).colorScheme.onPrimaryContainer
                              //         : Theme.of(context).primaryColorDark,
                            ),
                            child: IntrinsicWidth(
                              stepWidth:
                              MediaQuery.of(
                                context,
                              ).size.width /
                                  2.9,
                              child: Row(
                                spacing: 10,
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [

                                  Transform.scale(
                                    scale: 1.3,
                                    child: SvgPicture.asset(
                                      chatSettingIcon[i][0],
                                      color:
                                      Theme.of(
                                        context,
                                      ).iconTheme.color,
                                      width: 20,
                                      height: 20,
                                    ),
                                  ),

                                  // CommonSvgPictureWidget(
                                  //   width: 20,
                                  //   height: 20,
                                  //   image: ,
                                  //   color: AppColors.whiteColor,
                                  // ),
                                  AppText(
                                    text: chatSettingIcon[i][1],
                                    textSize: 16.0,
                                    style: AppTextStyle.regular,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          // SizedBox(
          //   height: 50,
          //   child: Selector<ChatProvider, int>(
          //     selector: (_, provider) => provider.selectIndex,
          //     builder: (context, selectValueNavigation, child) {
          //       return Padding(
          //         padding: const EdgeInsets.only(
          //           left: 20,
          //           right: 20,
          //           top: 2,
          //           bottom: 2,
          //         ),
          //         child: Consumer<ChatMessageController>(
          //           builder:
          //               (context, provider, child) => ListView.builder(
          //                 padding: EdgeInsets.zero,
          //
          //                 scrollDirection: Axis.horizontal,
          //                 itemCount: chatSettingIcon.length,
          //
          //                 itemBuilder: (context, i) {
          //                   return Padding(
          //                     padding: EdgeInsets.all(3),
          //
          //                     child: InkWell(
          //                       splashColor: Colors.transparent,
          //                       // You can adjust or remove to change effect
          //                       highlightColor: Colors.transparent,
          //                       // removes the highlig
          //                       onTap: () {
          //                         if (!provider.loading) {
          //                           if (i == 2) {
          //                             widget.onValueSelected?.call('chat');
          //                           } else {
          //                             widget.onValueSelected?.call('');
          //                           }
          //
          //                           _chatProvider!.setSelectIndexPage(i);
          //                         }
          //                       },
          //                       child:
          //                           i != selectValueNavigation
          //                               ? Padding(
          //                                 padding: const EdgeInsets.only(
          //                                   left: 5,
          //                                   right: 12,
          //                                 ),
          //                                 child:
          //
          //                                 chatSettingIcon[i][1]=="Notification"?
          //                                 Badge.count(
          //                                   isLabelVisible:notificationCount==0?false:true ,
          //                                   count: notificationCount>100?99:notificationCount,  // ✅ Proper Text label
          //                                   backgroundColor: Colors.red,
          //
          //                                   child: CircleAvatar(
          //                                     backgroundColor:
          //                                         AppColors.transparentColor,
          //                                     child: Transform.scale(
          //                                       scale: 1.3,
          //                                       child: SvgPicture.asset(
          //                                         chatSettingIcon[i][0],
          //
          //                                         width: 20,
          //                                         height: 20,
          //                                         color:
          //                                             Theme.of(
          //                                               context,
          //                                             ).iconTheme.color,
          //                                       ),
          //                                     ),
          //                                   ),
          //                                 ):   CircleAvatar(
          //                                   backgroundColor:
          //                                   AppColors.transparentColor,
          //                                   child: Transform.scale(
          //                                     scale: 1.3,
          //                                     child: SvgPicture.asset(
          //                                       chatSettingIcon[i][0],
          //
          //                                       width: 20,
          //                                       height: 20,
          //                                       color:
          //                                       Theme.of(
          //                                         context,
          //                                       ).iconTheme.color,
          //                                     ),
          //                                   ),
          //                                 )
          //                               )
          //                               : Container(
          //                                 padding: EdgeInsets.all(10),
          //                                 decoration: BoxDecoration(
          //                                   border: Border.all(
          //                                     color: Color(0xffC3C3C3),
          //                                   ),
          //                                   color:
          //                                       Theme.of(
          //                                         context,
          //                                       ).tabBarTheme.indicatorColor,
          //                                   // color:
          //                                   //         Theme.of(context).scaffoldBackgroundColor ==
          //                                   //                 AppColors.blackColor
          //                                   //             ? Colors.transparent
          //                                   //             : Color(0xffE0E0E0),
          //                                   //   ),
          //                                   borderRadius: BorderRadius.circular(
          //                                     AppStyle.borderRadiusButton,
          //                                   ),
          //                                   shape: BoxShape.rectangle,
          //                                   // color:
          //                                   //     Theme.of(context).scaffoldBackgroundColor ==
          //                                   //             AppColors.blackColor
          //                                   //         ? Theme.of(
          //                                   //           context,
          //                                   //         ).colorScheme.onPrimaryContainer
          //                                   //         : i != selectValueNavigation
          //                                   //         ? Theme.of(
          //                                   //           context,
          //                                   //         ).colorScheme.onPrimaryContainer
          //                                   //         : Theme.of(context).primaryColorDark,
          //                                 ),
          //                                 child: IntrinsicWidth(
          //                                   stepWidth:
          //                                       MediaQuery.of(
          //                                         context,
          //                                       ).size.width /
          //                                       2.9,
          //                                   child: Row(
          //                                     spacing: 10,
          //                                     mainAxisSize: MainAxisSize.max,
          //                                     // Change to min for content-fit
          //                                     mainAxisAlignment:
          //                                         MainAxisAlignment.center,
          //                                     children: [
          //
          //                                               Transform.scale(
          //                                         scale: 1.3,
          //                                         child: SvgPicture.asset(
          //                                           chatSettingIcon[i][0],
          //                                           color:
          //                                           Theme.of(
          //                                             context,
          //                                           ).iconTheme.color,
          //                                           width: 20,
          //                                           height: 20,
          //                                         ),
          //                                       ),
          //
          //                                       // CommonSvgPictureWidget(
          //                                       //   width: 20,
          //                                       //   height: 20,
          //                                       //   image: ,
          //                                       //   color: AppColors.whiteColor,
          //                                       // ),
          //                                       AppText(
          //                                         text: chatSettingIcon[i][1],
          //                                         textSize: 16.0,
          //                                         style: AppTextStyle.regular,
          //                                       ),
          //                                     ],
          //                                   ),
          //                                 ),
          //                               ),
          //                     ),
          //                   );
          //                 },
          //               ),
          //         ),
          //       );
          //     },
          //   ),
          // ),

          Selector<ChatProvider, int>(
            selector: (_, provider) => provider.selectIndex,
            builder: (context, selectValueNavigation, child) {
              return Expanded(
                child: _chatProvider!.openPage(selectValueNavigation,context),
              );
            },
          ),
        ],
      ),
    );
  }

  EdgeInsets getHorizontalPadding(
    int i,
    BuildContext context,
    int selectValueNavigation,
  ) {
    final width = MediaQuery.of(context).size.width;

    final double selectedHPad = width * 0.10; // 12% of screen width
    final double unselectedHPad = width * 0.04; // 3% of screen width

    if (i == selectValueNavigation) {
      final label = chatSettingIcon[i][1];
      if (label == "Chat" || label == "Call") {
        return EdgeInsets.symmetric(horizontal: width * 0.085);
      } else if (label == "Notification") {
        return EdgeInsets.symmetric(horizontal: width * 0.055);
      } else {
        return EdgeInsets.symmetric(horizontal: width * 0.09);
      }
    } else {
      return EdgeInsets.symmetric(horizontal: unselectedHPad);
    }
  }
}

Container displayRow(String name, String image) {
  return Container(
    padding: EdgeInsets.all(10),
    child: Row(
      children: [
        name.contains("New Chat")
            ? SvgPicture.asset(
              image,
              height: 15.0,
              width: 20.0,
              fit: BoxFit.contain,

              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).iconTheme.color,
            )
            : SvgPicture.asset(
              image,
              height: 20.0,
              width: 20.0,
              fit: BoxFit.contain,

              color:
                  Theme.of(
                    navigatorGlobalKey.currentState!.context,
                  ).iconTheme.color,
            ),
        name.contains("New Chat") ? SizedBox(width: 15) : SizedBox(width: 10),
        AppText(text: name, textSize: 14.0, style: AppTextStyle.regular),
      ],
    ),
  );
}

EdgeInsets getDynamicPadding(String label, bool isSelected) {
  if (!isSelected) {
    return const EdgeInsets.symmetric(horizontal: 15, vertical: 8);
  }

  // Base horizontal padding per character (e.g., 4.0 px per character)
  final basePaddingPerChar = 4.0;
  final calculatedPadding = label.length * basePaddingPerChar;

  // Restrict padding range to avoid too small or too large paddings
  final horizontalPadding = calculatedPadding.clamp(20.0, 60.0);

  return EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8);
}
