import 'dart:convert';

import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/products/data/models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);

  Future<List<ProductModel>> getCachedProducts();

  Future<void> cacheProduct(ProductModel product);

  Future<void> mergeProducts(List<ProductModel> products);

  Future<void> cacheCategories(List<String> categories);

  Future<List<String>> getCachedCategories();

  Future<Set<int>> getFavoriteIds();

  Future<void> saveFavoriteIds(Set<int> ids);
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  const ProductLocalDataSourceImpl(this._localStorage);

  final LocalStorage _localStorage;

  @override
  Future<void> cacheProducts(List<ProductModel> products) {
    return _localStorage.writeString(
      StorageKeys.cachedProducts,
      jsonEncode(products.map((product) => product.toJson()).toList()),
    );
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    final raw = await _localStorage.readString(StorageKeys.cachedProducts);
    if (raw == null || raw.isEmpty) {
      throw const CacheException();
    }

    try {
      return JsonParser.asList(jsonDecode(raw))
          .whereType<Map>()
          .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<void> cacheProduct(ProductModel product) {
    return mergeProducts([product]);
  }

  @override
  Future<void> mergeProducts(List<ProductModel> products) async {
    List<ProductModel> cached = const [];
    try {
      cached = await getCachedProducts();
    } on CacheException {
      cached = const [];
    }

    final byId = {for (final item in cached) item.id: item};
    for (final product in products) {
      byId[product.id] = product;
    }
    await cacheProducts(byId.values.toList());
  }

  @override
  Future<void> cacheCategories(List<String> categories) {
    return _localStorage.writeString(
      StorageKeys.cachedCategories,
      jsonEncode(categories),
    );
  }

  @override
  Future<List<String>> getCachedCategories() async {
    final raw = await _localStorage.readString(StorageKeys.cachedCategories);
    if (raw == null || raw.isEmpty) {
      throw const CacheException();
    }

    try {
      return JsonParser.asList(
        jsonDecode(raw),
      ).map(JsonParser.asString).toList();
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<Set<int>> getFavoriteIds() async {
    final raw = await _localStorage.readString(StorageKeys.cachedFavoriteIds);
    if (raw == null || raw.isEmpty) {
      return <int>{};
    }

    try {
      return JsonParser.asList(jsonDecode(raw)).map(JsonParser.asInt).toSet();
    } catch (_) {
      return <int>{};
    }
  }

  @override
  Future<void> saveFavoriteIds(Set<int> ids) {
    return _localStorage.writeString(
      StorageKeys.cachedFavoriteIds,
      jsonEncode(ids.toList()),
    );
  }
}
