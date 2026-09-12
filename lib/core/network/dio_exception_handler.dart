import 'package:dio/dio.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/helpers/json_parser.dart';

class DioExceptionHandler {
  DioExceptionHandler._();

  static AppException toAppException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const RequestTimeoutException();
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
        return const NetworkException();
      case DioExceptionType.badResponse:
        return _fromStatusCode(
          error.response?.statusCode,
          error.response?.data,
        );
      case DioExceptionType.cancel:
        return const UnexpectedException('Request cancelled');
      case DioExceptionType.unknown:
        return const NetworkException();
      case DioExceptionType.transformTimeout:
        return const RequestTimeoutException();
    }
  }

  static AppException _fromStatusCode(int? statusCode, dynamic data) {
    final message = _readMessage(data);
    switch (statusCode) {
      case 400:
      case 422:
        return ValidationException(message);
      case 401:
      case 403:
        return UnauthorizedException(message);
      case 404:
        return NotFoundException(message);
      default:
        return ServerException(message);
    }
  }

  static String _readMessage(dynamic data) {
    if (data is String && data.trim().isNotEmpty) {
      return data;
    }

    final map = JsonParser.asMap(data);
    final message = map['message'] ?? map['error'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }

    return 'Request failed';
  }
}
