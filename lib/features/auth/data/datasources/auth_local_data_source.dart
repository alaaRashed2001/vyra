import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/core/storage/token_storage.dart';
import 'package:vyra/features/auth/data/models/auth_token_model.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheSession(AuthSession session);

  Future<AuthSession?> getCachedSession();

  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl({
    required TokenStorage tokenStorage,
    required FlutterSecureStorage secureStorage,
  }) : _tokenStorage = tokenStorage,
       _secureStorage = secureStorage;

  final TokenStorage _tokenStorage;
  final FlutterSecureStorage _secureStorage;

  @override
  Future<void> cacheSession(AuthSession session) async {
    final model = AuthSessionModel.fromEntity(session);
    await _tokenStorage.saveToken(session.token);
    await _secureStorage.write(
      key: StorageKeys.authSession,
      value: jsonEncode(model.toJson()),
    );
  }

  @override
  Future<AuthSession?> getCachedSession() async {
    try {
      final raw = await _secureStorage.read(key: StorageKeys.authSession);
      if (raw != null && raw.isNotEmpty) {
        final model = AuthSessionModel.fromJson(
          JsonParser.parseObject(jsonDecode(raw)),
        );
        if (model.token.isEmpty) return null;
        return model.toEntity();
      }

      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) return null;
      return AuthTokenModel(token: token).toEntity();
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<void> clearSession() async {
    await _tokenStorage.clearToken();
    await _secureStorage.delete(key: StorageKeys.authSession);
    await _secureStorage.delete(key: StorageKeys.authUserId);
  }
}
