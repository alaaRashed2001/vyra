import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/exception_mapper.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/entities/auth_status.dart';
import 'package:vyra/features/auth/domain/providers/auth_provider_registry.dart';
import 'package:vyra/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthProviderRegistry providerRegistry,
    required AuthLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  }) : _providerRegistry = providerRegistry,
       _localDataSource = localDataSource,
       _networkInfo = networkInfo;

  final AuthProviderRegistry _providerRegistry;
  final AuthLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, AuthSession>> login(AuthCredentials credentials) {
    return _authenticate(
      AuthProviderType.credentials,
      credentials: credentials,
    );
  }

  @override
  Future<Either<Failure, AuthSession>> loginWithProvider(
    AuthProviderType type,
  ) {
    return _authenticate(type);
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      final session = await _localDataSource.getCachedSession();
      if (session != null) {
        final provider = _providerRegistry.get(session.provider);
        await provider?.signOut();
      }
      await _localDataSource.clearSession();
      return const Right(unit);
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, AuthSession?>> getCachedSession() async {
    try {
      return Right(await _localDataSource.getCachedSession());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, AuthStatus>> checkAuthStatus() async {
    final sessionResult = await getCachedSession();
    return sessionResult.fold(Left.new, (session) {
      if (session == null || !session.isAuthenticated) {
        return const Right(AuthStatus.unauthenticated());
      }

      return Right(
        AuthStatus(
          isAuthenticated: true,
          session: session,
          requiresBiometricUnlock: session.biometricEnabled,
        ),
      );
    });
  }

  @override
  Future<Either<Failure, AuthSession>> updateSession(
    AuthSession session,
  ) async {
    try {
      await _localDataSource.cacheSession(session);
      return Right(session);
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(CacheFailure());
    }
  }

  Future<Either<Failure, AuthSession>> _authenticate(
    AuthProviderType type, {
    AuthCredentials? credentials,
  }) async {
    final provider = _providerRegistry.get(type);
    if (provider == null) {
      return const Left(AuthProviderUnavailableFailure());
    }
    if (!provider.isConfigured) {
      return const Left(AuthProviderNotConfiguredFailure());
    }
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final session = await provider.authenticate(credentials: credentials);
      if (!session.isAuthenticated) {
        return const Left(AuthFailure());
      }
      await _localDataSource.cacheSession(session);
      return Right(session);
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }
}
