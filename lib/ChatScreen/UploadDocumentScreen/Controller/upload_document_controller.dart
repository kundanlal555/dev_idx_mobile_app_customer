import 'dart:io';
import '../../../AppUtils/app_export_file.dart';
import '../../../Model/ChatModel/document_response_model.dart';
import '../../../Model/ChatModel/message_response_model.dart';
import '../../../RepositoryApi/chat_api_provider.dart';
import '../../../SocketService/socket_service.dart';
import '../../../helper/camera_helper.dart';
import 'package:path/path.dart' as p;

class UploadDocumentController extends ChangeNotifier
    implements CameraOnCompleteListener {
  List<UserRequestDocumentItem>? userRequestDocumentList;
  Map<String, double> uploadProgressMap = {};
  Map<String, String> uploadStatusMap = {};
  Map<String, dynamic> uploadDocumentMap = {};
  int documentRequested = -1;
  final ChatProviderAPI _myRepo = ChatProviderAPI();

  late CameraHelper cameraHelper = CameraHelper(this);
  int currentIndex = -1;
  File? imageFile;
  String imagePath = "", imageName = "", messageId = "";
  final int chatId;
  bool isLoading = false;

  UploadDocumentController({
    required this.userRequestDocumentList,
    required this.chatId,
    required this.messageId,
  }) {
    documentRequested = getPendingDocumentCount();
  }

  @override
  void onSuccessFile(dynamic file, String fileType) {
    imageFile = File(file.path);
    imagePath = imageFile!.path;
    imageName = fileType;
    uploadDocument();
    notifyListeners();
  }

  void setValueFile(int index) {
    if (!isLoading) {
      currentIndex = index;
      cameraHelper.openDocumentImagePicker(false);
    }
  }

  Future<void> uploadDocument() async {
    if (currentIndex < 0 || imageFile == null) return;

    isLoading = true;
    notifyListeners();

    final doc = userRequestDocumentList![currentIndex];
    final cleanLabel = doc.documentLabel.toString().trim().replaceAll(
      RegExp(r'[()]'),
      '',
    );

    // Start upload state
    uploadProgressMap[cleanLabel] = 0.0;
    uploadStatusMap[cleanLabel] = "uploading";
    notifyListeners();

    try {
      var imageMultiple = await MultipartFile.fromFile(
        imagePath,
        filename: p.basename(imagePath),
        contentType: getContentTypeByExtension(imagePath),
      );

      var formData = FormData.fromMap({
        "file": imageMultiple,
        "from": PrefUtils().getUserModel()!.profile!.id.toString(),
        "to": chatId.toString(),
      });

      uploadProgressMap[cleanLabel] = 0.3;
      notifyListeners();

      ApiResponse<DocumentResponseModel?> response = await _myRepo.documentAPI(
        formData,
        false,
      );

      uploadProgressMap[cleanLabel] = 0.8;
      notifyListeners();

      if (response.success == false) {
        uploadStatusMap[cleanLabel] = "failed";
        showValidationDialog(
          response.message ?? "Upload failed",
          onClick: () {
            uploadDocument();
          },
        );
      } else {
        // ✅ SUCCESS - store document
        uploadDocumentMap[cleanLabel] = {
          "name": response.data!.data[0],
          "id": doc.id,
        };
        uploadStatusMap[cleanLabel] = "success";
        uploadProgressMap[cleanLabel] = 1.0;

        notifyListeners();
      }
    } catch (e) {
      uploadStatusMap[cleanLabel] = "failed";
      debugPrint("Upload error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ✅ COUNT METHODS
  int getPendingDocumentCount() {
    return userRequestDocumentList
            ?.where(
              (doc) =>
                  doc.status.toLowerCase() != "completed" &&
                  doc.status.toLowerCase() != "accepted" &&
                  doc.status.toLowerCase() != "uploaded",
            )
            .length ??
        0;
  }

  int get nonEmptyDocumentCount {
    return uploadDocumentMap.values.where((value) {
      if (value == null || (value is String && value.isEmpty)) return false;
      if (value is! Map<String, dynamic>) return false;
      final data = value;
      return data["name"] != null &&
          data["name"].toString().isNotEmpty &&
          data["id"] != null;
    }).length;
  }

  bool get isUploadValid {
    final pendingCount = getPendingDocumentCount();
    final uploadedCount = nonEmptyDocumentCount;
    return pendingCount > 0 && uploadedCount >= pendingCount;
  }

  String? validateUploadComplete() {
    final pendingCount = getPendingDocumentCount();
    final uploadedCount = nonEmptyDocumentCount;
    if (pendingCount == 0) return "No documents required";
    if (uploadedCount < pendingCount) {
      return "${pendingCount - uploadedCount} more needed";
    }
    return null;
  }

  void clearUploadError(String cleanLabel) {
    uploadStatusMap.remove(cleanLabel);
    uploadProgressMap.remove(cleanLabel);
    notifyListeners();
  }

  void cancelUpload(String cleanLabel) {
    uploadProgressMap.remove(cleanLabel);
    uploadStatusMap.remove(cleanLabel);
    uploadDocumentMap.remove(cleanLabel);
    notifyListeners();
  }

  void setUploadValue() {
    for (var element in userRequestDocumentList!) {
      if (!uploadDocumentMap.containsKey(element.documentLabel)) {
        uploadDocumentMap[element.documentLabel] = "";
      }
    }
    notifyListeners();
  }

  void setValueSocket() {
    final List<Map<String, dynamic>> items = [];

    for (var element in uploadDocumentMap.values) {
      if (element is! Map<String, dynamic>) continue;

      dynamic idRaw = element["id"];
      dynamic nameRaw = element["name"];

      // Safe conversion only if values exist
      if (idRaw != null && nameRaw != null && nameRaw.toString().isNotEmpty) {
        print("ID: $idRaw (type: ${idRaw.runtimeType})"); // Debug

        items.add({"item_id": idRaw.toString(), "file_id": nameRaw.toString()});
      }
    }
    navigatorGlobalKey.currentState!.context
        .read<SocketService>()
        .sendUploadMultipleFileMessage(
          chatId: chatId.toString(),

          messageId: messageId.toString(),
          document: items,
        );

    Navigator.pop(navigatorGlobalKey.currentState!.context, uploadDocumentMap);
  }

  void setSaveDocumentValue(
    UserRequestDocumentItem docItem,
    String cleanLabel,
    int index,
  ) {
    final doc = userRequestDocumentList![index];
    // ✅ SUCCESS - store document
    uploadDocumentMap[cleanLabel] = {
      "name": docItem.userRequestDocumentItemFile?.fileId ?? "",
      "id": doc.id,
    };
    uploadStatusMap[cleanLabel] = "success";
    uploadProgressMap[cleanLabel] = 1.0;
    notifyListeners();
  }
}
