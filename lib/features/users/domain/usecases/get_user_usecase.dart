import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/repositories/user_repository.dart';

class GetUserUseCase implements UseCase<User, IdParams> {
  const GetUserUseCase(this._repository);

  final UserRepository _repository;

  @override
  Future<Either<Failure, User>> call(IdParams params) {
    return _repository.getUserById(params.id);
  }
}
