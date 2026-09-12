import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/profile/domain/entities/local_profile_override.dart';

abstract class LocalProfileRepository {
  Future<Either<Failure, LocalProfileOverride>> getOverride(String key);

  Future<Either<Failure, Unit>> saveOverride({
    required String key,
    required LocalProfileOverride override,
  });
}
