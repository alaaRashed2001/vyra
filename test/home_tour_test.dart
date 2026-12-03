import 'package:flutter_test/flutter_test.dart';
import 'package:vyra/core/di/injection_container.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/home/presentation/widgets/home_tour.dart';

class _MemoryStorage implements LocalStorage {
  final _bools = <String, bool>{};
  @override
  Future<bool?> readBool(String key) async => _bools[key];
  @override
  Future<void> writeBool(String key, bool value) async => _bools[key] = value;
  @override
  Future<void> delete(String key) async => _bools.remove(key);
  @override
  Future<String?> readString(String key) async => null;
  @override
  Future<void> writeString(String key, String value) async {}
  @override
  Future<void> clear() async => _bools.clear();
}

void main() {
  test('tour completion persists until explicitly reset', () async {
    sl.registerSingleton<LocalStorage>(_MemoryStorage());
    addTearDown(sl.reset);

    expect(await HomeTour.isCompleted(), isFalse);
    await HomeTour.markCompleted();
    expect(await HomeTour.isCompleted(), isTrue);
    await HomeTour.reset();
    expect(await HomeTour.isCompleted(), isFalse);
  });
}
