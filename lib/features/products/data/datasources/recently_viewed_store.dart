import 'dart:convert';

import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/products/domain/repositories/recently_viewed_repository.dart';

class RecentlyViewedStoreImpl implements RecentlyViewedRepository {
  const RecentlyViewedStoreImpl(this._localStorage);

  final LocalStorage _localStorage;
  static const int _limit = 12;

  @override
  Future<List<int>> getIds() async {
    final raw = await _localStorage.readString(
      StorageKeys.recentlyViewedProductIds,
    );
    if (raw == null || raw.isEmpty) return const [];
    try {
      return JsonParser.asList(jsonDecode(raw)).map(JsonParser.asInt).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> add(int productId) async {
    final ids = [...await getIds()]..remove(productId);
    ids.insert(0, productId);
    await _localStorage.writeString(
      StorageKeys.recentlyViewedProductIds,
      jsonEncode(ids.take(_limit).toList()),
    );
  }
}
