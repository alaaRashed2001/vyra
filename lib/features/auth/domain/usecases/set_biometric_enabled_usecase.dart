import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/exception_mapper.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/repositories/auth_repository.dart';
import 'package:vyra/features/auth/domain/services/biometric_auth_service.dart';

class SetBiometricEnabledUseCase implements UseCase<AuthSession, bool> {
  const SetBiometricEnabledUseCase({
    required AuthRepository authRepository,
    required BiometricAuthService biometricAuthService,
  }) : _authRepository = authRepository,
       _biometricAuthService = biometricAuthService;

  final AuthRepository _authRepository;
  final BiometricAuthService _biometricAuthService;

  @override
  Future<Either<Failure, AuthSession>> call(bool enabled) async {
    final sessionResult = await _authRepository.getCachedSession();
    if (sessionResult.isLeft()) {
      return Left(
        sessionResult.swap().getOrElse(() => const UnexpectedFailure()),
      );
    }

    final session = sessionResult.getOrElse(() => null);
    if (session == null || !session.isAuthenticated) {
      return const Left(UnauthorizedFailure());
    }

    if (!enabled) {
      return _authRepository.updateSession(
        session.copyWith(biometricEnabled: false),
      );
    }

    try {
      final capability = await _biometricAuthService.getCapability();
      if (!capability.canAuthenticate) {
        return const Left(BiometricNotAvailableFailure());
      }

      final authenticated = await _biometricAuthService.authenticate(
        reason: 'Enable biometric unlock for Vyra',
      );
      if (!authenticated) {
        return const Left(BiometricFailure());
      }

      return _authRepository.updateSession(
        session.copyWith(biometricEnabled: true),
      );
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(BiometricFailure());
    }
  }
}
