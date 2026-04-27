// import 'dart:async';
// import 'dart:convert';
// import 'package:idx_client/NetworkingScreen/token_repository.dart';
// import '../../AppUtils/app_export_file.dart';
//
// class Api {
//   final dio = createDio();
//   final tokenDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
//
//   Api._internal();
//
//   static final _singleton = Api._internal();
//
//   factory Api() => _singleton;
//
//   static Dio createDio() {
//     var dio = Dio(
//       BaseOptions(
//         baseUrl: ApiConstants.baseUrl,
//         receiveTimeout: const Duration(seconds: 60),
//         connectTimeout: const Duration(seconds: 60),
//         sendTimeout: const Duration(seconds: 60),
//       ),
//     );
//     dio.interceptors.add(AppInterceptors(dio));
//     return dio;
//   }
//
//   dynamic processResponse(Response response) {
//     printLog("✅ ${response.statusCode}", response.data.toString());
//     if (response.statusCode == 200 ||
//         response.statusCode == 201 ||
//         response.statusCode == 206) {
//       return response;
//     }
//     throw FetchDataException('${response.data['message'] ?? 'Unknown error'}');
//   }
//
//   dynamic handleErrorResponse(dynamic error) {
//     printLog("❌ Error:", error.toString());
//
//     if (error is DioException) {
//       if (error.response?.data['message'] == 'Session expired') {
//         _navigateToLogin();
//         return UnAuthorizedException('Session expired');
//       }
//
//       final data = error.response?.data;
//       if (data != null) {
//         return FetchDataException(data['message'] ?? 'Server error');
//       }
//       return FetchDataException('Network error');
//     }
//
//     try {
//       final responseData = json.decode(error.toString());
//       final statusCode = responseData["status_code"];
//
//       switch (statusCode) {
//         case 400:
//           return BadRequestException(responseData["message"]);
//         case 401:
//         case 403:
//           _navigateToLogin();
//           return UnAuthorizedException(responseData["message"]);
//         case 404:
//           return NotFoundException(responseData["message"]);
//         case 500:
//           return FetchDataException(responseData["message"]);
//         default:
//           return FetchDataException(responseData["message"] ?? 'Unknown error');
//       }
//     } catch (e) {
//       return FetchDataException('Unexpected error: $error');
//     }
//   }
//
//   static void _navigateToLogin() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       PrefUtils().clear();
//       if (navigatorGlobalKey.currentState?.context != null) {
//         Navigator.pushNamedAndRemoveUntil(
//           navigatorGlobalKey.currentState!.context,
//           loginRoute,
//           (route) => false,
//         );
//       }
//     });
//   }
// }
//
// class AppInterceptors extends Interceptor {
//   final Dio dio;
//
//   static bool _isHandlingExpiry = false;
//
//   /// When a refresh is in flight, all callers await the same Completer.
//   /// Null means no refresh is running.
//   static Completer<bool>? _refreshCompleter;
//
//   AppInterceptors(this.dio);
//
//   // ── onRequest ──────────────────────────────────────────────────────
//   @override
//   void onRequest(
//     RequestOptions options,
//     RequestInterceptorHandler handler,
//   ) async {
//     printLog("🔗", " ${options.method} ${options.uri}");
//     printLog("🔗", " ${options.data.toString()}");
//     printLog("path", " ${options.path}");
//
//     // Never intercept the refresh endpoint itself.
//     if (options.path.contains(ApiConstants.refreshTokenApi)) {
//       return handler.next(options);
//     }
//
//     // // Check session expiry — try refresh before rejecting.
//     // final sessionExpired = await _isSessionExpired();
//     // if (sessionExpired && PrefUtils().getUserModel() != null) {
//     //   final refreshed = await _tryRefreshToken();
//     //   if (!refreshed) {
//     //     _forceLogout();
//     //     return handler.reject(
//     //       DioException(
//     //         requestOptions: options,
//     //         type: DioExceptionType.cancel,
//     //         error: 'Session expired',
//     //       ),
//     //     );
//     //   }
//     // }
//
//     // Guest — basic headers only.
//     if (PrefUtils().getUserModel() == null) {
//       await _addBasicHeaders(options);
//       return handler.next(options);
//     }
//
//     // Logged-in — attach auth headers.
//     await _addAuthHeaders(options);
//     return handler.next(options);
//   }
//
//   // ── onError ────────────────────────────────────────────────────────
//   @override
//   void onError(DioException err, ErrorInterceptorHandler handler) async {
//     printLog(
//       "❌ ${err.response?.statusCode}",
//       err.response == null ? "" : err.response!.data.toString(),
//     );
//     if (err.requestOptions.extra['_retried'] == false) {
//       _forceLogout();
//       return handler.next(err);
//     }
//     // Auto-refresh on 401 Unauthorized.
//     if (err.response?.statusCode == 401 &&
//         PrefUtils().getUserModel() != null &&
//         !err.requestOptions.path.contains(ApiConstants.refreshTokenApi)) {
//
//         final refreshed = await _tryRefreshToken();
//         printLog("refreshed", refreshed.toString());
//         if (refreshed) {
//           // Retry the failed request with the new token.
//           try {
//             final newToken = await TokenRepository().getAccessToken();
//             final userModel = PrefUtils().getUserModel();
//             err.requestOptions.headers['Authorization'] =
//                 'Bearer ${newToken ?? userModel?.token}';
//             err.requestOptions.extra['_retried'] = true;
//             final response = await dio.fetch(err.requestOptions);
//             return handler.resolve(response);
//           } catch (_) {
//             err.requestOptions.extra['_retried'] = false;
//             final response = await dio.fetch(err.requestOptions);
//             return handler.resolve(response);
//           }
//         }
//         _forceLogout();
//         return handler.next(err);
//
//     }
//
//   }
//
//   // ── Refresh Token ──────────────────────────────────────────────────
//   /// If a refresh is already running, all callers await the same Future.
//   /// Only the first caller actually hits the API.
//   Future<bool> _tryRefreshToken() async {
//     // Another refresh in flight — piggyback on it.
//     if (_refreshCompleter != null) {
//       return _refreshCompleter!.future;
//     }
//
//     final userModel = PrefUtils().getUserModel();
//     final refreshToken =
//         PrefUtils().getRefreshToken() ?? userModel?.refreshToken;
//     printLog("dsakjkjsdajk", "${refreshToken}");
//     if (refreshToken == null || refreshToken.isEmpty) return false;
//
//     _refreshCompleter = Completer<bool>();
//
//     try {
//       final result = await _executeRefresh(refreshToken, userModel);
//       _refreshCompleter!.complete(result);
//       return result;
//     } catch (e) {
//       printLog("🔄 Token refresh failed", e.toString());
//       _refreshCompleter!.complete(false);
//       return false;
//     } finally {
//       _refreshCompleter = null;
//     }
//   }
//
//   /// Actual refresh API call — only called once per refresh cycle.
//   Future<bool> _executeRefresh(
//     String refreshToken,
//     LoginData? userModel,
//   ) async {
//     // Separate Dio — avoids interceptor loop.
//     final tokenDio = Dio(
//       BaseOptions(
//         baseUrl: ApiConstants.baseUrl,
//         connectTimeout: const Duration(seconds: 60),
//         receiveTimeout: const Duration(seconds: 60),
//       ),
//     );
//
//     final response = await tokenDio.post(
//       ApiConstants.refreshTokenApi,
//       data: {'refresh_token': refreshToken},
//     );
//
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       final data = response.data;
//       // final body =
//       // data is Map && data.containsKey('data') ? data['data'] : data;
//
//       final newAccessToken = data["data"]['access_token'] as String?;
//       printLog("data", response.data.toString());
//
//       if (newAccessToken != null && newAccessToken.isNotEmpty) {
//         // Persist tokens.
//         PrefUtils().saveToken(newAccessToken);
//
//         // Update user model so all subsequent headers use new token.
//         if (userModel != null) {
//           PrefUtils().saveUserModel(userModel.copyWith(token: newAccessToken));
//
//           PrefUtils().saveSessionExpiry(Duration(hours: 40));
//           PrefUtils().saveTokenExpiry(Duration(hours: 40));
//         }
//
//         printLog("🔄 Token refreshed", "success");
//         return true;
//       }
//     }
//     return false;
//   }
//
//   // ── Session check ──────────────────────────────────────────────────
//   Future<bool> _isSessionExpired() async {
//     final userModel = PrefUtils().getUserModel();
//     if (userModel == null) return false; // guest
//
//     final expiryDate = await PrefUtils().getSessionExpiry();
//     if (expiryDate == null) return true; // logged in but no expiry
//
//     return DateTime.now().isAfter(expiryDate);
//   }
//
//   // ── Force logout ───────────────────────────────────────────────────
//   void _forceLogout() {
//     if (_isHandlingExpiry) return;
//     _isHandlingExpiry = true;
//
//     PrefUtils().clear();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (navigatorGlobalKey.currentState?.context != null) {
//         Navigator.pushNamedAndRemoveUntil(
//           navigatorGlobalKey.currentState!.context,
//           loginRoute,
//           (route) => false,
//         );
//       }
//     });
//
//     Future.delayed(const Duration(seconds: 2), () {
//       _isHandlingExpiry = false;
//     });
//   }
//
//   // ── Headers ────────────────────────────────────────────────────────
//   Future<void> _addBasicHeaders(RequestOptions options) async {
//     if (PrefUtils().getAgentId() != null) {
//       options.headers['x-agent-id'] = PrefUtils().getAgentId() ?? "";
//       options.headers['x-company-id'] = PrefUtils().getCompanyId() ?? "";
//     }
//     await _addLocationHeaders(options);
//   }
//
//   Future<void> _addAuthHeaders(RequestOptions options) async {
//     final userModel = PrefUtils().getUserModel()!;
//     final deviceId = await getDeviceId();
//
//     // Prefer stored token (updated by refresh), fall back to user model.
//     final storedToken = PrefUtils().getToken();
//     final token =
//         (storedToken != null && storedToken.isNotEmpty)
//             ? storedToken
//             : userModel.token;
//
//     options.headers['Authorization'] = 'Bearer $token';
//     options.headers['x-device-id'] = deviceId;
//     options.headers['x-agent-id'] = userModel.profile?.agentId ?? "";
//     options.headers['x-company-id'] = userModel.profile?.companyId ?? "";
//     options.headers['contentType'] = 'application/json';
//
//     printLog("headers", options.headers.toString());
//     await _addLocationHeaders(options);
//   }
//
//   Future<void> _addLocationHeaders(RequestOptions options) async {
//     final locationPerson = PrefUtils().getLocationPerson();
//
//     final bounds = boundsFromCircle(
//       locationPerson?.lat ?? 54.5,
//       locationPerson?.lng ?? -115.0,
//       50.4,
//     );
//     options.headers['x-min-lat'] = bounds["lat_min"].toString();
//     options.headers['x-min-lng'] = bounds["lng_min"].toString();
//     options.headers['x-max-lat'] = bounds["lat_max"].toString();
//     options.headers['x-max-lng'] = bounds["lng_max"].toString();
//   }
// }
import 'dart:async';
import 'dart:convert';
import 'package:idx_client_app/NetworkingScreen/token_repository.dart';
import '../../AppUtils/app_export_file.dart';
import '../VideoCallScreen/caller_directory.dart';

class Api {
  final dio = createDio();
  final tokenDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));

  Api._internal();

  static final _singleton = Api._internal();

  factory Api() => _singleton;

  static Dio createDio() {
    var dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        receiveTimeout: const Duration(seconds: 60),
        connectTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
      ),
    );
    dio.interceptors.add(AppInterceptors(dio));
    return dio;
  }

  dynamic processResponse(Response response) {
    printLog("✅ ${response.statusCode}", response.data.toString());
    if (response.statusCode == 200 ||
        response.statusCode == 201 ||
        response.statusCode == 206) {
      return response;
    }
    throw FetchDataException('${response.data['message'] ?? 'Unknown error'}');
  }

  dynamic handleErrorResponse(dynamic error) {
    printLog("❌ Error:", error.toString());

    if (error is DioException) {
      if (error.response?.data['message'] == 'Session expired') {
        _navigateToLogin();
        return UnAuthorizedException('Session expired');
      }

      final data = error.response?.data;
      if (data != null) {
        return FetchDataException(data['message'] ?? 'Server error');
      }
      return FetchDataException('Network error');
    }

    try {
      final responseData = json.decode(error.toString());
      final statusCode = responseData["status_code"];

      switch (statusCode) {
        case 400:
          return BadRequestException(responseData["message"]);
        case 401:
        case 403:
          _navigateToLogin();
          return UnAuthorizedException(responseData["message"]);
        case 404:
          return NotFoundException(responseData["message"]);
        case 500:
          return FetchDataException(responseData["message"]);
        default:
          return FetchDataException(responseData["message"] ?? 'Unknown error');
      }
    } catch (e) {
      return FetchDataException('Unexpected error: $error');
    }
  }

  static void _navigateToLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PrefUtils().clear();
      if (navigatorGlobalKey.currentState?.context != null) {
        Navigator.pushNamedAndRemoveUntil(
          navigatorGlobalKey.currentState!.context,
          loginRoute,
          (route) => false,
        );
      }
    });
  }
}

class AppInterceptors extends Interceptor {
  final Dio dio;

  static bool _isHandlingExpiry = false;

  /// When a refresh is in flight, all callers await the same Completer.
  /// Null means no refresh is running.
  static Completer<bool>? _refreshCompleter;

  AppInterceptors(this.dio);

  // ── onRequest ──────────────────────────────────────────────────────
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    printLog("🔗", " ${options.method} ${options.uri}");
    printLog("🔗", " ${options.data.toString()}");
    printLog("path", " ${options.path}");

    // Never intercept the refresh endpoint itself.
    if (options.path.contains(ApiConstants.refreshTokenApi)) {
      return handler.next(options);
    }

    // // Check session expiry — try refresh before rejecting.
    // final sessionExpired = await _isSessionExpired();
    // if (sessionExpired && PrefUtils().getUserModel() != null) {
    //   final refreshed = await _tryRefreshToken();
    //   if (!refreshed) {
    //     _forceLogout();
    //     return handler.reject(
    //       DioException(
    //         requestOptions: options,
    //         type: DioExceptionType.cancel,
    //         error: 'Session expired',
    //       ),
    //     );
    //   }
    // }

    // Guest — basic headers only.
    if (PrefUtils().getUserModel() == null) {
      await _addBasicHeaders(options);
      return handler.next(options);
    }

    // Logged-in — attach auth headers.
    await _addAuthHeaders(options);
    return handler.next(options);
  }

  // ── onError ────────────────────────────────────────────────────────
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    printLog(
      "❌ ${err.response?.statusCode}",
      err.response == null ? "" : err.response!.data.toString(),
    );

    // Auto-refresh on 401 Unauthorized.
    if (err.response?.statusCode == 401 &&
        PrefUtils().getUserModel() != null &&
        !err.requestOptions.path.contains(ApiConstants.refreshTokenApi)) {
      // Prevent infinite retry: only attempt once per request.

      final refreshed = await _tryRefreshToken();
      printLog("refreshed", refreshed.toString());
      if (refreshed) {
        // Retry the failed request with the new token.
        try {
          final newToken = await TokenRepository().getAccessToken();
          final userModel = PrefUtils().getUserModel();
          err.requestOptions.headers['Authorization'] =
              'Bearer ${newToken ?? userModel?.token}';

          final response = await dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (_) {
          _forceLogout();
        }
      }

      return handler.next(err);
    }

    handler.next(err);
  }

  // ── Refresh Token ──────────────────────────────────────────────────
  /// If a refresh is already running, all callers await the same Future.
  /// Only the first caller actually hits the API.
  Future<bool> _tryRefreshToken() async {
    // Another refresh in flight — piggyback on it.
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final userModel = PrefUtils().getUserModel();
    final refreshToken =
        PrefUtils().getRefreshToken() ?? userModel?.refreshToken;
    printLog("dsakjkjsdajk", "${refreshToken}");
    if (refreshToken == null || refreshToken.isEmpty) return false;

    _refreshCompleter = Completer<bool>();
    try {
      final result = await _executeRefresh(refreshToken, userModel);
      _refreshCompleter!.complete(result);
      return result;
    } catch (e) {
      printLog("🔄 Token refresh failed", e.toString());
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  /// Actual refresh API call — only called once per refresh cycle.
  Future<bool> _executeRefresh(
    String refreshToken,
    LoginData? userModel,
  ) async {
    // Separate Dio — avoids interceptor loop.
    final tokenDio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    final response = await tokenDio.post(
      ApiConstants.refreshTokenApi,
      data: {'refresh_token': refreshToken},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data;
      // final body =
      // data is Map && data.containsKey('data') ? data['data'] : data;

      final newAccessToken = data["data"]['access_token'] as String?;
      printLog("data", response.data.toString());

      if (newAccessToken != null && newAccessToken.isNotEmpty) {
        // Persist tokens.
        PrefUtils().saveToken(newAccessToken);

        // Update user model so all subsequent headers use new token.
        if (userModel != null) {
          PrefUtils().saveUserModel(userModel.copyWith(token: newAccessToken));

          PrefUtils().saveSessionExpiry(Duration(hours: 40));
          PrefUtils().saveTokenExpiry(Duration(hours: 40));
        }

        printLog("🔄 Token refreshed", "success");
        return true;
      }
    }
    return false;
  }

  // ── Session check ──────────────────────────────────────────────────
  Future<bool> _isSessionExpired() async {
    final userModel = PrefUtils().getUserModel();
    if (userModel == null) return false; // guest

    final expiryDate = await PrefUtils().getSessionExpiry();
    if (expiryDate == null) return true; // logged in but no expiry

    return DateTime.now().isAfter(expiryDate);
  }

  // ── Force logout ───────────────────────────────────────────────────
  void _forceLogout() {
    if (_isHandlingExpiry) return;
    _isHandlingExpiry = true;

    CallerDirectory.setLoggedIn(false);
    PrefUtils().clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (navigatorGlobalKey.currentState?.context != null) {
        Navigator.pushNamedAndRemoveUntil(
          navigatorGlobalKey.currentState!.context,
          loginRoute,
          (route) => false,
        );
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      _isHandlingExpiry = false;
    });
  }

  // ── Headers ────────────────────────────────────────────────────────
  Future<void> _addBasicHeaders(RequestOptions options) async {
    if (PrefUtils().getAgentId() != null) {
      options.headers['x-agent-id'] = PrefUtils().getAgentId() ?? "";
      options.headers['x-company-id'] = PrefUtils().getCompanyId() ?? "";
    }
    await _addLocationHeaders(options);
  }

  Future<void> _addAuthHeaders(RequestOptions options) async {
    final userModel = PrefUtils().getUserModel()!;
    final deviceId = await getDeviceId();

    // Prefer stored token (updated by refresh), fall back to user model.
    final storedToken = PrefUtils().getToken();
    final token =
        (storedToken != null && storedToken.isNotEmpty)
            ? storedToken
            : userModel.token;

    options.headers['Authorization'] = 'Bearer $token';
    options.headers['x-device-id'] = deviceId;
    options.headers['x-agent-id'] = userModel.profile?.agentId ?? "";
    options.headers['x-company-id'] = userModel.profile?.companyId ?? "";
    options.headers['contentType'] = 'application/json';

    printLog("headers", options.headers.toString());
    await _addLocationHeaders(options);
  }

  Future<void> _addLocationHeaders(RequestOptions options) async {
    final locationPerson = PrefUtils().getLocationPerson();

    final bounds = boundsFromCircle(
      locationPerson?.lat ?? 54.5,
      locationPerson?.lng ?? -115.0,
      50.4,
    );
    options.headers['x-min-lat'] = bounds["lat_min"].toString();
    options.headers['x-min-lng'] = bounds["lng_min"].toString();
    options.headers['x-max-lat'] = bounds["lat_max"].toString();
    options.headers['x-max-lng'] = bounds["lng_max"].toString();
  }
}
