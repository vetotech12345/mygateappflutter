import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Maps transport errors to user-facing [AppException]s.
///
/// Expected backend error body (Spring Boot style, adjustable):
/// `{ "code": "VISITOR_ALREADY_PROCESSED", "message": "...", "errors": [{ "field": "mobile", "message": "..." }] }`
AppException mapDioException(DioException error) {
  final inner = error.error;
  if (inner is AppException) return inner;

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const RequestTimeoutException();
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.cancel:
      return const UnknownException('The request was cancelled.');
    case DioExceptionType.badCertificate:
      return const NetworkException('A secure connection to the server could not be established.');
    case DioExceptionType.badResponse:
    case DioExceptionType.unknown:
      break;
    default:
      if (error.response == null) return const RequestTimeoutException();
  }

  final response = error.response;
  if (response == null) return const NetworkException();

  final body = response.data;
  String? message;
  String? code;
  final fieldErrors = <String, String>{};
  if (body is Map) {
    final rawMessage = body['message'] ?? body['error_description'] ?? body['detail'];
    if (rawMessage is String && rawMessage.trim().isNotEmpty) message = rawMessage;
    final rawCode = body['code'] ?? body['errorCode'];
    if (rawCode != null) code = rawCode.toString();
    final errors = body['errors'] ?? body['fieldErrors'];
    if (errors is List) {
      for (final item in errors) {
        if (item is Map && item['field'] != null) {
          fieldErrors[item['field'].toString()] = (item['message'] ?? 'Invalid value').toString();
        }
      }
    }
  }

  final status = response.statusCode ?? 0;
  return switch (status) {
    400 || 422 => message == null
        ? ValidationException('Please check the details and try again.', fieldErrors, code)
        : ValidationException(message, fieldErrors, code),
    401 => message == null ? const UnauthorizedException() : UnauthorizedException(message, code),
    403 => message == null ? const ForbiddenException() : ForbiddenException(message, code),
    404 => message == null ? const NotFoundException() : NotFoundException(message, code),
    409 => message == null ? const ConflictException() : ConflictException(message, code),
    408 => const RequestTimeoutException(),
    >= 500 => const ServerException(),
    _ => message == null ? const UnknownException() : UnknownException(message),
  };
}
