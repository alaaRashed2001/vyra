import 'package:equatable/equatable.dart';

class AuthCredentials extends Equatable {
  const AuthCredentials({required this.username, required this.password});

  /// Sent as Fake Store's `username` field. Callers may pass a username or email.
  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];
}
