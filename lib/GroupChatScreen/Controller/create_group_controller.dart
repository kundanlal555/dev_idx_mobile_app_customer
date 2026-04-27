import 'dart:io';


import '../../AppUtils/app_export_file.dart';
import '../../Model/ChatModel/file_upload_group_model.dart';
import '../../RepositoryApi/chat_api_provider.dart';
import '../../SocketService/socket_service.dart';
import '../../helper/camera_helper.dart';

class CreateGroupController extends ChangeNotifier
    implements CameraOnCompleteListener {
  final _myRepo = ChatProviderAPI();
  List<ChatModel> selectMember = [];
  String imagePath = "", imageName = "";
  String countryCode = "", imageUrl = "";
  File? imageFile;
  SocketService? _socketService;
  bool isGroupNameFocused = false;
  final FocusNode groupNameFocusNode = FocusNode();

  Map<String, String> validationMap = {"groupName": "","memberList":""};

  TextEditingController groupNameController = TextEditingController();


  ///_____________________Initialize Camera____________________///
  late CameraHelper cameraHelper = CameraHelper(this);
String error="";
  bool get isFormValid {
    _validateField("groupName");
    _validateField("memberList");
    return validationMap.values.every((error) => error.isEmpty) &&
        groupNameController.text.isNotEmpty &&
        selectMember.isNotEmpty;
  }

  Future<void> uploadFile() async {
    ApiResponse<FileUploadModel?> response = await _myRepo.fileUploadGroup(
      FormData.fromMap({
        "file": await MultipartFile.fromFile(
          imagePath,
          filename: imageName,
          contentType: MediaType(
            "image",
            imagePath.substring(imagePath.lastIndexOf(".") + 1),
          ),
        ),
      }),
    );
    if (response.success == false) {
      showValidationDialog(response.message);
    } else {
      var chatUserModel = response.data!.data;

      // _socketService =
      //     navigatorGlobalKey.currentState!.context.read<SocketService>();
      //
    }

    notifyListeners();
  }

  void setMemberListValue(List<ChatModel> value) {
    selectMember.clear();
    selectMember.addAll(value);
    notifyListeners();
  }

  void setDeleteValue(int index) {
    selectMember.removeAt(index);
    notifyListeners();
  }

  @override
  void onSuccessFile(file, String fileType) {
    File files = File(file.path);
    imageFile = files;
    // TODO: implement onSuccessFile
    imagePath = files.path;

    imageName = fileType;
    uploadFile();
    notifyListeners();
    // TODO: implement onSuccessFile
  }

  void closeButton() {
    List<String> memberId =
        selectMember.map((element) => element.id.toString()).toList();

    Navigator.pop(navigatorGlobalKey.currentState!.context, {
      "groupName": groupNameController.text, "memberList": memberId,
    });
  }

  void _validateField(String field) {
    switch (field) {
      case "groupName":
        validationMap["groupName"] =
        groupNameController.text.isEmpty
            ? "Enter valid group Name"
            :  "";
        error="Enter valid group Name";
        break;

      case "memberList":
        validationMap["memberList"] =
        selectMember.isEmpty ? "Please select member" : "";
        error="Please select member";
        break;
    }

    notifyListeners();
  }
}
