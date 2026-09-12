import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/entities/user_write_params.dart';
import 'package:vyra/features/users/domain/repositories/user_repository.dart';

class CreateUserUseCase implements UseCase<User, UserWriteParams> {
  const CreateUserUseCase(this._repository);

  final UserRepository _repository;

  @override
  Future<Either<Failure, User>> call(UserWriteParams params) {
    return _repository.createUser(params);
  }
}
