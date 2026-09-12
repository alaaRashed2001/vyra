import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_query_params.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts(ProductQueryParams params);

  Future<Either<Failure, Product>> getProductById(int id);

  Future<Either<Failure, List<String>>> getCategories();

  Future<Either<Failure, List<Product>>> getProductsByCategory(String category);
}
