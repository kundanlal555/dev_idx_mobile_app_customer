import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

class ExceptionHandlers {
  String getExceptionString(error) {
    if (error is SocketException) {
      return 'Please check you internet connection.';
    } else if (error is HttpException) {
      return 'HTTP error occured.';
    } else if (error is FormatException) {
      return 'Invalid data format.';
    } else if (error is TimeoutException) {
      return 'Request timedout.';
    } else if (error is BadRequestException) {
      return error.message.toString();
    } else if (error is UnAuthorizedException) {
      return error.message.toString();
    } else if (error is NotFoundException) {
      return error.message.toString();
    } else if (error is FetchDataException) {
      return error.message.toString();
    } else if (error == DioExceptionType.connectionError) {
      return "Please check you internet connection.";
    }

    else if (error == DioExceptionType.receiveTimeout) {
      return 'Connection timeout.';
    } else if (error == DioExceptionType.values) {
      return 'HTTP error';
    } else if (error == DioExceptionType.cancel) {
      return 'Request canceled.';
    } else {
      return 'Unknown error occured.';
    }
  }
}

class AppException implements Exception {
  final String? message;
  final String? prefix;
  final String? url;

  AppException([this.message, this.prefix, this.url]);
}

class BadRequestException extends AppException {
  BadRequestException([String? message, String? url])
      : super(message, 'Bad request', url);
}

class FetchDataException extends AppException {
  FetchDataException([String? message, String? url])
      : super(message, 'Unable to process the request', url);
}

class ApiNotRespondingException extends AppException {
  ApiNotRespondingException([String? message, String? url])
      : super(message, 'Api not responding', url);
}

class UnAuthorizedException extends AppException {
  UnAuthorizedException([String? message, String? url])
      : super(message, 'Unauthorized request', url);
}

class NotFoundException extends AppException {
  NotFoundException([String? message, String? url])
      : super(message, 'Page not found', url);
}

class NetWorkConnection extends AppException {
  NetWorkConnection([String? message, String? url])
      : super(message, 'Unable to process the request', url);
}
