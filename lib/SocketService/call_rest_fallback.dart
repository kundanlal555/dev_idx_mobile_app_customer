import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../NetworkingScreen/api_route.dart';
import '../NetworkingScreen/networking_api.dart';

/// REST fallback for call-lifecycle actions (decline / leave / end).
///
/// Socket remains the primary channel. This class is engaged ONLY when the
/// 30s wait-for-connect TTL in `SocketService` expires, or on a cold-launch
/// killed-state decline where waiting for the socket would leave the caller
/// ringing. The backend endpoints are idempotent, so it is safe for the
/// socket and REST paths to both deliver the same action — but we still
/// try to fire exactly one per user action.
///
/// Auth + `x-company-id` headers are attached automatically by
/// `AppInterceptors`, which is added by the shared `Api.createDio` factory.
/// We build a Dio with the same interceptor but tighter 6s timeouts so a
/// stalled connect doesn't hold up the fallback.
class CallRestFallback {
  CallRestFallback._();
  static final CallRestFallback instance = CallRestFallback._();

  static const Duration _timeout = Duration(seconds: 6);
  static const Duration _retryBackoff = Duration(milliseconds: 500);

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: _timeout,
        sendTimeout: _timeout,
        receiveTimeout: _timeout,
      ),
    );
    dio.interceptors.add(AppInterceptors(dio));
    return dio;
  }

  Future<bool> decline({required int callId}) =>
      _post(action: 'decline', callId: callId);

  Future<bool> leave({required int callId}) =>
      _post(action: 'leave', callId: callId);

  Future<bool> end({required int callId}) =>
      _post(action: 'end', callId: callId);

  Future<bool> _post({required String action, required int callId}) async {
    final sw = Stopwatch()..start();
    final path = 'api/meeting/calls/$callId/$action';
    final body = {'call_id': callId};

    Future<bool> attempt() async {
      try {
        final resp = await _buildDio().post(path, data: body);
        if (resp.statusCode == 200 &&
            resp.data is Map &&
            (resp.data['status']?.toString() == 'success')) {
          return true;
        }
        debugPrint(
          '📞 REST fallback $action: callId=$callId → non-success envelope '
          '(http=${resp.statusCode}, status=${resp.data is Map ? resp.data['status'] : null}) '
          '[${sw.elapsedMilliseconds}ms]',
        );
        return false;
      } on DioException catch (e) {
        // Re-throw only on retryable (network-layer) errors so the caller
        // can decide to retry. HTTP 4xx/5xx (badResponse) is definitive.
        if (_isRetryableNetworkError(e)) rethrow;
        debugPrint(
          '📞 REST fallback $action: callId=$callId → http error '
          '(type=${e.type}, status=${e.response?.statusCode}) '
          '[${sw.elapsedMilliseconds}ms]',
        );
        return false;
      } catch (e) {
        debugPrint(
          '📞 REST fallback $action: callId=$callId → unexpected error $e '
          '[${sw.elapsedMilliseconds}ms]',
        );
        return false;
      }
    }

    try {
      final ok = await attempt();
      debugPrint(
        '📞 REST fallback $action: callId=$callId → ${ok ? 'success' : 'failed'} '
        '[${sw.elapsedMilliseconds}ms]',
      );
      return ok;
    } on DioException catch (e) {
      debugPrint(
        '📞 REST fallback $action: callId=$callId → network error '
        '(type=${e.type}) — retrying in ${_retryBackoff.inMilliseconds}ms '
        '[${sw.elapsedMilliseconds}ms]',
      );
      await Future.delayed(_retryBackoff);
      try {
        final ok = await attempt();
        debugPrint(
          '📞 REST fallback $action: callId=$callId → '
          '${ok ? 'success on retry' : 'failed on retry'} '
          '[${sw.elapsedMilliseconds}ms]',
        );
        return ok;
      } catch (e2) {
        debugPrint(
          '📞 REST fallback $action: callId=$callId → retry also failed: $e2 '
          '[${sw.elapsedMilliseconds}ms]',
        );
        return false;
      }
    }
  }

  bool _isRetryableNetworkError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
      case DioExceptionType.cancel:
        return false;
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return e.response == null;
    }
  }
}
