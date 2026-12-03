import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';
import 'package:vyra/features/carts/domain/entities/checkout_order.dart';
import 'package:vyra/features/carts/domain/entities/payment_info.dart';
import 'package:vyra/features/carts/domain/entities/shipping_info.dart';

enum CheckoutStep { review, shipping, payment, summary, success }

class CheckoutState extends Equatable {
  const CheckoutState({
    required this.snapshot,
    this.step = CheckoutStep.review,
    this.shipping = const ShippingInfo(),
    this.payment = const PaymentInfo(),
    this.isPrefilling = false,
    this.isSubmitting = false,
    this.fieldError,
    this.failure,
    this.order,
  });

  final CartSnapshot snapshot;
  final CheckoutStep step;
  final ShippingInfo shipping;
  final PaymentInfo payment;
  final bool isPrefilling;
  final bool isSubmitting;
  final String? fieldError;
  final Failure? failure;
  final CheckoutOrder? order;

  bool get canContinueFromReview => !snapshot.isEmpty;

  CheckoutState copyWith({
    CartSnapshot? snapshot,
    CheckoutStep? step,
    ShippingInfo? shipping,
    PaymentInfo? payment,
    bool? isPrefilling,
    bool? isSubmitting,
    String? fieldError,
    Failure? failure,
    CheckoutOrder? order,
    bool clearFieldError = false,
    bool clearFailure = false,
  }) {
    return CheckoutState(
      snapshot: snapshot ?? this.snapshot,
      step: step ?? this.step,
      shipping: shipping ?? this.shipping,
      payment: payment ?? this.payment,
      isPrefilling: isPrefilling ?? this.isPrefilling,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      fieldError: clearFieldError ? null : fieldError ?? this.fieldError,
      failure: clearFailure ? null : failure ?? this.failure,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [
    snapshot,
    step,
    shipping,
    payment,
    isPrefilling,
    isSubmitting,
    fieldError,
    failure,
    order,
  ];
}
