import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/repositories/cart_repository.dart';

class GetUserCartUseCase implements UseCase<Cart, IdParams> {
  const GetUserCartUseCase(this._repository);

  final CartRepository _repository;

  @override
  Future<Either<Failure, Cart>> call(IdParams params) async {
    final result = await _repository.getUserCarts(params.id);
    return result.map((carts) {
      if (carts.isEmpty) {
        return Cart.empty(userId: params.id);
      }
      final sorted = [...carts]
        ..sort((left, right) => right.date.compareTo(left.date));
      return sorted.first;
    });
  }
}
