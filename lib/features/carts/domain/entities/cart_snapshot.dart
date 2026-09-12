import 'package:equatable/equatable.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/entities/cart_line.dart';

class CartSnapshot extends Equatable {
  const CartSnapshot({
    required this.cart,
    required this.lines,
    required this.totals,
  });

  factory CartSnapshot.empty({required int userId}) {
    return CartSnapshot(
      cart: Cart.empty(userId: userId),
      lines: const [],
      totals: CartTotals.zero(),
    );
  }

  final Cart cart;
  final List<CartLine> lines;
  final CartTotals totals;

  bool get isEmpty => lines.isEmpty;

  @override
  List<Object?> get props => [cart, lines, totals];
}
