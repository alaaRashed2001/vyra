import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';

class ExceptionMapper {
  ExceptionMapper._();

  static Failure map(Object error) {
    if (error is Failure) return error;

    if (error is UnauthorizedException) {
      return UnauthorizedFailure(error.message);
    }
    if (error is ValidationException) {
      return ValidationFailure(error.message);
    }
    if (error is NotFoundException) {
      return NotFoundFailure(error.message);
    }
    if (error is RequestTimeoutException) {
      return RequestTimeoutFailure(error.message);
    }
    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }
    if (error is CacheException) {
      return CacheFailure(error.message);
    }
    if (error is ServerException) {
      return ServerFailure(error.message);
    }
    if (error is ParsingException) {
      return ParsingFailure(error.message);
    }
    if (error is AuthCancelledException) {
      return AuthCancelledFailure(error.message);
    }
    if (error is AuthenticationException) {
      return AuthFailure(error.message);
    }
    if (error is AuthProviderUnavailableException) {
      return AuthProviderUnavailableFailure(error.message);
    }
    if (error is AuthProviderNotConfiguredException) {
      return AuthProviderNotConfiguredFailure(error.message);
    }
    if (error is BiometricNotEnrolledException) {
      return BiometricNotEnrolledFailure(error.message);
    }
    if (error is BiometricNotAvailableException) {
      return BiometricNotAvailableFailure(error.message);
    }
    if (error is BiometricException) {
      return BiometricFailure(error.message);
    }
    if (error is AppException) {
      return UnexpectedFailure(error.message);
    }

    return const UnexpectedFailure();
  }
}
