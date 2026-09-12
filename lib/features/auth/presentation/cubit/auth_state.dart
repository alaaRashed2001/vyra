import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  bool get isAuthenticated => this is Authenticated;

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class Authenticated extends AuthState {
  const Authenticated(this.session);

  final AuthSession session;

  @override
  List<Object?> get props => [session];
}

final class AuthLocked extends AuthState {
  const AuthLocked(this.session);

  final AuthSession session;

  @override
  List<Object?> get props => [session];
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

final class AuthFailureState extends AuthState {
  const AuthFailureState(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
