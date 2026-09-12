import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/home/domain/entities/home_catalog.dart';
import 'package:vyra/features/products/domain/entities/product_query_params.dart';
import 'package:vyra/features/products/domain/repositories/product_repository.dart';
import 'package:dartz/dartz.dart';

class HomeCatalogParams {
  const HomeCatalogParams({
    this.recentlyViewedIds = const [],
    this.favoriteIds = const {},
    this.query = '',
  });

  final List<int> recentlyViewedIds;
  final Set<int> favoriteIds;
  final String query;
}

class GetHomeCatalogUseCase implements UseCase<HomeCatalog, HomeCatalogParams> {
  const GetHomeCatalogUseCase(this._productRepository);

  final ProductRepository _productRepository;

  @override
  Future<Either<Failure, HomeCatalog>> call(HomeCatalogParams params) async {
    final categoriesResult = await _productRepository.getCategories();
    final productsResult = await _productRepository.getProducts(
      const ProductQueryParams(),
    );

    return categoriesResult.fold((failure) => Left(failure), (categories) {
      return productsResult.fold((failure) => Left(failure), (products) {
        return Right(
          HomeCatalogComposer.compose(
            products: products,
            categories: categories,
            recentlyViewedIds: params.recentlyViewedIds,
            favoriteIds: params.favoriteIds,
            query: params.query,
          ),
        );
      });
    });
  }
}
