import 'dart:convert';

import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/users/data/models/user_model.dart';

abstract class UserLocalDataSource {
  Future<void> cacheUsers(List<UserModel> users);

  Future<List<UserModel>> getCachedUsers();

  Future<void> cacheUser(UserModel user);

  Future<UserModel?> getUserById(int id);
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  const UserLocalDataSourceImpl(this._localStorage);

  final LocalStorage _localStorage;

  @override
  Future<void> cacheUsers(List<UserModel> users) {
    return _localStorage.writeString(
      StorageKeys.cachedUsers,
      jsonEncode(users.map((user) => user.toJson()).toList()),
    );
  }

  @override
  Future<List<UserModel>> getCachedUsers() async {
    final raw = await _localStorage.readString(StorageKeys.cachedUsers);
    if (raw == null || raw.isEmpty) {
      throw const CacheException();
    }

    try {
      return JsonParser.asList(jsonDecode(raw))
          .whereType<Map>()
          .map((item) => UserModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    List<UserModel> cached = const [];
    try {
      cached = await getCachedUsers();
    } on CacheException {
      cached = const [];
    }
    final byId = {for (final item in cached) item.id: item};
    byId[user.id] = user;
    await cacheUsers(byId.values.toList());
  }

  @override
  Future<UserModel?> getUserById(int id) async {
    try {
      final cached = await getCachedUsers();
      for (final user in cached) {
        if (user.id == id) return user;
      }
      return null;
    } on CacheException {
      return null;
    }
  }
}
