import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/entities/cart_item.dart';
import 'package:vyra/features/carts/domain/entities/cart_line.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';
import 'package:vyra/features/products/domain/entities/product.dart';

class CartCalculator {
  CartCalculator._();

  static List<CartItem> mergeItems(List<CartItem> items) {
    final quantities = <int, int>{};
    for (final item in items) {
      if (item.quantity <= 0) continue;
      quantities.update(
        item.productId,
        (value) => value + item.quantity,
        ifAbsent: () => item.quantity,
      );
    }
    return [
      for (final entry in quantities.entries)
        CartItem(productId: entry.key, quantity: entry.value),
    ];
  }

  static CartTotals totalsFrom(List<CartLine> lines) {
    final subtotal = lines.fold<double>(0, (sum, line) => sum + line.lineTotal);
    final totalItems = lines.fold<int>(0, (sum, line) => sum + line.quantity);
    return CartTotals(
      totalItems: totalItems,
      uniqueProducts: lines.length,
      subtotal: subtotal,
      estimatedTotal: subtotal,
    );
  }

  static CartSnapshot snapshot({
    required Cart cart,
    required Map<int, Product> products,
  }) {
    final merged = mergeItems(cart.products);
    final lines = [
      for (final item in merged)
        CartLine(item: item, product: products[item.productId]),
    ];
    return CartSnapshot(
      cart: cart.copyWith(products: merged),
      lines: lines,
      totals: totalsFrom(lines),
    );
  }

  static Cart withQuantity({
    required Cart cart,
    required int productId,
    required int quantity,
  }) {
    final next = [
      for (final item in mergeItems(cart.products))
        if (item.productId != productId) item,
    ];
    if (quantity > 0) {
      next.add(CartItem(productId: productId, quantity: quantity));
    }
    return cart.copyWith(date: DateTime.now(), products: next);
  }

  static Cart withoutProduct({required Cart cart, required int productId}) {
    return cart.copyWith(
      date: DateTime.now(),
      products: [
        for (final item in mergeItems(cart.products))
          if (item.productId != productId) item,
      ],
    );
  }
}
