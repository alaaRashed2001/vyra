import 'dart:convert';

import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/carts/data/models/cart_model.dart';

class ActiveCartCache {
  const ActiveCartCache({required this.cart, required this.locallyModified});

  final CartModel cart;
  final bool locallyModified;
}

abstract class CartLocalDataSource {
  Future<void> cacheUserCarts(int userId, List<CartModel> carts);

  Future<List<CartModel>> getCachedUserCarts(int userId);

  Future<void> saveActiveCart(ActiveCartCache cache);

  Future<ActiveCartCache?> getActiveCart(int userId);

  Future<void> clearActiveCart(int userId);
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  const CartLocalDataSourceImpl(this._localStorage);

  final LocalStorage _localStorage;

  @override
  Future<void> cacheUserCarts(int userId, List<CartModel> carts) {
    return _localStorage.writeString(
      '${StorageKeys.cachedUserCartsPrefix}$userId',
      jsonEncode(carts.map((cart) => cart.toJson()).toList()),
    );
  }

  @override
  Future<List<CartModel>> getCachedUserCarts(int userId) async {
    final raw = await _localStorage.readString(
      '${StorageKeys.cachedUserCartsPrefix}$userId',
    );
    if (raw == null || raw.isEmpty) {
      throw const CacheException();
    }

    try {
      return JsonParser.asList(jsonDecode(raw))
          .whereType<Map>()
          .map((item) => CartModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<void> saveActiveCart(ActiveCartCache cache) {
    return _localStorage.writeString(
      '${StorageKeys.activeCartPrefix}${cache.cart.userId}',
      jsonEncode({
        'locallyModified': cache.locallyModified,
        'cart': cache.cart.toJson(),
      }),
    );
  }

  @override
  Future<ActiveCartCache?> getActiveCart(int userId) async {
    final raw = await _localStorage.readString(
      '${StorageKeys.activeCartPrefix}$userId',
    );
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final json = JsonParser.asMap(jsonDecode(raw));
      return ActiveCartCache(
        cart: CartModel.fromJson(JsonParser.asMap(json['cart'])),
        locallyModified: json['locallyModified'] == true,
      );
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<void> clearActiveCart(int userId) {
    return _localStorage.delete('${StorageKeys.activeCartPrefix}$userId');
  }
}
