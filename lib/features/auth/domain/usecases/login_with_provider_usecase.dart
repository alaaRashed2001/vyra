import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/repositories/auth_repository.dart';

class LoginWithProviderUseCase
    implements UseCase<AuthSession, AuthProviderType> {
  const LoginWithProviderUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthSession>> call(AuthProviderType params) {
    return _repository.loginWithProvider(params);
  }
}
