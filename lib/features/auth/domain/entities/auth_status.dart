import 'package:equatable/equatable.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';

class AuthStatus extends Equatable {
  const AuthStatus({
    required this.isAuthenticated,
    this.session,
    this.requiresBiometricUnlock = false,
  });

  const AuthStatus.unauthenticated()
    : isAuthenticated = false,
      session = null,
      requiresBiometricUnlock = false;

  final bool isAuthenticated;
  final AuthSession? session;
  final bool requiresBiometricUnlock;

  @override
  List<Object?> get props => [
    isAuthenticated,
    session,
    requiresBiometricUnlock,
  ];
}
