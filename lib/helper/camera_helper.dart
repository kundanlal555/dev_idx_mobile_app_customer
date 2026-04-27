import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../AppUtils/app_export_file.dart';

abstract class CameraOnCompleteListener {
  void onSuccessFile(var file, String fileType);
}

class CameraHelper {
  final picker = ImagePicker();
  BuildContext context = navigatorGlobalKey.currentState!.context;

  late CameraOnCompleteListener callback;

  CameraHelper(this.callback);

  //for picking image from camera and gallery
  void openImagePicker() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TweenAnimationBuilder(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
          tween: Tween<double>(begin: 0, end: 1),
          builder: (BuildContext context, double value, Widget? child) {
            return Transform.scale(
              scale: value,
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).requestFocus(FocusScopeNode());
                },
                child: AlertDialog(
                  content: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppText(
                              text: "Choose Image",
                              textAlign: TextAlign.center,
                              fontWeight: FontWeight.w800,
                            ),
                            SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.035,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 40,
                                        ),
                                        AppText(
                                          text: "Camera",
                                          textSize: 16.0,
                                          fontWeight: FontWeight.w500,
                                          lineHeight: 1.5,
                                        ),
                                      ],
                                    ),
                                    onTap: () async {
                                      if (await isCameraEnabled()) {
                                        // ignore: use_build_context_synchronously
                                        Navigator.pop(context);
                                        getImage(ImageSource.camera);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: GestureDetector(
                                    child: Column(
                                      children: [
                                        const Icon(Icons.image, size: 40),
                                        AppText(
                                          text: "Gallery",
                                          textSize: 16.0,
                                          fontWeight: FontWeight.w500,
                                          lineHeight: 1.5,
                                        ),
                                      ],
                                    ),
                                    onTap: () async {
                                      Navigator.pop(context);
                                      getImage(ImageSource.gallery);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Positioned(
                      //     right: 5,
                      //     top: 5,
                      //     child: GestureDetector(
                      //         onTap:() {
                      //           Navigator.pop(context);
                      //         },
                      //         child: Image.asset(Assets.assetsCroos,width: 20,height: 20,color: Colors.black,))),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void openImageGallery() {
    getFileImage(ImageSource.gallery);
  }

  void openChatGallery() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TweenAnimationBuilder(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
          tween: Tween<double>(begin: 0, end: 1),
          builder: (BuildContext context, double value, Widget? child) {
            return Transform.scale(
              scale: value,
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).requestFocus(FocusScopeNode());
                },
                child: AlertDialog(
                  content: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppText(
                              text: "Choose Image",
                              textAlign: TextAlign.center,
                              fontWeight: FontWeight.w800,
                            ),
                            SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.035,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 40,
                                        ),
                                        AppText(
                                          text: "Camera",
                                          textSize: 16.0,
                                          fontWeight: FontWeight.w500,
                                          lineHeight: 1.5,
                                        ),
                                      ],
                                    ),
                                    onTap: () async {
                                      if (await isCameraEnabled()) {
                                        // ignore: use_build_context_synchronously
                                        Navigator.pop(context);
                                        getImage(ImageSource.camera);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: GestureDetector(
                                    child: Column(
                                      children: [
                                        const Icon(Icons.upload_file, size: 40),
                                        AppText(
                                          text: "Gallery",
                                          textSize: 16.0,
                                          fontWeight: FontWeight.w500,
                                          lineHeight: 1.5,
                                        ),
                                      ],
                                    ),
                                    onTap: () async {
                                      Navigator.pop(context);
                                      openImageGallery();
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Positioned(
                      //     right: 5,
                      //     top: 5,
                      //     child: GestureDetector(
                      //         onTap:() {
                      //           Navigator.pop(context);
                      //         },
                      //         child: Image.asset(Assets.assetsCroos,width: 20,height: 20,color: Colors.black,))),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void openImageCamera() {
    getImage(ImageSource.camera);
  }

  Future<bool> isCameraEnabled() async {
    return true;
    // var status = await Permission.camera.request();
    // print("status: " + status.toString());
    // if (status == PermissionStatus.permanentlyDenied) {
    //   Utils.showSnackBar(
    //       "Camera permission permanently denied, we are redirecting to you setting screen to enable permission");
    //   Future.delayed(const Duration(seconds: 4), () {
    //     openAppSettings();
    //   });
    //   return false;
    // } else if (status == PermissionStatus.granted) {
    //   return true;
    // } else {
    //   return false;
    // }
  }

  Future getImage(ImageSource imageSource) async {
    XFile? imageFile = await picker.pickImage(source: imageSource);
    if (imageFile != null) {
      final file = File(imageFile.path);
      if (!_checkFileSize(file)) return;
      callback.onSuccessFile(imageFile, "image");
    } else {
      printLog('No image selected.', "image");
    }
  }

  Future<void> getFileImage(ImageSource imageSource) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.media, // Images + videos only
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        // ✅ Convert PlatformFile to File
        File file = File(result.files.single.path!);
        if (!_checkFileSize(file)) return;
        // ✅ Auto-detect image/video (reuse your helper)
        final isVideo = _isVideoFile(file.path);
        callback.onSuccessFile(file, isVideo ? "video" : "image");

        debugPrint('✅ Selected: ${isVideo ? "Video" : "Image"} - ${file.path}');
      } else {
        debugPrint('No media selected');
      }
    } catch (e) {
      debugPrint('Media picker error: $e');
    }
  }

  // ✅ Helper: Detect video/image
  bool _isVideoFile(String path) {
    final videoExtensions = ['.mp4'];
    final lowerPath = path.toLowerCase();
    return videoExtensions.any(lowerPath.endsWith);
  }

  //for picking image from camera and gallery
  void openDocumentImagePicker(bool anyExtension) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TweenAnimationBuilder(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
          tween: Tween<double>(begin: 0, end: 1),
          builder: (BuildContext context, double value, Widget? child) {
            return Transform.scale(
              scale: value,
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).requestFocus(FocusScopeNode());
                },
                child: AlertDialog(
                  content: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const AppText(
                              text: "Choose File",
                              fontWeight: FontWeight.w600,
                              textSize: 20.0,
                            ),

                            SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.035,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 40,
                                        ),
                                        AppText(
                                          text: "Camera",
                                          textSize: 16.0,
                                          fontWeight: FontWeight.w500,
                                          lineHeight: 1.5,
                                        ),
                                      ],
                                    ),
                                    onTap: () async {
                                      if (await isCameraEnabled()) {
                                        // ignore: use_build_context_synchronously
                                        Navigator.pop(context);
                                        getImage(ImageSource.camera);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: GestureDetector(
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.upload_file_outlined,
                                          size: 40,
                                        ),
                                        AppText(
                                          text: "File",
                                          textSize: 16.0,
                                          fontWeight: FontWeight.w500,
                                          lineHeight: 1.5,
                                        ),
                                      ],
                                    ),
                                    onTap: () async {
                                      Navigator.pop(context);
                                      openAttachmentDialog(anyExtension);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Positioned(
                      //     right: 5,
                      //     top: 5,
                      //     child: GestureDetector(
                      //         onTap:() {
                      //           Navigator.pop(context);
                      //         },
                      //         child: Image.asset(Assets.assetsCroos,width: 20,height: 20,color: Colors.black,))),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void openAttachmentDialog(bool anyExtension) async {
    printLog("anyExtension",anyExtension.toString() );
    if (await isStorageEnabled()) {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: anyExtension ? FileType.any :  FileType.custom,
        allowedExtensions:anyExtension?null: ['pdf', "jpg", "jpeg", "png", 'pdf'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        if (!_checkFileSize(file)) return;
        debugPrint(file.path);
        callback.onSuccessFile(file, "document");
      } else {
        // User canceled the picker
      }
    }
  }

  void openAttachmentPicDialog() async {
    if (await isStorageEnabled()) {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ["jpg", "jpeg", "png"],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        if (!_checkFileSize(file)) return;
        debugPrint(file.path);
        callback.onSuccessFile(file, "document");
      } else {
        // User canceled the picker
      }
    }
  }

  Future<void> pickImageFromGallery() async {
    List<XFile>? image = (await picker.pickMultiImage(
      imageQuality: 50,
      maxWidth: 400,
      maxHeight: 400,
    ));

    if (image.isNotEmpty) {
      List<File> files = image.map((xfile) => File(xfile.path)).toList();
      for (final file in files) {
        if (!_checkFileSize(file)) return;
      }
      callback.onSuccessFile(files, "image");
    } else {
      printLog("❌", "Initial link error:");
    }
  }

  Future<bool> isStorageEnabled() async {
    return true;
    // var status;
    // if (Platform.isAndroid) {
    //   status = await Permission.storage.request();
    // } else {
    //   status = await Permission.photos.request();
    // }
    // print("status: " + status.toString());
    // if (Platform.isAndroid) {
    //   if (status == PermissionStatus.permanentlyDenied) {
    //     Utils.showSnackBar(
    //         "Storage permission permanently denied, we are redirecting to you setting screen to enable permission");
    //     Future.delayed(const Duration(seconds: 4), () {
    //       openAppSettings();
    //     });
    //     return false;
    //   } else if (status == PermissionStatus.granted)
    //     return true;
    //   else
    //     return false;
    // } else {
    //   if (status == PermissionStatus.permanentlyDenied) {
    //     Utils.showSnackBar(
    //         "Photos permission permanently denied, we are redirecting to you setting screen to enable permission");
    //     Future.delayed(const Duration(seconds: 4), () {
    //       openAppSettings();
    //     });
    //     return false;
    //   } else if (status == PermissionStatus.granted ||
    //       status == PermissionStatus.limited)
    //     return true;
    //   else
    //     return false;
    // }
  }

  static const int _maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB

  bool _checkFileSize(File file) {
    if (file.lengthSync() > _maxFileSizeBytes) {
      getFailedMessage("Please upload files no larger than 5 MB each.");
      return false;
    }
    return true;
  }
}
