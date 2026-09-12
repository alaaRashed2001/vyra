import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';

/// Every use case is a single callable class: one public method (`call`),
/// one input type, one output type. `Output` is what you get back on
/// success, `Params` is what the use case needs to run.
abstract class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}

/// Use for use cases that don't need any input (e.g. "get the list of
/// governorates").
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}

class IdParams extends Equatable {
  const IdParams(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
