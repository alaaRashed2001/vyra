import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/entities/cart_params.dart';
import 'package:vyra/features/carts/domain/repositories/cart_repository.dart';

class GetCartsUseCase implements UseCase<List<Cart>, CartQueryParams> {
  const GetCartsUseCase(this._repository);

  final CartRepository _repository;

  @override
  Future<Either<Failure, List<Cart>>> call(CartQueryParams params) {
    return _repository.getCarts(params);
  }
}
