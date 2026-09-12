import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({required this.productId, required this.quantity});

  final int productId;
  final int quantity;

  CartItem copyWith({int? productId, int? quantity}) {
    return CartItem(
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [productId, quantity];
}
