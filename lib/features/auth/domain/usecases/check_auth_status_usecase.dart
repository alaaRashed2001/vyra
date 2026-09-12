import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/auth/domain/entities/auth_status.dart';
import 'package:vyra/features/auth/domain/repositories/auth_repository.dart';

class CheckAuthStatusUseCase implements UseCase<AuthStatus, NoParams> {
  const CheckAuthStatusUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthStatus>> call(NoParams params) {
    return _repository.checkAuthStatus();
  }
}
