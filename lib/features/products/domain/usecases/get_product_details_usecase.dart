import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/repositories/product_repository.dart';

class GetProductDetailsUseCase implements UseCase<Product, IdParams> {
  const GetProductDetailsUseCase(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> call(IdParams params) {
    return _repository.getProductById(params.id);
  }
}
