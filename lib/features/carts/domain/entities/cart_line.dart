import 'package:equatable/equatable.dart';
import 'package:vyra/features/carts/domain/entities/cart_item.dart';
import 'package:vyra/features/products/domain/entities/product.dart';

class CartLine extends Equatable {
  const CartLine({required this.item, this.product});

  final CartItem item;
  final Product? product;

  int get productId => item.productId;

  int get quantity => item.quantity;

  bool get isResolved => product != null;

  String get title => product?.title ?? 'Product #$productId';

  String get imageUrl => product?.image ?? '';

  double get unitPrice => product?.price ?? 0;

  double get lineTotal => unitPrice * quantity;

  @override
  List<Object?> get props => [item, product];
}

class CartTotals extends Equatable {
  const CartTotals({
    required this.totalItems,
    required this.uniqueProducts,
    required this.subtotal,
    required this.estimatedTotal,
  });

  factory CartTotals.zero() {
    return const CartTotals(
      totalItems: 0,
      uniqueProducts: 0,
      subtotal: 0,
      estimatedTotal: 0,
    );
  }

  final int totalItems;
  final int uniqueProducts;
  final double subtotal;
  final double estimatedTotal;

  @override
  List<Object?> get props => [
    totalItems,
    uniqueProducts,
    subtotal,
    estimatedTotal,
  ];
}
