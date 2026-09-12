import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/storage/token_storage.dart';

class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage(this._secureStorage);

  final FlutterSecureStorage _secureStorage;

  @override
  Future<void> saveToken(String token) {
    return _secureStorage.write(key: StorageKeys.authToken, value: token);
  }

  @override
  Future<String?> readToken() {
    return _secureStorage.read(key: StorageKeys.authToken);
  }

  @override
  Future<void> clearToken() {
    return _secureStorage.delete(key: StorageKeys.authToken);
  }
}
