abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class ServerException extends AppException {
  const ServerException([super.message = 'A server error occurred']);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Failed to read cached data']);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

class ValidationException extends AppException {
  const ValidationException([super.message = 'Invalid request data']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Resource not found']);
}

class RequestTimeoutException extends AppException {
  const RequestTimeoutException([super.message = 'The request timed out']);
}

class UnexpectedException extends AppException {
  const UnexpectedException([super.message = 'An unexpected error occurred']);
}

class ParsingException extends AppException {
  const ParsingException([
    super.message = 'Failed to parse the server response',
  ]);
}

class AuthCancelledException extends AppException {
  const AuthCancelledException([
    super.message = 'Authentication was cancelled',
  ]);
}

class AuthenticationException extends AppException {
  const AuthenticationException([super.message = 'Authentication failed']);
}

class AuthProviderUnavailableException extends AppException {
  const AuthProviderUnavailableException([
    super.message = 'This sign-in method is not available',
  ]);
}

class AuthProviderNotConfiguredException extends AppException {
  const AuthProviderNotConfiguredException([
    super.message = 'This sign-in method is not configured',
  ]);
}

class BiometricException extends AppException {
  const BiometricException([super.message = 'Biometric authentication failed']);
}

class BiometricNotAvailableException extends AppException {
  const BiometricNotAvailableException([
    super.message = 'Biometric authentication is not available on this device',
  ]);
}

class BiometricNotEnrolledException extends AppException {
  const BiometricNotEnrolledException([
    super.message = 'No biometrics are enrolled on this device',
  ]);
}
