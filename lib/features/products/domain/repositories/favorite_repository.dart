import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';

abstract class FavoriteRepository {
  Future<Either<Failure, Set<int>>> getFavoriteIds();

  Future<Either<Failure, Set<int>>> toggleFavorite(int productId);
}
