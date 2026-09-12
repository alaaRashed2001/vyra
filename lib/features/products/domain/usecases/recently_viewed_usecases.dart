import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/repositories/recently_viewed_repository.dart';

class GetRecentlyViewedIdsUseCase implements UseCase<List<int>, NoParams> {
  const GetRecentlyViewedIdsUseCase(this._repository);

  final RecentlyViewedRepository _repository;

  @override
  Future<Either<Failure, List<int>>> call(NoParams params) async {
    return Right(await _repository.getIds());
  }
}

class AddRecentlyViewedUseCase implements UseCase<List<int>, IdParams> {
  const AddRecentlyViewedUseCase(this._repository);

  final RecentlyViewedRepository _repository;

  @override
  Future<Either<Failure, List<int>>> call(IdParams params) async {
    await _repository.add(params.id);
    return Right(await _repository.getIds());
  }
}
