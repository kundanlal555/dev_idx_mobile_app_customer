import '../../Model/ChatModel/single_chat_profile_response_model.dart';
import '../AppUtils/app_export_file.dart';
import '../Model/ChatModel/chat_member_list_model.dart';
import '../Model/ChatModel/document_response_model.dart';
import '../Model/ChatModel/file_upload_group_model.dart';
import '../Model/ChatModel/message_response_model.dart';
import '../Model/ChatModel/start_model_response.dart';
import '../Model/call_history_response.dart';
import '../Model/forword_member_response.dart';
import '../Model/share_contact_response_model.dart';

class ChatProviderAPI {
  /// Chat List API
  Future<ApiResponse<ChatResponseModel?>> chatUserList(
    int pageNo,
    String searchType,
  ) async {
    try {
      Response response = await Api.createDio().get(
        "${ApiConstants.chatUserListAPI}?search=$searchType&page_no=$pageNo",
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<ChatResponseModel>(
        success: true,
        data: ChatResponseModel.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  /// get Chat ID Response Model
  Future<ApiResponse<StartChatModelResponse?>> getChatIdResponse(
    int revicerId,
  ) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.getChatStartId,
        data: {"to_user_id": revicerId},
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<StartChatModelResponse>(
        success: true,
        data: StartChatModelResponse.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {
      showLoadingClose();
    }
  }

  /// Conversation Response Model
  Future<ApiResponse<MessageResponseModel?>> messageList(
    String receiverId,
    int page,
    String type,
    String search,
    String documentType, {
    bool showFullScreenLoader = true,
  }) async {
    try {
      printLog("key", receiverId);

      Response response = await Api.createDio().get(
        "${ApiConstants.messageListAPI}"
        "?page_no=$page&rec_limit=100&chat_id=$receiverId&type=$type&searchkey=$search&document_label=$documentType",
      );

      Response fetchData = Api().processResponse(response);
      return ApiResponse<MessageResponseModel>(
        success: true,
        data: MessageResponseModel.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      if (e.response != null) {
        final fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<MessageResponseModel?>> messageSearchList(
    String revicerId,
    int page,
    String messageId,
  ) async {
    try {
      Response response = await Api.createDio().get(
        // rec_limit=250 to roughly match the chronological prefetch
        // (~30/page × 7 pages = 210). Keeps before/after redirect
        // history depth comparable so users don't feel the chat
        // shrunk after a reply jump.
        "${ApiConstants.messageListAPI}?rec_limit=250&page_no=$page&chat_id=$revicerId&message_id=$messageId",
      );
      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<MessageResponseModel>(
        success: true,
        data: MessageResponseModel.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  /// Document Response Model
  Future<ApiResponse<DocumentResponseModel?>> documentAPI(
    FormData map,
    bool value,
  ) async {
    try {
      value ? showLoadingDialog() : SizedBox();
      Response response = await Api.createDio().post(
        ApiConstants.fileUploadAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<DocumentResponseModel>(
        success: true,
        data: DocumentResponseModel.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {
      value ? showLoadingClose() : SizedBox();
    }
  }

  Future<ApiResponse<ChatMemberListModel?>> chatUser(
    int pageNo,
    String type,
    bool pagination,
    String searchType,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.chatMemberListAPI,
        queryParameters: {
          'type': type,
          'page_no': pageNo,
          'search': searchType, // ✅ Auto URL-encoded
        },
      );
      ;

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<ChatMemberListModel>(
        success: true,
        data: ChatMemberListModel.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<ForwardMemberResponse?>> chatList(
    int pageNo,
    bool pagination,
    String searchType,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.chatListAPI,
        queryParameters: {
          'page_no': pageNo,
          'search': searchType,
          'rec_limit': 20,
        },
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<ForwardMemberResponse>(
        success: true,
        data: ForwardMemberResponse.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {}
  }

  Future<ApiResponse<ChatMemberListModel?>> chatUserType(
    int pageNo,
    String type,
  ) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().get(
        ApiConstants.chatMemberListAPI,
        queryParameters: {'type': type, 'page_no': pageNo},
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<ChatMemberListModel>(
        success: true,
        data: ChatMemberListModel.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {
      showLoadingClose();
    }
  }

  /// fileUpload API

  Future<ApiResponse<FileUploadModel?>> fileUploadGroup(FormData map) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.fileUploadGroupAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<FileUploadModel>(
        success: true,
        data: FileUploadModel.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {
      showLoadingClose();
    }
  }

  ///   archived  API
  Future<ApiResponse<SingleChatProfileResponse?>> singleChatProfileAPI(
    String chatId,
    String otherUserId,
  ) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().get(
        ApiConstants.singleChatProfileAPI,
        queryParameters: {
          'chat_id': chatId,
          'other_user_id': otherUserId, // ✅ Auto URL-encoded
        },
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<SingleChatProfileResponse>(
        success: true,
        data: SingleChatProfileResponse.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    } finally {
      showLoadingClose();
    }
  }

  Future<ApiResponse<Response?>> timeStampChatAPI(String chatId) async {
    try {
      Response response = await Api.createDio().post(
        "${ApiConstants.timeStampAPI}?chat_id=$chatId",
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<Response>(
        success: true,
        data: null,
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    }
  }

  Future<ApiResponse<ContactModelResponse?>> shareContactAPI(
    int page,
    int pageSize,
    String searchType,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.shareContactAPI,
        queryParameters: {
          'page_no': page,
          'rec_limit': pageSize,
          'search': searchType, // ✅ Auto URL-encoded
        },
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<ContactModelResponse>(
        success: true,
        data: ContactModelResponse.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    }
  }

  Future<ApiResponse<Response?>> sendContactAPI(
    Map<String, dynamic> map,
  ) async {
    try {
      printLog("key", map.toString());
      Response response = await Api.createDio().post(
        ApiConstants.shareContactAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<Response>(
        success: true,
        data: null,
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    }
  }

  Future<ApiResponse<CallHistoryResponse?>> callHistoryAPI(int page

  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.callHistoryAPI,
        queryParameters: {
          "page_no":page,
          "rec_limit":20
        }

      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<CallHistoryResponse>(
        success: true,
        data: CallHistoryResponse.fromJson(fetchData.data),
        message: fetchData.data["message"],
      );
    } on DioException catch (e) {
      // Handle DioError
      if (e.response != null) {
        // DioErrorType.RESPONSE - The request was made and the server responded with a non-2xx status
        dynamic fetchData = Api().handleErrorResponse(e.response!);
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(fetchData),
          data: null,
        );
      } else {
        return ApiResponse(
          success: false,
          message: ExceptionHandlers().getExceptionString(e.type),
          data: null,
        );
      }
    }
  }
}
