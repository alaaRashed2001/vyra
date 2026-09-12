import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_query_params.dart';
import 'package:vyra/features/products/domain/usecases/get_products_usecase.dart';

class ResolveCartProductsUseCase
    implements UseCase<Map<int, Product>, NoParams> {
  const ResolveCartProductsUseCase(this._getProductsUseCase);

  final GetProductsUseCase _getProductsUseCase;

  @override
  Future<Either<Failure, Map<int, Product>>> call(NoParams params) async {
    final result = await _getProductsUseCase(const ProductQueryParams());
    return result.map((products) {
      return {for (final product in products) product.id: product};
    });
  }
}
