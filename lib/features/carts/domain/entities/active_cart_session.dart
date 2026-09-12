import 'package:equatable/equatable.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';

class ActiveCartSession extends Equatable {
  const ActiveCartSession({required this.cart, required this.locallyModified});

  final Cart cart;
  final bool locallyModified;

  @override
  List<Object?> get props => [cart, locallyModified];
}
