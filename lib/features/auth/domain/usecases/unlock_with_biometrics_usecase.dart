import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/exception_mapper.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/repositories/auth_repository.dart';
import 'package:vyra/features/auth/domain/services/biometric_auth_service.dart';

class UnlockWithBiometricsUseCase implements UseCase<AuthSession, NoParams> {
  const UnlockWithBiometricsUseCase({
    required AuthRepository authRepository,
    required BiometricAuthService biometricAuthService,
  }) : _authRepository = authRepository,
       _biometricAuthService = biometricAuthService;

  final AuthRepository _authRepository;
  final BiometricAuthService _biometricAuthService;

  @override
  Future<Either<Failure, AuthSession>> call(NoParams params) async {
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

    try {
      final capability = await _biometricAuthService.getCapability();
      if (!capability.canAuthenticate) {
        return const Left(BiometricNotAvailableFailure());
      }

      final authenticated = await _biometricAuthService.authenticate(
        reason: 'Unlock your Vyra account',
      );
      if (!authenticated) {
        return const Left(BiometricFailure());
      }
      return Right(session);
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(BiometricFailure());
    }
  }
}
