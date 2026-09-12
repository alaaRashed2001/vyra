import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/repositories/cart_repository.dart';

class GetUserCartsUseCase implements UseCase<List<Cart>, IdParams> {
  const GetUserCartsUseCase(this._repository);

  final CartRepository _repository;

  @override
  Future<Either<Failure, List<Cart>>> call(IdParams params) {
    return _repository.getUserCarts(params.id);
  }
}
