import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_query_params.dart';
import 'package:vyra/features/products/domain/repositories/product_repository.dart';

class GetProductsByCategoryUseCase
    implements UseCase<List<Product>, CategoryParams> {
  const GetProductsByCategoryUseCase(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, List<Product>>> call(CategoryParams params) {
    return _repository.getProductsByCategory(params.category);
  }
}
