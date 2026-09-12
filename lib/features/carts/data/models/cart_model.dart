import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/features/carts/data/models/cart_item_model.dart';
import 'package:vyra/features/carts/domain/entities/cart.dart';
import 'package:vyra/features/carts/domain/entities/cart_params.dart';

class CartModel {
  const CartModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.products,
  });

  final int id;
  final int userId;
  final DateTime date;
  final List<CartItemModel> products;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: JsonParser.asInt(json['id']),
      userId: JsonParser.asInt(json['userId']),
      date:
          JsonParser.asDateTime(json['date']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      products: JsonParser.asList(json['products'])
          .whereType<Map>()
          .map(
            (item) => CartItemModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }

  factory CartModel.fromEntity(Cart entity) {
    return CartModel(
      id: entity.id,
      userId: entity.userId,
      date: entity.date,
      products: entity.products.map(CartItemModel.fromEntity).toList(),
    );
  }

  factory CartModel.fromWriteParams(CartWriteParams params) {
    return CartModel(
      id: params.id ?? 0,
      userId: params.userId,
      date: params.date,
      products: params.products.map(CartItemModel.fromEntity).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'date': date.toIso8601String(),
    'products': products.map((item) => item.toJson()).toList(),
  };

  Map<String, dynamic> toWriteJson() => {
    'userId': userId,
    'date': date.toIso8601String(),
    'products': products.map((item) => item.toJson()).toList(),
  };

  Cart toEntity() {
    return Cart(
      id: id,
      userId: userId,
      date: date,
      products: products.map((item) => item.toEntity()).toList(),
    );
  }
}
