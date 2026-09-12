import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/providers/auth_provider.dart';

class CredentialsAuthProvider implements AuthProvider {
  const CredentialsAuthProvider(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  AuthProviderType get type => AuthProviderType.credentials;

  @override
  bool get isConfigured => true;

  @override
  Future<AuthSession> authenticate({AuthCredentials? credentials}) async {
    if (credentials == null) {
      throw const ValidationException('Username and password are required');
    }

    final token = await _remoteDataSource.login(credentials);
    return token.toEntity();
  }

  @override
  Future<void> signOut() async {
    // Fake Store has no logout endpoint.
  }
}
