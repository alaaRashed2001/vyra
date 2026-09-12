import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/exception_mapper.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/features/users/data/datasources/user_local_data_source.dart';
import 'package:vyra/features/users/data/datasources/user_remote_data_source.dart';
import 'package:vyra/features/users/data/models/user_model.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/entities/user_write_params.dart';
import 'package:vyra/features/users/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  const UserRepositoryImpl({
    required UserRemoteDataSource remoteDataSource,
    required UserLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _networkInfo = networkInfo;

  final UserRemoteDataSource _remoteDataSource;
  final UserLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<User>>> getUsers() async {
    try {
      if (!await _networkInfo.isConnected) {
        return _cachedUsers();
      }
      final models = await _remoteDataSource.getUsers();
      await _localDataSource.cacheUsers(models);
      return Right(models.map((model) => model.toEntity()).toList());
    } on AppException catch (error) {
      final cached = await _cachedUsers();
      if (cached.isRight()) return cached;
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, User>> getUserById(int id) async {
    try {
      if (!await _networkInfo.isConnected) {
        return _cachedUser(id);
      }
      final model = await _remoteDataSource.getUserById(id);
      await _localDataSource.cacheUser(model);
      return Right(model.toEntity());
    } on AppException catch (error) {
      final cached = await _cachedUser(id);
      if (cached.isRight()) return cached;
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, User>> createUser(UserWriteParams params) {
    return _mutate(() => _remoteDataSource.createUser(params));
  }

  @override
  Future<Either<Failure, User>> updateUser(UserWriteParams params) {
    if (params.id == null) {
      return Future.value(const Left(ValidationFailure('User id is required')));
    }
    return _mutate(() => _remoteDataSource.updateUser(params));
  }

  @override
  Future<Either<Failure, User>> deleteUser(int id) {
    return _mutate(() => _remoteDataSource.deleteUser(id));
  }

  Future<Either<Failure, User>> _mutate(
    Future<UserModel> Function() action,
  ) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final model = await action();
      return Right(model.toEntity());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  Future<Either<Failure, List<User>>> _cachedUsers() async {
    try {
      final cached = await _localDataSource.getCachedUsers();
      return Right(cached.map((model) => model.toEntity()).toList());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    }
  }

  Future<Either<Failure, User>> _cachedUser(int id) async {
    try {
      final cached = await _localDataSource.getUserById(id);
      if (cached == null) {
        return const Left(NotFoundFailure());
      }
      return Right(cached.toEntity());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    }
  }
}
