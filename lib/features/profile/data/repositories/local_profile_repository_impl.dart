import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/profile/domain/entities/local_profile_override.dart';
import 'package:vyra/features/profile/domain/repositories/local_profile_repository.dart';

class LocalProfileRepositoryImpl implements LocalProfileRepository {
  const LocalProfileRepositoryImpl(this._localStorage);

  final LocalStorage _localStorage;

  @override
  Future<Either<Failure, LocalProfileOverride>> getOverride(String key) async {
    try {
      final raw = await _localStorage.readString(
        '${StorageKeys.localProfilePrefix}$key',
      );
      if (raw == null || raw.isEmpty) {
        return const Right(LocalProfileOverride());
      }
      return Right(
        LocalProfileOverride.fromJson(JsonParser.asMap(jsonDecode(raw))),
      );
    } catch (_) {
      return const Right(LocalProfileOverride());
    }
  }

  @override
  Future<Either<Failure, Unit>> saveOverride({
    required String key,
    required LocalProfileOverride override,
  }) async {
    try {
      await _localStorage.writeString(
        '${StorageKeys.localProfilePrefix}$key',
        jsonEncode(override.toJson()),
      );
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure());
    }
  }
}
