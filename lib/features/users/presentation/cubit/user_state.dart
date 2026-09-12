import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/users/domain/entities/user.dart';

sealed class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

final class UserInitial extends UserState {
  const UserInitial();
}

final class UserLoading extends UserState {
  const UserLoading({this.preview});

  final User? preview;

  @override
  List<Object?> get props => [preview];
}

final class UserLoaded extends UserState {
  const UserLoaded(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class UserFailure extends UserState {
  const UserFailure(this.failure, {this.preview});

  final Failure failure;
  final User? preview;

  @override
  List<Object?> get props => [failure, preview];
}
