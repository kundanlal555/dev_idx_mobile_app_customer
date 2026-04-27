import 'package:flutter_social_share_plugin/flutter_social_share.dart'
    as socialLink;

import '../AppUtils/app_export_file.dart';
import '../AppUtils/debouncer.dart';
import '../HomeScreen/Controller/share_member_controller.dart';
import '../ShinnerLoader/share_loading_item.dart';
import '../helper/avatar_color_generator.dart';
import 'building_item.dart';

class ShareMemberBottomSheet extends StatelessWidget {
  final ScrollController scrollController;
  final double bottomSheetOffset;

  ShareMemberBottomSheet({
    super.key,
    required this.scrollController,
    required this.bottomSheetOffset,
  });

  final Debouncer _debouncer = Debouncer();

  @override
  Widget build(BuildContext context) {

      return Scaffold(
        // Bottom share bar (only conditionally shown)
        bottomNavigationBar: Consumer<ShareMemberController>(
          builder: (context, controller, child) =>     SizedBox(
          width: double.maxFinite,
          child: Padding(
            padding: const EdgeInsets.only(left: 15,right: 15,bottom: 15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [


                controller.hasWhatsApp || controller.hasFaceBookApp
                    ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (controller.hasWhatsApp)
                      _buildShareButton(
                        Share.whatsapp,
                        AssetsImage.whatAppIconSvg,
                        context,
                        "Whatsapp",
                        controller.encryptedUrl,
                      ),
                    _buildShareButton(
                      Share.share_system,
                      AssetsImage.linkIconSvg,
                      context,
                      "Copy link",
                      controller.encryptedUrl,
                    ),
                    _buildShareButton(
                      Share.share_system,
                      AssetsImage.shareIcon,
                      context,
                      "Share to",
                      controller.encryptedUrl,
                    ),
                    if (controller.hasFaceBookApp)
                      _buildShareButton(
                        Share.facebook,
                        AssetsImage.faceBookSvgIcon,
                        context,
                        "Facebook",
                        controller.encryptedUrl,
                      ),
                  ],
                )
                    : Row(
                  children: [
                    _buildShareButton(
                      Share.share_system,
                      AssetsImage.linkIconSvg,
                      context,
                      "Copy link",
                      controller.encryptedUrl,
                    ),
                    commonHorizontalSpace(0.085),
                    _buildShareButton(
                      Share.share_system,
                      AssetsImage.shareIcon,
                      context,
                      "Share to",
                      controller.encryptedUrl,
                    ),
                  ],
                ),

                commonVerticalSpace(0.05),
              ],
                      ),
          ),
          )),
        body: Container(
          color: Theme.of(context).colorScheme.surface,
          padding: const EdgeInsets.all(16),
          child: Consumer<ShareMemberController>(
            builder: (context, controller, child) => ListView(
              controller: scrollController,
              children: [
                // App bar row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    iconArrowButton(context, () => Navigator.pop(context)),
                    AppText(
                      text: "Share",
                      textSize: 18.0,
                      lineHeight: 1.5,
                      style: AppTextStyle.medium,
                    ),
                    SizedBox(
                      width: 50,
                      child: controller.loadingShare
                          ? const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : GestureDetector(
                        onTap: () => controller.sendLinkProperty(),
                        child: AppText(
                          text: controller.selectMemberList.isEmpty
                              ? ""
                              : "Done",
                          textSize: 16.0,
                          lineHeight: 1.5,
                          style: AppTextStyle.medium,
                        ),
                      ),
                    ),
                  ],
                ),

                commonVerticalSpace(0.01),

                // Search field
                CustomTextField(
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
                      ),
                    ),
                    suffixIconColor: Theme.of(context).iconTheme.color,
                    hintStyle:  TextStyle(
                      color: AppColors.outLineGrayColor400,
                      fontFamily: fontfamily,
                      fontSize: 14.0,
                    ),
                    suffixIcon: Visibility(
                      visible: controller.searchControllerText.text.isNotEmpty,
                      child: IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () {
                          controller.resetSearch();
                        },
                      ),
                    ),
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    fillColor: Theme.of(context).colorScheme.onPrimary,
                    contentPadding: EdgeInsets.only(top: 5),
                    filled: true,
                  ),
                  onChanged: (value) {
                    controller.notifyListeners();
                    _debouncer.run(() {
                      controller.getPropertyAPI(value);
                    });
                  },
                  numberOfLines: 1,
                ),

                commonVerticalSpace(0.03),

                // ✅ Correct loader / no data / grid behavior
                if (controller.loading)
                  const ShareLoadingItem()
                else if (controller.shareMemberList.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        commonVerticalSpace(0.12),
                        AppText(
                          text: "No Record Found",
                        ),
                        commonVerticalSpace(0.2),
                      ],
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 7 / 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: controller.shareMemberList.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          controller.setSelectValue(controller.shareMemberList[index]);
                        },
                        child: Row(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  clipBehavior: Clip.antiAliasWithSaveLayer,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AvatarColorGenerator.getColor(
                                      controller.shareMemberList[index].name ?? "",
                                    ),
                                  ),
                                  child: NetworkImageWidget(
                                    imageUrl: controller
                                        .shareMemberList[index].image?.fileUrl ??
                                        "",
                                    firstName: controller
                                        .shareMemberList[index].name ??
                                        "",
                                    lastName: controller
                                        .shareMemberList[index].name?.substring(1) ??
                                        "",
                                    fit: BoxFit.cover,
                                    textSize: 20.0,
                                  ),
                                ),
                                controller.shareMemberList[index].isCheck==true
                                    ? Positioned(
                                  bottom: -2,
                                  right: 0,
                                  child: CircleAvatar(
                                    backgroundColor: AppColors.blackColor,
                                    radius: 10,
                                    child: Icon(Icons.check, size: 15),
                                  ),
                                )
                                    : const SizedBox.shrink(),
                              ],
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  commonVerticalSpace(0.005),
                                  AppText(
                                    text:
                                    controller.shareMemberList[index].name ?? "",
                                    textSize: 14.0,
                                    style: AppTextStyle.medium,
                                    lineHeight: 1.4,
                                    maxlines: 1,
                                  ),
                                  AppText(
                                    text:
                                    controller.shareMemberList[index].type ?? "",
                                    textSize: 12.0,
                                    style: AppTextStyle.regular,
                                    lineHeight: 1.4,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),


                Divider(),
              ],
            ),
          ),
        ),
      );
    }


    // return Container(
    //   color: Theme.of(context).colorScheme.surface,
    //
    //   padding: EdgeInsets.all(16),
    //   child: Consumer<ShareMemberController>(
    //     builder:
    //         (context, controller, child) => ListView(
    //           controller: scrollController,
    //           children: [
    //             Row(
    //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //               children: [
    //                 iconArrowButton(context, () => Navigator.pop(context)),
    //                 AppText(
    //                   text: "Share",
    //                   textSize: 18.0,
    //                   lineHeight: 1.5,
    //                   style: AppTextStyle.medium,
    //                 ),
    //
    //                 SizedBox(
    //                   width: 50,
    //                   // Adjust based on your "Done" button's max width + padding
    //                   child:
    //                       controller.loadingShare
    //                           ? const Center(
    //                             child: CircularProgressIndicator(
    //                               strokeWidth: 2,
    //                             ),
    //                           )
    //                           : GestureDetector(
    //                             onTap: () => controller.sendLinkProperty(),
    //                             child: AppText(
    //                               text:
    //                                   controller.selectMemberList.isEmpty
    //                                       ? ""
    //                                       : "Done",
    //                               textSize: 16.0,
    //                               lineHeight: 1.5,
    //                               style: AppTextStyle.medium,
    //                             ),
    //                           ),
    //                 ),
    //               ],
    //             ),
    //
    //             commonVerticalSpace(0.01),
    //             CustomTextField(
    //               cPadding: EdgeInsets.only(left: 10, top: 10),
    //               keyboardType: TextInputType.text,
    //               controller: controller.searchControllerText,
    //               decorationBox: InputDecoration(
    //                 hintText: "Search contact",
    //                 prefixIcon: Transform.scale(
    //                   scale: 0.9,
    //                   child: Image.asset(
    //                     AssetsImage.searchIcon,
    //                     color: Theme.of(context).iconTheme.color,
    //                     // color: Color(0xff909090),
    //                   ),
    //                 ),
    //                 suffixIconColor: Theme.of(context).iconTheme.color,
    //                 //AppColors.grayLightTextColor,
    //                 hintStyle: TextStyle(
    //                   color: AppColors.outLineGrayColor400,
    //                   fontFamily: fontfamily,
    //                   fontSize: 14.0,
    //                 ),
    //
    //                 suffixIcon: Visibility(
    //                   visible: controller.searchControllerText.text.isNotEmpty,
    //                   child: IconButton(
    //                     icon: Icon(Icons.close),
    //                     onPressed: () {
    //                       controller.resetSearch();
    //                     },
    //                   ),
    //                 ),
    //                 enabledBorder: InputBorder.none,
    //                 focusedBorder: InputBorder.none,
    //                 fillColor: Theme.of(context).colorScheme.onPrimary,
    //                 contentPadding: EdgeInsets.only(top: 5),
    //
    //                 ///Color(0xffC3C3C3).withAlpha(50),
    //                 filled: true,
    //               ),
    //               onChanged: (value) {
    //                 controller.notifyListeners();
    //                 _debouncer.run(() {
    //                   controller.getPropertyAPI(value);
    //                 });
    //               },
    //               numberOfLines: 1,
    //             ),
    //
    //             commonVerticalSpace(0.03),
    //             controller.loading
    //                 ? ShareLoadingItem()
    //                 : !controller.shareMemberList.isEmpty
    //                 ? Center(
    //                   child: Column(
    //                     children: [
    //                       commonVerticalSpace(0.12),
    //                       AppText(text: "No Record Found"),
    //                       commonVerticalSpace(0.2),
    //                     ],
    //                   ),
    //                 )
    //                 : GridView.builder(
    //                   shrinkWrap: true,
    //                   physics: NeverScrollableScrollPhysics(),
    //                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    //                     crossAxisCount: 2,
    //                     childAspectRatio: 7 / 2, // Adjust for image height
    //                     crossAxisSpacing: 8,
    //                     mainAxisSpacing: 12,
    //                   ),
    //                   itemCount: controller.shareMemberList.length,
    //                   itemBuilder: (context, index) {
    //                     return GestureDetector(
    //                       onTap: () {
    //                         controller.setSelectValue(index);
    //                       },
    //                       child: Row(
    //                         children: [
    //                           Stack(
    //                             clipBehavior: Clip.none,
    //                             children: [
    //                               Container(
    //                                 width: 50,
    //                                 height: 50,
    //                                 clipBehavior: Clip.antiAliasWithSaveLayer,
    //                                 decoration: BoxDecoration(
    //                                   shape: BoxShape.circle,
    //                                   color: AvatarColorGenerator.getColor(
    //                                     controller
    //                                             .shareMemberList[index]
    //                                             .name ??
    //                                         "",
    //                                   ),
    //                                 ),
    //                                 child: NetworkImageWidget(
    //                                   imageUrl:
    //                                       controller
    //                                           .shareMemberList[index]
    //                                           .image
    //                                           ?.fileUrl ??
    //                                       "",
    //                                   firstName:
    //                                       controller
    //                                           .shareMemberList[index]
    //                                           .name ??
    //                                       "",
    //                                   lastName:
    //                                       controller
    //                                           .shareMemberList[index]
    //                                           .name ??
    //                                       "",
    //                                   fit: BoxFit.cover,
    //                                   textSize: 20.0,
    //                                 ),
    //                               ),
    //                               controller.shareMemberList[index].isCheck
    //                                   ? Positioned(
    //                                     bottom: -2,
    //                                     right: 0,
    //                                     child: CircleAvatar(
    //                                       backgroundColor: AppColors.blackColor,
    //                                       radius: 10,
    //                                       child: Icon(Icons.check, size: 15),
    //                                     ),
    //                                   )
    //                                   : SizedBox(),
    //                             ],
    //                           ),
    //                           SizedBox(width: 8),
    //                           Expanded(
    //                             child: Column(
    //                               crossAxisAlignment: CrossAxisAlignment.start,
    //                               children: [
    //                                 commonVerticalSpace(0.005),
    //                                 AppText(
    //                                   text:
    //                                       controller
    //                                           .shareMemberList[index]
    //                                           .name ??
    //                                       "",
    //                                   textSize: 14.0,
    //                                   style: AppTextStyle.medium,
    //                                   lineHeight: 1.4,
    //                                   maxlines: 1,
    //                                 ),
    //                                 AppText(
    //                                   text:
    //                                       controller
    //                                           .shareMemberList[index]
    //                                           .type ??
    //                                       "",
    //                                   textSize: 12.0,
    //                                   style: AppTextStyle.regular,
    //                                   lineHeight: 1.4,
    //                                 ),
    //                               ],
    //                             ),
    //                           ),
    //                         ],
    //                       ),
    //                     );
    //                   },
    //                 ),
    //
    //             !controller.shareMemberList.isEmpty? Column(
    //               children: [
    //                 Divider(),
    //                 commonVerticalSpace(0.05),
    //                 controller.hasWhatsApp || controller.hasFaceBookApp
    //                     ? Row(
    //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //
    //                   children: [
    //                     controller.hasWhatsApp
    //                         ? _buildShareButton(
    //                       Share.whatsapp,
    //                       AssetsImage.whatAppIconSvg,
    //                       context,
    //                       "Whatsapp",
    //                       controller.encryptedUrl,
    //                     )
    //                         : SizedBox(),
    //                     _buildShareButton(
    //                       Share.share_system,
    //                       AssetsImage.linkIconSvg,
    //                       context,
    //                       "Copy link",
    //                       controller.encryptedUrl,
    //                     ),
    //
    //                     _buildShareButton(
    //                       Share.share_system,
    //                       AssetsImage.shareIcon,
    //                       context,
    //                       "Share to",
    //                       controller.encryptedUrl,
    //                     ),
    //                     controller.hasFaceBookApp
    //                         ? _buildShareButton(
    //                       Share.facebook,
    //                       AssetsImage.faceBookSvgIcon,
    //                       context,
    //                       "Facebook",
    //                       controller.encryptedUrl,
    //                     )
    //                         : SizedBox(),
    //                   ],
    //                 )
    //                     : Row(
    //                   children: [
    //                     _buildShareButton(
    //                       Share.share_system,
    //                       AssetsImage.linkIconSvg,
    //                       context,
    //                       "Copy link",
    //                       controller.encryptedUrl,
    //                     ),
    //                     commonHorizontalSpace(0.085),
    //                     _buildShareButton(
    //                       Share.share_system,
    //                       AssetsImage.shareIcon,
    //                       context,
    //                       "Share to",
    //                       controller.encryptedUrl,
    //                     ),
    //                   ],
    //                 ),
    //               ],
    //             ): commonVerticalSpace(0.01),
    //
    //           ],
    //         ),
    //   ),
    // );
  }

  Widget _buildShareButton(
    Share type,
    String assetPath,
    BuildContext context,
    String documentLabel,
    String encryptedUrl,
  ) {
    return GestureDetector(
      onTap: () {
        if (documentLabel == "Copy link") {
          copyToClipboard(
            message: "Copied",
            context: navigatorGlobalKey.currentState!.context,
            text: encryptedUrl,
          );
        } else {
          onButtonTap(type, encryptedUrl);
        }
      },

      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            child: Transform.scale(
              scale: 1,
              child: Padding(
                padding:
                    assetPath.contains(AssetsImage.linkIconSvg)
                        ? EdgeInsets.only(top: 10)
                        : EdgeInsets.zero,
                child: SvgPicture.asset(
                  assetPath,
                  width: 25,
                  height: 25,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).iconTheme.color ?? Colors.grey,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
          commonVerticalSpace(0.01),
          AppText(
            text: documentLabel,
            textSize: 14.0,
            style: AppTextStyle.medium,
          ),
        ],
      ),
    );
  }


Future<void> onButtonTap(Share share, String encryptedUrl) async {
  String msg = encryptedUrl;

  String? response;
  final socialLink.FlutterSocialShare flutterShareMe =
      socialLink.FlutterSocialShare();
  switch (share) {
    case Share.facebook:
      response = await flutterShareMe.shareToFacebook(msg: msg);
      break;
    case Share.twitter:
      response = await flutterShareMe.shareToTwitter(msg: msg);
      break;
    case Share.whatsapp:
      response = await flutterShareMe.shareToWhatsApp(msg: msg);
      break;
    case Share.whatsapp_business:
      response = await flutterShareMe.shareToWhatsApp(msg: msg);
      break;

    case Share.share_system:
      response = await flutterShareMe.shareToSystem(msg: msg);

      break;
    case Share.share_sms:
      response = await flutterShareMe.shareToSms(msg: msg);
      break;
    case Share.share_mail:
      response = await flutterShareMe.shareToMail(
        mailBody: msg,
        mailSubject: 'Flutter Social Share',
        mailRecipients: ['fluttersocialshare@pub.dev'],
      );
      break;
    case Share.share_instagram:
      // TODO: Handle this case.
      throw UnimplementedError();
    case Share.share_telegram:
      // TODO: Handle this case.
      throw UnimplementedError();
  }
  debugPrint(response);
}
