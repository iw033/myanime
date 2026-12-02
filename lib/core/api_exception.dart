import 'dart:convert';

import 'package:dio/dio.dart';

/// Our own error type. The UI only ever sees a clear message.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.sendTimeout:
        return const ApiException('Sending the request took too long.');
      case DioExceptionType.receiveTimeout:
        return const ApiException('The server took too long to respond.');
      case DioExceptionType.transformTimeout:
        return const ApiException('Processing the response took too long.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('Secure connection failed (bad certificate).');
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      case DioExceptionType.unknown:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  /// The server answered with an error status code.
  /// If the body has an "errors" array, we show errors[0].detail.
  static ApiException _fromResponse(Response? response) {
    final code = response?.statusCode;
    final detail = _extractDetail(response?.data);
    if (detail != null) return ApiException(detail, statusCode: code);

    switch (code) {
      case 400:
        return ApiException(
          'Bad request. Please check the request parameters.',
          statusCode: code,
        );
      case 401:
        return ApiException('Unauthorized. Please log in again.',
            statusCode: code);
      case 403:
        return ApiException("You don't have permission to do this.",
            statusCode: code);
      case 404:
        return ApiException('Requested data was not found.', statusCode: code);
      case 406:
        return ApiException(
          "Not acceptable: the server can't send data in the requested "
          'format (check the Accept header).',
          statusCode: code,
        );
      case 429:
        return ApiException('Too many requests. Slow down a little.',
            statusCode: code);
      case 500:
      case 502:
      case 503:
        return ApiException('Server error. Please try again later.',
            statusCode: code);
      default:
        return ApiException('Unexpected error ($code).', statusCode: code);
    }
  }

  static String? _extractDetail(dynamic data) {
    try {
      var body = data;
      if (body is String) body = jsonDecode(body);
      if (body is Map) {
        final errors = body['errors'];
        if (errors is List && errors.isNotEmpty) {
          final first = errors.first;
          if (first is Map) {
            final detail = first['detail'];
            if (detail is String && detail.trim().isNotEmpty) return detail;
          }
        }
      }
    } catch (_) {
      // Body was not what we expected: fall back to the status code message.
    }
    return null;
  }

  @override
  String toString() => message;
}
