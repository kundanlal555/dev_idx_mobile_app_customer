import 'package:idx_client_app/AppUtils/debouncer.dart';

import '../../ChatScreen/UploadDocumentScreen/Controller/save_document_controller.dart';
import '../../helper/date_helper.dart';

import '../../AppUtils/app_export_file.dart';

class SavedDocumentPage extends StatelessWidget {
  final ScrollController scrollController;
  final double bottomSheetOffset;

   SavedDocumentPage({
    super.key,
    required this.scrollController,
    required this.bottomSheetOffset,
  });
  final Debouncer  _debouncer=Debouncer();
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: EdgeInsets.all(16),
      child:  Consumer<SaveDocumentController>(
        builder:
            (context, controller, child) =>ListView(
        padding: EdgeInsets.zero,
        controller: scrollController,
        children: [
          commonVerticalSpace(0.01),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              iconArrowButton(context, () => Navigator.pop(context)),


                        controller.userRequestDocument.isEmpty
                            ? SizedBox()
                            : GestureDetector(
                              onTap: () {
                                // Safe access with null check

                                if (controller.selectValue != -1) {
                                  final selectedDoc = controller
                                      .userRequestDocument
                                      .elementAtOrNull(controller.selectValue);
                                  Navigator.pop(context, selectedDoc!.toJson());
                                } else {
                                  getFailedMessage('No document selected');
                                }
                              },
                              child: Padding(
                                padding: EdgeInsets.only(right: 10),
                                child: AppText(
                                  text: "Share",
                                  textSize: 18.0,
                                  lineHeight: 1.5,
                                  color: AppColors.blueColor,
                                  style: AppTextStyle.title,
                                ),
                              ),
                            ),

            ],
          ),
          commonVerticalSpace(0.02),
          CustomTextField(
            cPadding: EdgeInsets.only(left: 10, top: 10),
            keyboardType: TextInputType.text,
            controller:
            controller
                .searchControllerText,
            decorationBox: InputDecoration(
              hintText: "Search Document",
              prefixIcon: Transform.scale(
                scale: 0.9,
                child: Image.asset(
                  AssetsImage.searchIcon,
                  color: Theme.of(context).iconTheme.color,
                  // color: Color(0xff909090),
                ),
              ),
              suffixIconColor: Theme.of(context).iconTheme.color,
              //AppColors.grayLightTextColor,
              hintStyle: TextStyle(
                color: AppColors.outLineGrayColor400,
                fontFamily: fontfamily,
                fontSize: 14.0,
              ),

              suffixIcon: Visibility(
                visible: controller.searchControllerText.text.isNotEmpty,
                child: IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () {
                    controller.clearSearch();
                  },
                )),
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              fillColor: Theme.of(context).colorScheme.onPrimary,
              contentPadding: EdgeInsets.only(top: 5),

              ///Color(0xffC3C3C3).withAlpha(50),
              filled: true,
            ),
            onChanged: (value) {
              controller.notifyListeners();
              _debouncer.run(() {
                controller.onSearchChanged(
                  value,
                );
              });
            },
            numberOfLines: 1,
          ),
          commonVerticalSpace(0.02),
          Consumer<SaveDocumentController>(
            builder: (context, controller, child) {
              if (controller.loading) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    commonVerticalSpace(0.25),
                    Center(child: CircularProgressIndicator()),
                  ],
                );
              } else if (controller.userRequestDocument.isEmpty) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    commonVerticalSpace(0.2),
                    Center(
                      child: AppText(
                        text: "No Record Found",
                        textSize: 16.0,
                        style: AppTextStyle.medium,
                      ),
                    ),
                  ],
                );
              }

              return ListView.separated(
                itemCount: controller.userRequestDocument.length,
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, i) {
                  final doc = controller.userRequestDocument[i];
                  final isSelected = controller.selectValue == i;

                  return GestureDetector(
                    onTap: () {
                      controller.setSelectValue(i);
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            controller.setSelectValue(i);
                          },
                          child: Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    isSelected
                                        ? AppColors.blueColor
                                        : Colors.grey,
                                width: 2,
                              ),
                            ),
                            child:
                                isSelected
                                    ? Center(
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: AppColors.blueColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    )
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 44,
                          height: 44,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.blueColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: SvgPicture.asset(
                            AssetsImage.documentSvg,
                            color: AppColors.blueColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                text:
                                    doc
                                        .userRequestDocumentItemFile
                                        ?.file
                                        .fileName ??
                                    "",
                                textSize: 15.5,
                                style: AppTextStyle.title,
                                maxlines: 1,
                                lineHeight: 1.3,
                              ),
                              const SizedBox(height: 6),
                              AppText(
                                text: DateHelper.getDateYYYMMDDHMMA(
                                  doc.createdAt,
                                ),
                                textSize: 13.0,
                                color: Colors.grey.shade600,
                                style: AppTextStyle.regular,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        previewPhotoPage,
                                        arguments: {
                                          "urlFile":
                                              doc
                                                  .userRequestDocumentItemFile
                                                  ?.file
                                                  .fileUrl,
                                          "reason": "",
                                          "fileName":
                                              doc
                                                  .userRequestDocumentItemFile
                                                  ?.file
                                                  .fileName,
                                        },
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.blueColor,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: AppText(
                                        text: "Preview",
                                        textSize: 12.0,
                                        color: AppColors.whiteColor,
                                        style: AppTextStyle.medium,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
                // itemBuilder: (context, i) {
                //   return GestureDetector(
                //     onTap: () {
                //       controller.setSelectValue(i);
                //     },
                //     child: Padding(
                //       padding: const EdgeInsets.only(left: 4, right: 4),
                //       child: Row(
                //         mainAxisAlignment: MainAxisAlignment.start,
                //         crossAxisAlignment: CrossAxisAlignment.center,
                //         children: [
                //           SizedBox(
                //             width: 30,
                //
                //             child: RadioListTile<int>(
                //               value: i,
                //               groupValue: controller.selectValue,
                //               onChanged: (value) {
                //                 controller.setSelectValue(value!);
                //               },),
                //           ),
                //           commonHorizontalSpace(0.01),
                //           ClipRRect(
                //             borderRadius: BorderRadius.circular(7),
                //             child: SizedBox(
                //               width: 50,
                //               height: 35,
                //               child: Transform.scale(
                //                 scale: 1,
                //                 child: SvgPicture.asset(
                //                   AssetsImage.documentSvg,
                //                   color: Theme
                //                       .of(context)
                //                       .iconTheme
                //                       .color,
                //                   width: 35,
                //                   height: 35,
                //                 ),
                //               ),
                //             ),
                //           ),
                //           commonHorizontalSpace(0.025),
                //           Expanded(
                //             child: Column(
                //               crossAxisAlignment: CrossAxisAlignment
                //                   .start,
                //               children: [
                //
                //                 AppText(
                //                   text: controller.userRequestDocument[i]
                //                       .userRequestDocumentItemFile?.file
                //                       .fileName ?? "",
                //                   textSize: 15.0,
                //                   style: AppTextStyle.title,
                //                   lineHeight: 1.4,
                //                   maxlines: 1,
                //
                //
                //                 ),
                //                 commonVerticalSpace(0.002),
                //                 AppText(
                //                   text: DateHelper.getDateYYYMMDDHMMA(
                //                       controller.userRequestDocument[i]
                //                           .createdAt),
                //                   textSize: 15.0,
                //                   style: AppTextStyle.regular,
                //
                //
                //                 ),
                //                 commonVerticalSpace(0.005),
                //                 GestureDetector(
                //                   onTap: () {
                //
                //
                //
                //                     // Navigator.pushNamed(
                //                     //   context,
                //                     //   previewPhotoPage,
                //                     //   arguments: {
                //                     //     "urlFile":
                //                     //     conversationMessageController
                //                     //         .messageChatList[labelIndex]
                //                     //         .messages[index]
                //                     //         .userRequestDocument!
                //                     //         .userRequestDocumentItems[i]
                //                     //         .userRequestDocumentItemFile!
                //                     //         .file
                //                     //         .fileUrl,
                //                     //     "reason":
                //                     //     conversationMessageController
                //                     //         .messageChatList[labelIndex]
                //                     //         .messages[index]
                //                     //         .userRequestDocument!
                //                     //         .userRequestDocumentItems[i]
                //                     //         .userRequestDocumentItemFile!
                //                     //         .rejectReason??"",
                //                     //     "fileName":  conversationMessageController
                //                     //         .messageChatList[labelIndex]
                //                     //         .messages[index]
                //                     //         .userRequestDocument!
                //                     //         .userRequestDocumentItems[i]
                //                     //         .userRequestDocumentItemFile!.file.fileName,
                //                     //   },
                //                     // );
                //                   },
                //                   child: Align(
                //                     alignment: Alignment.topRight,
                //                     child: Container(
                //                       padding: EdgeInsets.all(8),
                //                       decoration: BoxDecoration(
                //                         borderRadius: BorderRadius.circular(8),
                //                         color: Color(0xff010919).withAlpha(80),
                //                       ),
                //
                //                       child: AppText(
                //                         text: "Preview",
                //                         textSize: 12.0,
                //
                //                         color: AppColors.whiteColor,
                //                         style: AppTextStyle.medium,
                //                       ),
                //                     ),
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           ),
                //         ],
                //
                //       ),
                //     ),
                //   );
                // },
                separatorBuilder: (BuildContext context, int index) {
                  return Divider(indent: 100);
                },
              );
            },
          ),
        ],
      )),
    );
  }
}
