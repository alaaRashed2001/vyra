import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/entities/auth_status.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthSession>> login(AuthCredentials credentials);

  Future<Either<Failure, AuthSession>> loginWithProvider(AuthProviderType type);

  Future<Either<Failure, Unit>> logout();

  Future<Either<Failure, AuthSession?>> getCachedSession();

  Future<Either<Failure, AuthStatus>> checkAuthStatus();

  Future<Either<Failure, AuthSession>> updateSession(AuthSession session);
}
