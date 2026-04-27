import '../AppUtils/app_export_file.dart';
import '../Model/reminder_response_model.dart';

class SetReminderProviderAPI {
  /// requested Call API
  Future<ApiResponse<ReminderResponseModel?>> getReminderProvider(
    Map map,
  ) async {
    try {

      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.addReminderAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<ReminderResponseModel>(
        success: true,
        data: ReminderResponseModel.fromJson(fetchData.data),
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

  /// requested Call API
  Future<ApiResponse<ReminderResponseModel?>> getReminderAPI(
    String chatId,
  ) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().get(

        ApiConstants.addReminderAPI,
          queryParameters: {
            'chat_id': chatId,                              // ✅ Auto URL-encoded
          }

      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<ReminderResponseModel>(
        success: true,
        data: ReminderResponseModel.fromJson(fetchData.data),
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

  /// Complete requested Call API
  Future<ApiResponse<Response?>> completeReminderAPI(
    String chatId,
  ) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.completeReminderAPI,
        data: {"chat_id": chatId},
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
    } finally {
      showLoadingClose();
    }
  }

  /// Delete Reminder API
  Future<ApiResponse<Response?>> deleteReminderAPI(
      String chatId,
      ) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().delete(
        ApiConstants.deleteReminderAPI,
        data: {"chat_id": chatId},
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
    } finally {
      showLoadingClose();
    }
  }
}
