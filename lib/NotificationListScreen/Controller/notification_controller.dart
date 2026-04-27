import '../../AppUtils/app_export_file.dart';

import '../../Model/ChatModel/single_chat_profile_response_model.dart';
import '../../Model/NotificationModel/notification_response_model.dart';
import '../../RepositoryApi/chat_api_provider.dart';

class NotificationListController extends ChangeNotifier {
  final _myRepo = AuthProviderAPI();
  List<NotificationListModel> notificationList = [];
  bool _loading = false;



  bool get loading => _loading;
  bool _hasMore = false;
  bool get hasMore => _hasMore;
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  ScrollController scrollController = ScrollController();
  int _page = 1;

  NotificationListController() {
    final chatMessageController = navigatorGlobalKey.currentContext!.read<ChatMessageController>();
    chatMessageController.searchControllerText.text="";
    getNotificationList(refresh: false);
    _setupScrollListener();
  }

  ///_____________________Call Requested  Api____________________///
  Future<void> getNotificationList({required bool refresh}) async {
    if (refresh) {
      _page = 1;
      notificationList.clear();
      _loading = true;
      _hasMore = false;

    }

    if (!_hasMore && !refresh) {
      _loading = true;
    }
    notifyListeners();
    ApiResponse<NotificationListResponseModel?> response = await _myRepo
        .notificationListAPI(_page);

    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () {
          getNotificationList(refresh: true);
        },
      );
    } else {
      final actualPageSize = response.data?.meta.total ?? 20;

      final newItems = response.data?.data ?? [];

      notificationList.addAll(newItems); // Only ONCE!

      if (notificationList.length < actualPageSize) {
        _hasMore = true;
      } else {
        _hasMore = false;
      }

      if (_hasMore) _page++;
    }
    notificationCount = 0;
    _isLoadingMore = false;
    _loading = false;
    notifyListeners();
  }

  ///_____________________Read Notification  Api____________________///
  Future<void> notificationRead() async {
    ApiResponse<Response?> response = await _myRepo.notificationReadAPI(0);

    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () {
          notificationRead();
        },
      );
    } else {
      for (var element in notificationList) {
        element.isRead = true;
        notificationCount = 0;
      }
    }

    _loading = false;
    notifyListeners();
  }

  ///_____________________Read Notification  Api____________________///
  Future<void> notificationIndividualRead(int index) async {
    ApiResponse<Response?> response = await _myRepo.notificationReadAPI(
      notificationList[index].id,
    );

    if (response.success == false) {
      showValidationDialog(
        response.message,
        onClick: () {
          notificationRead();
        },
      );
    } else {
      notificationList[index].isRead = true;
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> openNavigator(
    NotificationListModel notificationList,
    int userId,
  ) async {
    printLog("key",           notificationList.dataJson.chatId.toString(),);
    ApiResponse<SingleChatProfileResponse?> response = await ChatProviderAPI()
        .singleChatProfileAPI(
          notificationList.dataJson.chatId.toString(),
          notificationList.dataJson.groupName != null
              ? ""
              : notificationList.dataJson.senderId.toString() ?? "0",
        );
    if (response.success == true) {
      openPage(
        response.data,
        response.data!.groupDetails != null ? true : false,
        notificationList,
      );
    }
  }

  void openPage(
    SingleChatProfileResponse? data,
    bool isGroup,
    NotificationListModel notificationList,
  ) {
    if (notificationList.templateCode.toString() == "CHAT_MESSAGE"||notificationList.templateCode.toString() =="MISSED_CALL") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.data!.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notificationList.templateCode.toString() ==
        "REQUEST_DOCUMENT_FILE_UPLOAD") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments: {
          "chatModel": ChatModel(
            id: data?.data?.id ?? 0,

            firstName: data?.data?.firstName,
            lastName: data?.data?.lastName,
            email: "",
            phone: "",
            countryCode: "",
            deviceName: "",
            deviceType: "",
            deviceToken: "",
            address: "",

            imageFile: ImageFile(
              id: data?.data?.imageFile?.id ?? 0,
              fileName: data?.data?.imageFile?.fileName ?? "",
              fileUrl: data?.data?.imageFile?.fileUrl ?? "",
            ),
          ),
          "chatId": notificationList.dataJson.chatId,
          "chatGroupId": null,
          "isOnline": "offline",
          "groupImage": data!.data?.imageFile?.fileUrl ?? "",

          "isGroup": false,
        },
      );
    } else if (notificationList.templateCode.toString() ==
        "REQUEST_DOCUMENT_APPROVED") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notificationList.templateCode.toString() ==
        "REQUEST_DOCUMENT_REJECTED") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notificationList.templateCode.toString() ==
        "CHAT_MESSAGE_FORWARDED") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notificationList.templateCode.toString() ==
        "CHAT_MESSAGE_REACTION") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notificationList.templateCode.toString() ==
            "GROUP_MEMBER_ADDED" ||
        notificationList.templateCode.toString() == "GROUP_CREATED" ||
        notificationList.templateCode.toString() == "GROUP_UPDATED") {
      Navigator.pushNamed(
        navigatorGlobalKey.currentState!.context,
        conversationRoute,
        arguments:
            isGroup
                ? {
                  "chatModel": ChatModel(
                    id: data!.groupDetails?.id ?? 0,

                    firstName: data.groupDetails?.name ?? "",
                    lastName: "",
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: 0,
                      fileName: "",
                      fileUrl: data.groupDetails?.groupIconFile ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": data.groupDetails?.id ?? 0,
                  "isOnline": "offline",
                  "groupImage": data.groupDetails?.groupIconFile ?? "",

                  "isGroup": isGroup,
                }
                : {
                  "chatModel": ChatModel(
                    id: data?.data?.id ?? 0,

                    firstName: data?.data?.firstName,
                    lastName: data?.data?.lastName,
                    email: "",
                    phone: "",
                    countryCode: "",
                    deviceName: "",
                    deviceType: "",
                    deviceToken: "",
                    address: "",

                    imageFile: ImageFile(
                      id: data?.data?.imageFile?.id ?? 0,
                      fileName: data?.data?.imageFile?.fileName ?? "",
                      fileUrl: data?.data?.imageFile?.fileUrl ?? "",
                    ),
                  ),
                  "chatId": notificationList.dataJson.chatId,
                  "chatGroupId": null,
                  "isOnline": "offline",
                  "groupImage": data!.data?.imageFile?.fileUrl ?? "",

                  "isGroup": isGroup,
                },
      );
    } else if (notificationList.templateCode.toString() ==
        "GROUP_MEMBER_REMOVED") {
      Navigator.pushNamedAndRemoveUntil(
        navigatorGlobalKey.currentState!.context,
        arguments: {"selectTable": "Chat"},
        HomeRoute,
        (Route<dynamic> route) => false,
      );
    }
    // else if (notificationList.templateCode.toString() ==
    //     "CHAT_REMINDER_UPCOMING") {
    //   Navigator.pushNamed(
    //     navigatorGlobalKey.currentState!.context,
    //     reminderRoutePage,
    //     arguments: {"chatId": notificationList.dataJson.chatId.toString(), "edit": true},
    //   );
    // } else if (notificationList.templateCode.toString() ==
    //     "CHAT_REMINDER_TRIGGERED") {
    //   Navigator.pushNamed(
    //     navigatorGlobalKey.currentState!.context,
    //     reminderRoutePage,
    //     arguments: {"chatId": notificationList.dataJson.chatId.toString(), "edit": true},
    //   );
    // }
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      // Add position check to prevent spam at exact end
      if (!scrollController.hasClients) return;

      final maxExtent = scrollController.position.maxScrollExtent;
      final current = scrollController.position.pixels;

      if (current >= maxExtent * 0.9 && _hasMore && !_isLoadingMore) {
        loadMore();
      }
    });
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    await getNotificationList(refresh: false);
  }

  void refresh() => getNotificationList(refresh: true);
  // {
  //   notificationList.templateCode.toString());
  //   if (notificationList.templateCode == "CHAT_MESSAGE") {
  //     Navigator.pushNamed(
  //       navigatorGlobalKey.currentState!.context,
  //       conversationRoute,
  //       arguments:
  //       notificationList.dataJson.isGroup!
  //           ? {
  //         "chatModel": ChatModel(
  //           id: notificationList.dataJson.groupId ?? 0,
  //
  //           firstName: notificationList.dataJson.groupName ?? "",
  //           lastName: "",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: "",
  //             fileUrl: "",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": notificationList.dataJson.groupId ?? "",
  //         "isOnline": "offline",
  //         "groupImage": "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       }
  //           : {
  //         "chatModel": ChatModel(
  //       id:     int.parse(notificationList.dataJson.senderId ??"0"),
  //
  //           firstName: notificationList.sender!.firstName??"",
  //           lastName: notificationList.sender!.lastName??"",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: notificationList.sender!.imageFiles?.fileName??"",
  //             fileUrl: notificationList.sender!.imageFiles?.fileUrl??"",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": null,
  //         "isOnline": "offline",
  //         "groupImage":  "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       },
  //     );
  //   } else if (notificationList.templateCode == "REQUEST_DOCUMENT_FILE_UPLOAD") {
  //     Navigator.pushNamed(
  //       navigatorGlobalKey.currentState!.context,
  //       conversationRoute,
  //       arguments:
  //       notificationList.dataJson.isGroup!
  //           ? {
  //         "chatModel": ChatModel(
  //           id: notificationList.dataJson.groupId ?? 0,
  //
  //           firstName: notificationList.dataJson.groupName ?? "",
  //           lastName: "",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: "",
  //             fileUrl: "",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": notificationList.dataJson.groupId ?? "",
  //         "isOnline": "offline",
  //         "groupImage": "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       }
  //           : {
  //         "chatModel": ChatModel(
  //           id:     int.parse(notificationList.dataJson.senderId ??"0"),
  //
  //           firstName: notificationList.sender!.firstName??"",
  //           lastName: notificationList.sender!.lastName??"",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: notificationList.sender!.imageFiles?.fileName??"",
  //             fileUrl: notificationList.sender!.imageFiles?.fileUrl??"",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": null,
  //         "isOnline": "offline",
  //         "groupImage":  "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       },
  //     );
  //   } else if (notificationList.templateCode  == "REQUEST_DOCUMENT_APPROVED") {
  //     Navigator.pushNamed(
  //       navigatorGlobalKey.currentState!.context,
  //       conversationRoute,
  //       arguments:
  //       notificationList.dataJson.isGroup!
  //           ? {
  //         "chatModel": ChatModel(
  //           id: notificationList.dataJson.groupId ?? 0,
  //
  //           firstName: notificationList.dataJson.groupName ?? "",
  //           lastName: "",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: "",
  //             fileUrl: "",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": notificationList.dataJson.groupId ?? "",
  //         "isOnline": "offline",
  //         "groupImage": "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       }
  //           : {
  //         "chatModel": ChatModel(
  //           id:     int.parse(notificationList.dataJson.senderId ??"0"),
  //
  //           firstName: notificationList.sender!.firstName??"",
  //           lastName: notificationList.sender!.lastName??"",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: notificationList.sender!.imageFiles?.fileName??"",
  //             fileUrl: notificationList.sender!.imageFiles?.fileUrl??"",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": null,
  //         "isOnline": "offline",
  //         "groupImage":  "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       },
  //     );
  //   } else if (notificationList.templateCode == "REQUEST_DOCUMENT_REJECTED") {
  //     Navigator.pushNamed(
  //       navigatorGlobalKey.currentState!.context,
  //       conversationRoute,
  //       arguments:
  //       notificationList.dataJson.isGroup!
  //           ? {
  //         "chatModel": ChatModel(
  //           id: notificationList.dataJson.groupId ?? 0,
  //
  //           firstName: notificationList.dataJson.groupName ?? "",
  //           lastName: "",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: "",
  //             fileUrl: "",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": notificationList.dataJson.groupId ?? "",
  //         "isOnline": "offline",
  //         "groupImage": "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       }
  //           : {
  //         "chatModel": ChatModel(
  //           id:     int.parse(notificationList.dataJson.senderId ??"0"),
  //
  //           firstName: notificationList.sender!.firstName??"",
  //           lastName: notificationList.sender!.lastName??"",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: notificationList.sender!.imageFiles?.fileName??"",
  //             fileUrl: notificationList.sender!.imageFiles?.fileUrl??"",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": null,
  //         "isOnline": "offline",
  //         "groupImage":  "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       },
  //     );
  //   } else if (notificationList.templateCode == "CHAT_MESSAGE_FORWARDED") {
  //     Navigator.pushNamed(
  //       navigatorGlobalKey.currentState!.context,
  //       conversationRoute,
  //       arguments:
  //       notificationList.dataJson.isGroup!
  //           ? {
  //         "chatModel": ChatModel(
  //           id: notificationList.dataJson.groupId ?? 0,
  //
  //           firstName: notificationList.dataJson.groupName ?? "",
  //           lastName: "",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: "",
  //             fileUrl: "",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": notificationList.dataJson.groupId ?? "",
  //         "isOnline": "offline",
  //         "groupImage": "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       }
  //           : {
  //         "chatModel": ChatModel(
  //           id:     int.parse(notificationList.dataJson.senderId ??"0"),
  //
  //           firstName: notificationList.sender!.firstName??"",
  //           lastName: notificationList.sender!.lastName??"",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: notificationList.sender!.imageFiles?.fileName??"",
  //             fileUrl: notificationList.sender!.imageFiles?.fileUrl??"",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": null,
  //         "isOnline": "offline",
  //         "groupImage":  "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       },
  //     );
  //   } else if (notificationList.templateCode== "CHAT_MESSAGE_REACTION") {
  //     Navigator.pushNamed(
  //       navigatorGlobalKey.currentState!.context,
  //       conversationRoute,
  //       arguments:
  //       notificationList.dataJson.isGroup!
  //           ? {
  //         "chatModel": ChatModel(
  //           id: notificationList.dataJson.groupId ?? 0,
  //
  //           firstName: notificationList.dataJson.groupName ?? "",
  //           lastName: "",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: "",
  //             fileUrl: "",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": notificationList.dataJson.groupId ?? "",
  //         "isOnline": "offline",
  //         "groupImage": "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       }
  //           : {
  //         "chatModel": ChatModel(
  //           id:     int.parse(notificationList.dataJson.senderId ??"0"),
  //
  //           firstName: notificationList.sender!.firstName??"",
  //           lastName: notificationList.sender!.lastName??"",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: notificationList.sender!.imageFiles?.fileName??"",
  //             fileUrl: notificationList.sender!.imageFiles?.fileUrl??"",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": null,
  //         "isOnline": "offline",
  //         "groupImage":  "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       },
  //     );
  //   } else if (notificationList.templateCode == "GROUP_MEMBER_ADDED"||notificationList.templateCode =="GROUP_MEMBER_JOINED") {
  //     Navigator.pushNamed(
  //       navigatorGlobalKey.currentState!.context,
  //       conversationRoute,
  //       arguments:
  //       notificationList.dataJson.groupName!=""
  //           ? {
  //         "chatModel": ChatModel(
  //           id: int.parse(notificationList.dataJson.senderId??"0"),
  //
  //           firstName: notificationList.dataJson.groupName ?? "",
  //           lastName: "",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: "",
  //             fileUrl: "",
  //           ),
  //         ),
  //         "chatId": notificationList.dataJson.groupId ?? "",
  //         "chatGroupId": notificationList.dataJson.groupId ?? "",
  //         "isOnline": "offline",
  //         "groupImage": "",
  //
  //         "isGroup": true,
  //       }
  //           : {
  //         "chatModel": ChatModel(
  //           id:     int.parse(notificationList.dataJson.senderId ??"0"),
  //
  //           firstName: notificationList.sender!.firstName??"",
  //           lastName: notificationList.sender!.lastName??"",
  //           email: "",
  //           phone: "",
  //           countryCode: "",
  //           deviceName: "",
  //           deviceType: "",
  //           deviceToken: "",
  //           address: "",
  //
  //           imageFile: ImageFile(
  //             id: 0,
  //             fileName: notificationList.sender!.imageFiles?.fileName??"",
  //             fileUrl: notificationList.sender!.imageFiles?.fileUrl??"",
  //           ),
  //         ),
  //         "chatId": int.parse(notificationList.dataJson.chatId.toString()),
  //         "chatGroupId": null,
  //         "isOnline": "offline",
  //         "groupImage":  "",
  //
  //         "isGroup": notificationList.dataJson.isGroup,
  //       },
  //     );
  //   } else if (notificationList.templateCode == "GROUP_MEMBER_REMOVED" ||notificationList.templateCode =="GROUP_MEMBER_LEFT") {
  //     Navigator.pushNamedAndRemoveUntil(
  //       navigatorGlobalKey.currentState!.context,
  //       arguments: {"selectTable": "Chat"},
  //       HomeRoute,
  //           (Route<dynamic> route) => false,
  //     );
  //   } else if (notificationList.templateCode == "CHAT_REMINDER_UPCOMING") {
  //     Navigator.pushNamedAndRemoveUntil(
  //       navigatorGlobalKey.currentState!.context,
  //       arguments: {"selectTable": "Chat"},
  //       HomeRoute,
  //           (Route<dynamic> route) => false,
  //     );
  //   } else if (notificationList.templateCode  == "CHAT_REMINDER_TRIGGERED") {
  //     Navigator.pushNamedAndRemoveUntil(
  //       navigatorGlobalKey.currentState!.context,
  //       arguments: {"selectTable": "Chat"},
  //       HomeRoute,
  //           (Route<dynamic> route) => false,
  //     );
  //   }
  // }
  ///_____________________Read Notification  Api____________________///
}
