import 'package:equatable/equatable.dart';
import 'package:vyra/features/carts/domain/entities/cart_line.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';
import 'package:vyra/features/carts/domain/entities/shipping_info.dart';

class CheckoutRequest extends Equatable {
  const CheckoutRequest({required this.snapshot, required this.shipping});

  final CartSnapshot snapshot;
  final ShippingInfo shipping;

  @override
  List<Object?> get props => [snapshot, shipping];
}

class CheckoutOrder extends Equatable {
  const CheckoutOrder({
    required this.reference,
    required this.shipping,
    required this.lines,
    required this.totals,
    required this.placedAt,
  });

  final String reference;
  final ShippingInfo shipping;
  final List<CartLine> lines;
  final CartTotals totals;
  final DateTime placedAt;

  @override
  List<Object?> get props => [reference, shipping, lines, totals, placedAt];
}
