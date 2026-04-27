import '../AppUtils/app_export_file.dart';
import '../Model/CallRequestModel/attendees_list_model.dart';
import '../Model/CallRequestModel/call_request_model.dart';

class RequestCallProviderAPI {
  /// requested Call API
  Future<ApiResponse<Response?>> createRequestedCall(Map map) async {
    try {

      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.callRequestsAPI,
        data: map,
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
  /// requested Call API
  Future<ApiResponse<CallRequestsResponseModel?>> getSchedularListAPI() async {
    try {


      Response response = await Api.createDio().get(
        ApiConstants.callRequestsAPI,

      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<CallRequestsResponseModel>(
        success: true,
        data: CallRequestsResponseModel.fromJson(fetchData.data),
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

///Attendees Call API
///attendeesAPI
  Future<ApiResponse<AttendeesListResponseModel?>> attendeeRequestedCall() async {
    try {


      Response response = await Api.createDio().get(
        ApiConstants.attendeesAPI,

      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      return ApiResponse<AttendeesListResponseModel>(
        success: true,
        data: AttendeesListResponseModel.fromJson(fetchData.data),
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

//Create Appointment
  Future<ApiResponse<Response?>> createAppointmentAPI(Map<String,dynamic> map) async {
    try {
printLog("createAppointmentAPI", map.toString());

      Response response = await Api.createDio().post(
        ApiConstants.createAppointmentRoute,
        data: map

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

}

