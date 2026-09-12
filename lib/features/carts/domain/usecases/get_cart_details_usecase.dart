import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/repositories/cart_repository.dart';

class GetCartDetailsUseCase implements UseCase<Cart, IdParams> {
  const GetCartDetailsUseCase(this._repository);

  final CartRepository _repository;

  @override
  Future<Either<Failure, Cart>> call(IdParams params) {
    return _repository.getCartById(params.id);
  }
}
