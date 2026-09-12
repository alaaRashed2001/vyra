import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/exception_mapper.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/products/data/datasources/product_local_data_source.dart';
import 'package:vyra/features/products/domain/repositories/favorite_repository.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  const FavoriteRepositoryImpl(this._localDataSource);

  final ProductLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, Set<int>>> getFavoriteIds() async {
    try {
      return Right(await _localDataSource.getFavoriteIds());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Set<int>>> toggleFavorite(int productId) async {
    try {
      final ids = await _localDataSource.getFavoriteIds();
      if (ids.contains(productId)) {
        ids.remove(productId);
      } else {
        ids.add(productId);
      }
      await _localDataSource.saveFavoriteIds(ids);
      return Right(ids);
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Left(CacheFailure());
    }
  }
}
