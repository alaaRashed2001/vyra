import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/carts/domain/entities/checkout_order.dart';

abstract class CheckoutProcessor {
  Future<Either<Failure, CheckoutOrder>> process(CheckoutRequest request);
}
