import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/repositories/favorite_repository.dart';

class GetFavoriteIdsUseCase implements UseCase<Set<int>, NoParams> {
  const GetFavoriteIdsUseCase(this._repository);

  final FavoriteRepository _repository;

  @override
  Future<Either<Failure, Set<int>>> call(NoParams params) {
    return _repository.getFavoriteIds();
  }
}
