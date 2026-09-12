import 'package:equatable/equatable.dart';
import 'package:vyra/features/users/domain/entities/user.dart';

class UserWriteParams extends Equatable {
  const UserWriteParams({
    required this.email,
    required this.username,
    required this.password,
    required this.name,
    required this.address,
    required this.phone,
    this.id,
  });

  final int? id;
  final String email;
  final String username;
  final String password;
  final UserName name;
  final UserAddress address;
  final String phone;

  @override
  List<Object?> get props => [
    id,
    email,
    username,
    password,
    name,
    address,
    phone,
  ];
}
