import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/entities/cart_params.dart';
import 'package:vyra/features/carts/domain/repositories/cart_repository.dart';

class UpdateCartUseCase implements UseCase<Cart, CartWriteParams> {
  const UpdateCartUseCase(this._repository);

  final CartRepository _repository;

  @override
  Future<Either<Failure, Cart>> call(CartWriteParams params) {
    return _repository.updateCart(params);
  }
}
