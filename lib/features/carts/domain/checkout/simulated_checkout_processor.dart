import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/carts/domain/checkout/checkout_processor.dart';
import 'package:vyra/features/carts/domain/entities/checkout_order.dart';

class SimulatedCheckoutProcessor implements CheckoutProcessor {
  const SimulatedCheckoutProcessor();

  @override
  Future<Either<Failure, CheckoutOrder>> process(
    CheckoutRequest request,
  ) async {
    if (request.snapshot.isEmpty) {
      return const Left(ValidationFailure('Your cart is empty'));
    }

    final shippingError = request.shipping.validationMessage;
    if (shippingError != null) {
      return Left(ValidationFailure(shippingError));
    }

    final paymentError = request.payment.validationMessage();
    if (paymentError != null) {
      return Left(ValidationFailure(paymentError));
    }

    return Right(
      CheckoutOrder(
        reference: 'VYRA-${DateTime.now().millisecondsSinceEpoch}',
        shipping: request.shipping,
        paymentLabel: request.payment.maskedLabel,
        lines: request.snapshot.lines,
        totals: request.snapshot.totals,
        placedAt: DateTime.now(),
      ),
    );
  }
}
