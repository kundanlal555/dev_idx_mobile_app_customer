
import 'package:bottom_sheet/bottom_sheet.dart';
import '../../ChatScreen/UploadDocumentScreen/saved_document_page.dart';

import '../../Model/ChatModel/message_response_model.dart';

import '../../AppUtils/app_export_file.dart';
import 'package:dotted_border/dotted_border.dart';

import 'Controller/save_document_controller.dart';
import 'Controller/upload_document_controller.dart';

class UploadDocumentPage extends StatelessWidget {
  const UploadDocumentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildActionButtons(context),
      appBar: customAppBar(title: "Upload"),
      body: Consumer<UploadDocumentController>(
        builder: (context, controller, child) {
          if (controller.userRequestDocumentList!.isEmpty) {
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
          } else {
            return Padding(
              padding: EdgeInsets.all(16),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: controller.userRequestDocumentList!.length,
                itemBuilder: (BuildContext context, int index) {
                  final doc = controller.userRequestDocumentList![index];
                  final cleanLabel = doc.documentLabel
                      .toString()
                      .trim()
                      .replaceAll(RegExp(r'[()]'), '');

                  if (doc.status.toLowerCase() == "completed" ||
                      doc.status.toLowerCase() == "accepted" ||
                      doc.status.toLowerCase() == "uploaded") {
                    return const SizedBox();
                  }

                  final hasProgress = controller.uploadProgressMap.containsKey(
                    cleanLabel,
                  );
                  final uploadStatus = controller.uploadStatusMap[cleanLabel];
                  printLog("uploadStatus", uploadStatus.toString());
                  printLog("hasProgress", hasProgress.toString());
                  final showUploadedTile =
                      (hasProgress && uploadStatus == "success");

                  return showUploadedTile
                      ? Padding(
                        padding: const EdgeInsets.only(left: 8, right: 8),
                        child: _buildUploadedTile(
                          context,
                          doc,
                          cleanLabel,
                          controller,
                        ),
                      )
                      : Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: _buildUploadContainer(
                          context,
                          index,
                          doc.documentLabel,
                          controller,
                          cleanLabel,
                        ),
                      );
                },
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildUploadedTile(
    BuildContext context,
    UserRequestDocumentItem doc,
    String cleanLabel,
    UploadDocumentController controller,
  ) {
    return ListTile(
      minLeadingWidth: 2,
      horizontalTitleGap: 20,
      contentPadding: EdgeInsets.zero,
      leading: SvgPicture.asset(AssetsImage.documentSvg, width: 30, height: 30),
      title: AppText(
        text: doc.documentLabel,
        textSize: 14.0,
        lineHeight: 1.4,
        style: AppTextStyle.medium,
      ),
      subtitle: LinearProgressIndicator(
        color: AppColors.darkGreen,
        value: controller.uploadProgressMap[doc.documentLabel],
        minHeight: 5,
        borderRadius: BorderRadius.circular(10),
      ),
      trailing: Icon(
        Icons.check_circle_outline,
        color: AppColors.greenColor,
        size: 25,
      ),
    );
  }

  // In your ListView.builder itemBuilder:
  Widget _buildUploadContainer(
    BuildContext context,
    int index,
    String label,
    UploadDocumentController controller,
    String cleanLabel,
  ) {
    final hasError =
        controller.uploadDocumentMap[cleanLabel] == "" ? true : false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ LABEL WITH ERROR INDICATOR
        Row(
          children: [
            Expanded(
              child: AppText(
                text: label,
                textSize: 18.0,
                maxlines: 2,
                lineHeight: 1.4,

                color: hasError ? AppColors.redColor : null,
              ),
            ),
            if (hasError)
              Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.error, color: AppColors.redColor, size: 16),
              ),
          ],
        ),
        commonVerticalSpace(0.01),

        // ✅ RED DOTTED BORDER CONTAINER (code above)
        _buildErrorBorderContainer(context, index, controller, cleanLabel),
        commonVerticalSpace(0.025),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: AppText(
                text: "Or",
                color: AppColors.gray600Color.withAlpha(150),
                style: AppTextStyle.title,
                textSize: 16.0,
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),

        commonVerticalSpace(0.01),
        GestureDetector(
          onTap: () {

            _showBottomSheet(context,controller.chatId.toString(),label,controller,index);
          },
          child: Center(
            child: AppText(
              text: "Upload from Saved Documents",
              color: AppColors.blueColor,
              style: AppTextStyle.title,
              textSize: 16.0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Consumer<UploadDocumentController>(
        builder: (context, controller, child) {
          final isComplete = controller.isUploadValid;
          final pendingCount = controller.getPendingDocumentCount();
          final uploadedCount = controller.nonEmptyDocumentCount;

          print("isComplete$uploadedCount");
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ PROGRESS SUMMARY
              Container(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: isComplete ? AppColors.darkGreen : Colors.red,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(
                      isComplete ? Icons.check_circle : Icons.pending,
                      color:
                          isComplete
                              ? Colors.white
                              : uploadedCount != pendingCount
                              ? AppColors.whiteColor
                              : AppColors.darkGreen,
                    ),
                    SizedBox(width: 8),
                    AppText(
                      text:
                          isComplete
                              ? "All documents uploaded ✓"
                              : "$uploadedCount/$pendingCount documents uploaded",
                      color: AppColors.whiteColor,
                    ),
                  ],
                ),
              ),
              commonVerticalSpace(0.02),

              // ✅ SMART BUTTON
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed:
                      controller.isLoading
                          ? null
                          : (isComplete
                              ? () => _handleContinue(context, controller)
                              : () {
                                controller.setUploadValue();
                              }),

                  child:
                      controller.isLoading
                          ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : Text(
                            isComplete
                                ? "Continue"
                                : "Upload ${pendingCount - uploadedCount} more",
                            style: Theme.of(
                              context,
                            ).elevatedButtonTheme.style?.textStyle?.resolve({}),
                          ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleContinue(
    BuildContext context,
    UploadDocumentController controller,
  ) {
    controller.setValueSocket();
  }

  Widget _buildErrorBorderContainer(
    BuildContext context,
    int index,
    UploadDocumentController controller,
    String cleanLabel,
  ) {
    print("___________");
    print(controller.uploadDocumentMap);
    // ✅ Get error state
    final hasError =
        controller.uploadDocumentMap[cleanLabel] == "" ? true : false;
    final isUploading = controller.uploadStatusMap[cleanLabel] == "uploading";

    return Container(
      clipBehavior: Clip.antiAlias,
      width: double.infinity,
      height: isUploading ? 130 : 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color:
            Theme.of(context).scaffoldBackgroundColor == AppColors.whiteColor
                ? Colors.grey[50]
                : Colors.grey[900],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            if (isUploading) return; // Disable during upload
            controller.setValueFile(index);
          },
          child: Stack(
            children: [
              // ✅ DOTTED BORDER
              DottedBorder(
                options: RectDottedBorderOptions(
                  dashPattern: const [6, 6],
                  strokeWidth: hasError ? 3.0 : 2.0,
                  color:
                      hasError
                          ? AppColors.redColor
                          : (Theme.of(context).scaffoldBackgroundColor ==
                                  AppColors.whiteColor
                              ? Color(0xff717171)
                              : Color(0xffB0B0B0)),
                ),
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ✅ DYNAMIC ICON
                        Icon(
                          hasError
                              ? Icons.error_outline_rounded
                              : (isUploading
                                  ? Icons.cloud_upload
                                  : Icons.cloud_upload_outlined),
                          size: 36,
                          color:
                              hasError
                                  ? AppColors.redColor
                                  : (isUploading
                                      ? AppColors.greenColor
                                      : Color(0xff717171)),
                        ),
                        SizedBox(height: 12),

                        // ✅ DYNAMIC MAIN TEXT
                        AppText(
                          text:
                              hasError
                                  ? "Upload failed"
                                  : (isUploading
                                      ? "Uploading..."
                                      : "Tap to upload file"),
                          textSize: 16.0,

                          fontWeight: FontWeight.w600,
                          color:
                              hasError
                                  ? AppColors.redColor
                                  : (isUploading ? AppColors.greenColor : null),
                        ),
                        SizedBox(height: 4),

                        // ✅ SUB TEXT
                        AppText(
                          text:
                              hasError
                                  ? "Tap to retry"
                                  : (isUploading
                                      ? "Please wait"
                                      : "PNG, JPG, PDF (Max 10MB)"),
                          textSize: 12.0,
                          color:
                              hasError
                                  ? AppColors.redColor.withOpacity(0.8)
                                  : Color(0xff999999),
                        ),

                        // ✅ UPLOAD PROGRESS
                        if (isUploading) ...[
                          SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: controller.uploadProgressMap[cleanLabel],
                            minHeight: 4,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.greenColor,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // ✅ TAP FEEDBACK DISABLED STATE
              if (isUploading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.1),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context, String  chatId, String label, UploadDocumentController controller, int index) {
    showFlexibleBottomSheet(
      minHeight: 0,
      initHeight: 0.9,
      maxHeight: 1,
      context: context,
      anchors: [0,  0.9, 1],
      isSafeArea: true,
      builder: (context, scrollController, bottomSheetOffset) {
        return ChangeNotifierProvider(
          create: (_) => SaveDocumentController(chatId,label),
          child: SavedDocumentPage(
            scrollController: scrollController,
            bottomSheetOffset: bottomSheetOffset,
          ),
        );
      },
    ).then((value)
        {
          if(value!=null)
            {
              print(value.toString());
              final docItem = UserRequestDocumentItem.fromJson(value as Map<String, dynamic>);
              controller.setSaveDocumentValue(docItem,label,index);
            }

        });
  }
}
