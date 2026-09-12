import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/users/domain/entities/user.dart';

sealed class UsersState extends Equatable {
  const UsersState();

  @override
  List<Object?> get props => [];
}

final class UsersInitial extends UsersState {
  const UsersInitial();
}

final class UsersLoading extends UsersState {
  const UsersLoading();
}

final class UsersLoaded extends UsersState {
  const UsersLoaded({
    required this.users,
    this.query = '',
    this.isRefreshing = false,
    this.notice,
  });

  final List<User> users;
  final String query;
  final bool isRefreshing;
  final String? notice;

  List<User> get visible {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return users;
    return users.where((user) {
      return user.username.toLowerCase().contains(normalized) ||
          user.email.toLowerCase().contains(normalized) ||
          user.name.fullName.toLowerCase().contains(normalized);
    }).toList();
  }

  @override
  List<Object?> get props => [users, query, isRefreshing, notice];
}

final class UsersFailure extends UsersState {
  const UsersFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
