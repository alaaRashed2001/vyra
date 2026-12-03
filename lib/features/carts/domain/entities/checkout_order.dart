import 'package:equatable/equatable.dart';
import 'package:vyra/features/carts/domain/entities/cart_line.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';
import 'package:vyra/features/carts/domain/entities/payment_info.dart';
import 'package:vyra/features/carts/domain/entities/shipping_info.dart';

class CheckoutRequest extends Equatable {
  const CheckoutRequest({
    required this.snapshot,
    required this.shipping,
    required this.payment,
  });

  final CartSnapshot snapshot;
  final ShippingInfo shipping;
  final PaymentInfo payment;

  @override
  List<Object?> get props => [snapshot, shipping, payment];
}

class CheckoutOrder extends Equatable {
  const CheckoutOrder({
    required this.reference,
    required this.shipping,
    required this.paymentLabel,
    required this.lines,
    required this.totals,
    required this.placedAt,
  });

  final String reference;
  final ShippingInfo shipping;

  /// Masked card description only (e.g. `Card •••• 4242`).
  final String paymentLabel;
  final List<CartLine> lines;
  final CartTotals totals;
  final DateTime placedAt;

  @override
  List<Object?> get props => [
    reference,
    shipping,
    paymentLabel,
    lines,
    totals,
    placedAt,
  ];
}
