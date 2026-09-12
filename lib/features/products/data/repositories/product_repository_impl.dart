import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/exception_mapper.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/features/products/data/datasources/product_local_data_source.dart';
import 'package:vyra/features/products/data/datasources/product_remote_data_source.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_query_params.dart';
import 'package:vyra/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({
    required ProductRemoteDataSource remoteDataSource,
    required ProductLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _networkInfo = networkInfo;

  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<Product>>> getProducts(
    ProductQueryParams params,
  ) async {
    return _guard(() async {
      if (!await _networkInfo.isConnected) {
        return _cachedProducts();
      }

      final models = await _remoteDataSource.getProducts(params);
      await _localDataSource.cacheProducts(models);
      return Right(models.map((model) => model.toEntity()).toList());
    }, orElse: _cachedProducts);
  }

  @override
  Future<Either<Failure, Product>> getProductById(int id) async {
    return _guard(() async {
      if (!await _networkInfo.isConnected) {
        return _cachedProduct(id);
      }

      final model = await _remoteDataSource.getProductById(id);
      await _localDataSource.cacheProduct(model);
      return Right(model.toEntity());
    }, orElse: () => _cachedProduct(id));
  }

  @override
  Future<Either<Failure, List<String>>> getCategories() async {
    return _guard(() async {
      if (!await _networkInfo.isConnected) {
        return _cachedCategories();
      }

      final categories = await _remoteDataSource.getCategories();
      await _localDataSource.cacheCategories(categories);
      return Right(categories);
    }, orElse: _cachedCategories);
  }

  @override
  Future<Either<Failure, List<Product>>> getProductsByCategory(
    String category,
  ) async {
    return _guard(() async {
      if (!await _networkInfo.isConnected) {
        return _cachedProductsByCategory(category);
      }

      final models = await _remoteDataSource.getProductsByCategory(category);
      await _localDataSource.mergeProducts(models);
      return Right(models.map((model) => model.toEntity()).toList());
    }, orElse: () => _cachedProductsByCategory(category));
  }

  Future<Either<Failure, T>> _guard<T>(
    Future<Either<Failure, T>> Function() action, {
    required Future<Either<Failure, T>> Function() orElse,
  }) async {
    try {
      return await action();
    } on AppException catch (error) {
      final fallback = await orElse();
      if (fallback.isRight()) return fallback;
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  Future<Either<Failure, List<Product>>> _cachedProducts() async {
    try {
      final cached = await _localDataSource.getCachedProducts();
      return Right(cached.map((model) => model.toEntity()).toList());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    }
  }

  Future<Either<Failure, Product>> _cachedProduct(int id) async {
    try {
      final cached = await _localDataSource.getCachedProducts();
      final match = cached.where((model) => model.id == id);
      if (match.isEmpty) {
        return const Left(NotFoundFailure());
      }
      return Right(match.first.toEntity());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    }
  }

  Future<Either<Failure, List<String>>> _cachedCategories() async {
    try {
      return Right(await _localDataSource.getCachedCategories());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    }
  }

  Future<Either<Failure, List<Product>>> _cachedProductsByCategory(
    String category,
  ) async {
    try {
      final cached = await _localDataSource.getCachedProducts();
      return Right(
        cached
            .where((model) => model.category == category)
            .map((model) => model.toEntity())
            .toList(),
      );
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    }
  }
}
