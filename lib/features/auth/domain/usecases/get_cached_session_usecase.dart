import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/repositories/auth_repository.dart';

class GetCachedSessionUseCase implements UseCase<AuthSession?, NoParams> {
  const GetCachedSessionUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthSession?>> call(NoParams params) {
    return _repository.getCachedSession();
  }
}
