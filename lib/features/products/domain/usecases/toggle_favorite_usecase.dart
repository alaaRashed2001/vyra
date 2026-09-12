import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/repositories/favorite_repository.dart';

class ToggleFavoriteUseCase implements UseCase<Set<int>, IdParams> {
  const ToggleFavoriteUseCase(this._repository);

  final FavoriteRepository _repository;

  @override
  Future<Either<Failure, Set<int>>> call(IdParams params) {
    return _repository.toggleFavorite(params.id);
  }
}
