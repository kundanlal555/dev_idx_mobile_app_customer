import 'dart:ffi';

import 'package:idx_client_app/Model/NotificationModel/notification_response_model.dart';
import 'package:idx_client_app/Model/notification_enable_response.dart';
import 'package:idx_client_app/Model/referral_code_response.dart';
import 'package:idx_client_app/Model/reset_password_model.dart';

import '../AppUtils/app_export_file.dart';
import '../Model/AuthModel/switch_auth_model.dart';
import '../Model/NotificationModel/notification_count_model.dart';
import '../Model/account_switch_model_response.dart';
import '../Model/decode_link_response_model.dart';
import '../Model/gernerate_link_model.dart';

class AuthProviderAPI {
  /// Login APi
  Future<ApiResponse<dynamic>> logIn(Map map) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.loginApi,
        data: map,
      );
      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());
      if (response.statusCode == 206) {
        return ApiResponse<AccountSwitchModelResponse>(
          success: true, // 206 is "email exists" - not full success
          data: AccountSwitchModelResponse.fromJson(fetchData.data),
          message: fetchData.data["message"] ?? "Email already exists",
        );
      } else {
        return ApiResponse<LoginResponse>(
          success: true,
          data: LoginResponse.fromJson(fetchData.data),
          message: fetchData.data["message"] ?? "Login successful",
        );
      }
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

  Future<ApiResponse<dynamic>> logSocialIn(Map map) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.socialLoginAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("key", response.toString());

      if (response.statusCode == 206) {
        return ApiResponse<AccountSwitchModelResponse>(
          success: true, // 206 is "email exists" - not full success
          data: AccountSwitchModelResponse.fromJson(fetchData.data),
          message: fetchData.data["message"] ?? "Email already exists",
        );
      } else {
        return ApiResponse<LoginResponse>(
          success: true,
          data: LoginResponse.fromJson(fetchData.data),
          message: fetchData.data["message"] ?? "Login successful",
        );
      }
      // if (response.statusCode == 206) {
      //   return ApiResponse<AccountSwitchModelResponse>(
      //     success: true, // 206 is "email exists" - not full success
      //     data: AccountSwitchModelResponse.fromJson(fetchData.data),
      //     message: fetchData.data["message"] ?? "Email already exists",
      //   );
      // } else {
      //   return ApiResponse<LoginResponse>(
      //     success: true,
      //     data: LoginResponse.fromJson(fetchData.data),
      //     message: fetchData.data["message"] ?? "Login successful",
      //   );
      // }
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

  Future<ApiResponse<Response?>> logSocialAppleIn(
    Map<String, dynamic> map,
  ) async {
    try {
      showLoadingDialog();

      final response = await Api.createDio().post(
        "apple/callback", // Your IDX endpoint
        data: map,
      );

      final fetchData = Api().processResponse(response);
      printLog("key", response.toString());

      return ApiResponse<Response>(
        success: true,
        data: null,
        message: fetchData.data["message"],
      );
    } on DioException catch (dioError) {
      // More specific name
      dynamic fetchData;
      if (dioError.response != null) {
        fetchData = Api().handleErrorResponse(dioError.response!);
      } else {
        fetchData = dioError.type;
      }

      return ApiResponse(
        success: false,
        message: ExceptionHandlers().getExceptionString(fetchData),
        data: null,
      );
    } finally {
      showLoadingClose();
    }
  }

  /// Change Password

  Future<ApiResponse<Response?>> changePasswordAPI(Map map) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.changePasswordAPI,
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
    } finally {
      showLoadingClose();
    }
  }

  /// LogOut

  Future<ApiResponse<Response?>> logoutAPI() async {
    try {
      final deviceId = await getDeviceId();
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.logoutApi,
        data: {"x-device-id": deviceId},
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
    } finally {
      showLoadingClose();
    }
  }

  /// Sign API
  Future<ApiResponse<LoginResponse?>> signUpAPI(Map map) async {
    showLoadingDialog();
    printLog("SignUP", map.toString());
    try {
      Response response = await Api.createDio().post(
        ApiConstants.signApi,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("Response", fetchData.toString());
      return ApiResponse<LoginResponse>(
        success: true,
        data: LoginResponse.fromJson(fetchData.data),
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

  /// Generate OTP
  Future<ApiResponse<Response?>> generateOTPAPI(Map map) async {
    try {
      showLoadingDialog();
      printLog("map", map.toString());
      Response response = await Api.createDio().post(
        ApiConstants.generateOtpAPI,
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
    } finally {
      showLoadingClose();
    }
  }

  Future<ApiResponse<dynamic>> generateForgotOTPAPI(Map map) async {
    try {
      showLoadingDialog();
      printLog("map", map.toString());
      Response response = await Api.createDio().post(
        ApiConstants.generateOtpAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      if (response.statusCode == 206) {
        return ApiResponse<AccountSwitchModelResponse>(
          success: true, // 206 is "email exists" - not full success
          data: AccountSwitchModelResponse.fromJson(fetchData.data),
          message: fetchData.data["message"] ?? "Email already exists",
        );
      } else {
        return ApiResponse<Response>(
          success: true,
          data: null,
          message: fetchData.data["message"],
        );
      }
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

  /// verify OTP
  Future<ApiResponse<Response?>> verifyOTPAPI(Map map) async {
    try {
      showLoadingDialog();
      printLog("map", map.toString());
      Response response = await Api.createDio().post(
        ApiConstants.verifyOtpAPI,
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
    } finally {
      showLoadingClose();
    }
  }

  Future<ApiResponse<ResetPasswordModel?>> verifyForgotOTPAPI(Map map) async {
    try {
      showLoadingDialog();
      printLog("map", map.toString());
      Response response = await Api.createDio().post(
        ApiConstants.verifyOtpAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<ResetPasswordModel>(
        success: true,
        data: ResetPasswordModel.fromJson(fetchData.data),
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

  /// get Profile Detail
  Future<ApiResponse<UserProfileModel?>> getProfileDetailAPI() async {
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showLoadingDialog();
      });

      Response response = await Api.createDio().get(ApiConstants.getProfileAPI);

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
      return ApiResponse<UserProfileModel>(
        success: true,
        data: UserProfileModel.fromJson(fetchData.data["data"]),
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

  /// update  Profile Detail
  Future<ApiResponse<UserProfileModel?>> updateProfileDetailAPI(
    FormData map,
  ) async {
    try {
      showLoadingDialog();

      Response response = await Api.createDio().put(
        ApiConstants.getProfileAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
      return ApiResponse<UserProfileModel>(
        success: true,
        data: UserProfileModel.fromJson(fetchData.data["data"]),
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

  /// get Reset Password
  Future<ApiResponse<Response?>> getResetPassword(Map map) async {
    try {
      printLog("key", map.toString());
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.resetPasswordAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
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

  /// Change Phone In ProfileSection
  Future<ApiResponse<Response?>> verifyChangePhone(map) async {
    try {
      printLog("key", map.toString());
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.verifyChangePhoneProfileAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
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

  /// Change Email In ProfileSection
  Future<ApiResponse<Response?>> verifyChangeEmail(map) async {
    try {
      printLog("key", map.toString());
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.verifyChangeEmailProfileAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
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

  //Invite Member
  Future<ApiResponse<Response?>> inviteMember(map) async {
    try {
      printLog("key", map.toString());
      showLoadingDialog();
      Response response = await Api.createDio().post(
        ApiConstants.inviteMember,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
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

  //generate Invite-Link Member
  Future<ApiResponse<GenerateLinkResponseModel?>> generateInviteLink(
    String type,
    String? mls_number,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.generateInviteLinks,
        queryParameters: {
          'type': type,
          if (type == "property") 'mls_number': mls_number,
          // ✅ Conditional param
        },
      );

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
      return ApiResponse<GenerateLinkResponseModel>(
        success: true,
        data: GenerateLinkResponseModel.fromJson(fetchData.data),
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

  Future<ApiResponse<AuthSignResponseModel?>> decodeInviteLink(map) async {
    try {
      Response response = await Api.createDio().post(
        ApiConstants.generateInviteLinks,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
      return ApiResponse<AuthSignResponseModel>(
        success: true,
        data: AuthSignResponseModel.fromJson(fetchData.data),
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

  Future<ApiResponse<AuthSignResponseModel?>> decodeReferralInviteLink(
    map,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.signReferralPrefs,
        data: map,
      );

      Response fetchData = Api().processResponse(response);
      printLog("response", fetchData.data.toString());
      return ApiResponse<AuthSignResponseModel>(
        success: true,
        data: AuthSignResponseModel.fromJson(fetchData.data),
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

  Future<ApiResponse<NotificationEnableResponseModel?>> notificationEnableAPI(
    Map map,
  ) async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().put(
        ApiConstants.notificationAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<NotificationEnableResponseModel>(
        success: true,
        data: NotificationEnableResponseModel.fromJson(fetchData.data),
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

  Future<ApiResponse<NotificationEnableResponseModel?>>
  getNotificationEnableAPI() async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().get(
        ApiConstants.notificationAPI,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<NotificationEnableResponseModel>(
        success: true,
        data: NotificationEnableResponseModel.fromJson(fetchData.data),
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

  Future<ApiResponse<ReferralCodeResponseModel?>> getReferralCode() async {
    try {
      showLoadingDialog();
      Response response = await Api.createDio().get(
        ApiConstants.referralCodeAPI,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<ReferralCodeResponseModel>(
        success: true,
        data: ReferralCodeResponseModel.fromJson(fetchData.data),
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

  Future<ApiResponse<NotificationListResponseModel?>> notificationListAPI(
    int pageNo,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.notificationListAPI,
        queryParameters: {'pageNo': pageNo, 'rec_limit': 20},
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<NotificationListResponseModel>(
        success: true,
        data: NotificationListResponseModel.fromJson(fetchData.data),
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

  Future<ApiResponse<Response?>> notificationReadAPI(int id) async {
    try {
      Response response = await Api.createDio().post(
        id == 0
            ? "${ApiConstants.notificationReadAPI}"
            : "${ApiConstants.notificationReadAPI}?notification_id=${id}",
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

  Future<ApiResponse<NotificationCount?>> notificationCountAPI() async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.notificationCount,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<NotificationCount>(
        success: true,
        data: NotificationCount.fromJson(fetchData.data),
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

  Future<ApiResponse<AccountSwitchModelResponse?>> switchCompanyAPI(
    var map,
  ) async {
    try {
      Response response = await Api.createDio().get(
        ApiConstants.branchCompanyAPI,
        data: map,
      );

      Response fetchData = Api().processResponse(response);

      return ApiResponse<AccountSwitchModelResponse>(
        success: true,
        data: AccountSwitchModelResponse.fromJson(fetchData.data),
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
