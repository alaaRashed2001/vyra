import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/repositories/user_repository.dart';

class GetUsersUseCase implements UseCase<List<User>, NoParams> {
  const GetUsersUseCase(this._repository);

  final UserRepository _repository;

  @override
  Future<Either<Failure, List<User>>> call(NoParams params) {
    return _repository.getUsers();
  }
}
