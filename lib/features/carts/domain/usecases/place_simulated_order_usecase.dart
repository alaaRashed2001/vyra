import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/carts/domain/checkout/checkout_processor.dart';
import 'package:vyra/features/carts/domain/entities/checkout_order.dart';

class PlaceSimulatedOrderUseCase
    implements UseCase<CheckoutOrder, CheckoutRequest> {
  const PlaceSimulatedOrderUseCase(this._processor);

  final CheckoutProcessor _processor;

  @override
  Future<Either<Failure, CheckoutOrder>> call(CheckoutRequest params) {
    return _processor.process(params);
  }
}
