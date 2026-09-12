import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/entities/user_write_params.dart';

abstract class UserRepository {
  Future<Either<Failure, List<User>>> getUsers();

  Future<Either<Failure, User>> getUserById(int id);

  Future<Either<Failure, User>> createUser(UserWriteParams params);

  Future<Either<Failure, User>> updateUser(UserWriteParams params);

  Future<Either<Failure, User>> deleteUser(int id);
}
