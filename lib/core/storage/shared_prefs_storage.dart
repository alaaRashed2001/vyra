import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyra/core/storage/local_storage.dart';

class SharedPrefsStorage implements LocalStorage {
  const SharedPrefsStorage(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> writeString(String key, String value) {
    return _prefs.setString(key, value);
  }

  @override
  Future<String?> readString(String key) async {
    return _prefs.getString(key);
  }

  @override
  Future<void> writeBool(String key, bool value) {
    return _prefs.setBool(key, value);
  }

  @override
  Future<bool?> readBool(String key) async {
    return _prefs.getBool(key);
  }

  @override
  Future<void> delete(String key) {
    return _prefs.remove(key);
  }

  @override
  Future<void> clear() {
    return _prefs.clear();
  }
}
