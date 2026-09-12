import 'package:google_sign_in/google_sign_in.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/features/auth/data/config/oauth_config.dart';
import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/providers/auth_provider.dart';

class GoogleAuthProvider implements AuthProvider {
  GoogleAuthProvider({required OAuthConfig config, GoogleSignIn? googleSignIn})
    : _config = config,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final OAuthConfig _config;
  final GoogleSignIn _googleSignIn;
  bool _initialized = false;

  @override
  AuthProviderType get type => AuthProviderType.google;

  @override
  bool get isConfigured => _config.isGoogleConfigured;

  @override
  Future<AuthSession> authenticate({AuthCredentials? credentials}) async {
    try {
      await _ensureInitialized();
      final account = await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );

      var token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        final authorization = await account.authorizationClient
            .authorizationForScopes(const ['email', 'profile']);
        token = authorization?.accessToken;
      }

      if (token == null || token.isEmpty) {
        throw const AuthenticationException(
          'Google Sign-In did not return a token',
        );
      }

      return AuthSession(
        token: token,
        provider: AuthProviderType.google,
        email: account.email,
        displayName: account.displayName,
        photoUrl: account.photoUrl,
      );
    } on GoogleSignInException catch (error) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
          throw const AuthCancelledException();
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          throw const AuthProviderNotConfiguredException(
            'Google Sign-In is not configured',
          );
        default:
          throw AuthenticationException(
            error.description ?? 'Google Sign-In failed',
          );
      }
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await _googleSignIn.signOut();
    } catch (_) {
      // Local session is still cleared by the repository.
    }
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _googleSignIn.initialize(
      clientId: _config.googleClientId.isEmpty ? null : _config.googleClientId,
      serverClientId: _config.googleServerClientId.isEmpty
          ? null
          : _config.googleServerClientId,
    );
    _initialized = true;
  }
}
