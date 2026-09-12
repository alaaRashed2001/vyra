import 'package:intl/intl.dart';
import 'package:vyra/core/constants/api_constants.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/response_parser.dart';
import 'package:vyra/features/carts/data/models/cart_model.dart';
import 'package:vyra/features/carts/domain/entities/cart_params.dart';

abstract class CartRemoteDataSource {
  Future<List<CartModel>> getCarts(CartQueryParams params);

  Future<CartModel> getCartById(int id);

  Future<List<CartModel>> getUserCarts(int userId);

  Future<CartModel> addCart(CartWriteParams params);

  Future<CartModel> updateCart(CartWriteParams params);

  Future<CartModel> deleteCart(int id);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  const CartRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  Future<List<CartModel>> getCarts(CartQueryParams params) async {
    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.carts,
      queryParameters: {
        if (params.limit != null) 'limit': params.limit,
        if (params.sort != null) 'sort': params.sort,
        if (params.startDate != null)
          'startdate': _dateFormat.format(params.startDate!),
        if (params.endDate != null)
          'enddate': _dateFormat.format(params.endDate!),
      },
    );
    return _mapCarts(response.data);
  }

  @override
  Future<CartModel> getCartById(int id) async {
    final response = await _apiClient.get<dynamic>(ApiEndpoints.cart(id));
    return CartModel.fromJson(ResponseParser.object(response.data));
  }

  @override
  Future<List<CartModel>> getUserCarts(int userId) async {
    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.userCarts(userId),
    );
    return _mapCarts(response.data);
  }

  @override
  Future<CartModel> addCart(CartWriteParams params) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.carts,
      data: CartModel.fromWriteParams(params).toWriteJson(),
    );
    return CartModel.fromJson(ResponseParser.object(response.data));
  }

  @override
  Future<CartModel> updateCart(CartWriteParams params) async {
    final cartId = params.id;
    if (cartId == null) {
      throw const ValidationException('Cart id is required for update');
    }

    final response = await _apiClient.put<dynamic>(
      ApiEndpoints.cart(cartId),
      data: CartModel.fromWriteParams(params).toWriteJson(),
    );
    return CartModel.fromJson(ResponseParser.object(response.data));
  }

  @override
  Future<CartModel> deleteCart(int id) async {
    final response = await _apiClient.delete<dynamic>(ApiEndpoints.cart(id));
    return CartModel.fromJson(ResponseParser.object(response.data));
  }

  List<CartModel> _mapCarts(dynamic data) {
    return ResponseParser.objectList(data).map(CartModel.fromJson).toList();
  }
}
