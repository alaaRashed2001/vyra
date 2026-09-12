import 'package:equatable/equatable.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.token,
    required this.provider,
    this.userId,
    this.email,
    this.displayName,
    this.photoUrl,
    this.biometricEnabled = false,
  });

  final String token;
  final AuthProviderType provider;
  final int? userId;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool biometricEnabled;

  bool get isAuthenticated => token.isNotEmpty;

  AuthSession copyWith({
    String? token,
    AuthProviderType? provider,
    int? userId,
    String? email,
    String? displayName,
    String? photoUrl,
    bool? biometricEnabled,
  }) {
    return AuthSession(
      token: token ?? this.token,
      provider: provider ?? this.provider,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }

  @override
  List<Object?> get props => [
    token,
    provider,
    userId,
    email,
    displayName,
    photoUrl,
    biometricEnabled,
  ];
}
