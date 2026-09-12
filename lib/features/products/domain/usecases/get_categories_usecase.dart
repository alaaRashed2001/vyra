import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/repositories/product_repository.dart';

class GetCategoriesUseCase implements UseCase<List<String>, NoParams> {
  const GetCategoriesUseCase(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, List<String>>> call(NoParams params) {
    return _repository.getCategories();
  }
}
