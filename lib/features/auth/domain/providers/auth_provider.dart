import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';

/// Strategy for obtaining an [AuthSession].
///
/// Implementations are independent of Fake Store unless they explicitly
/// target `POST /auth/login`. Providers can be registered or removed
/// without changing authentication use cases.
abstract class AuthProvider {
  AuthProviderType get type;

  bool get isConfigured => true;

  Future<AuthSession> authenticate({AuthCredentials? credentials});

  Future<void> signOut();
}
