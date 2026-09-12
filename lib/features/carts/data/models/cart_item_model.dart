import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/features/carts/domain/entities/cart_item.dart';

class CartItemModel {
  const CartItemModel({required this.productId, required this.quantity});

  final int productId;
  final int quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: JsonParser.asInt(json['productId'] ?? json['id']),
      quantity: JsonParser.asInt(json['quantity'], fallback: 1),
    );
  }

  factory CartItemModel.fromEntity(CartItem entity) {
    return CartItemModel(
      productId: entity.productId,
      quantity: entity.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'quantity': quantity,
  };

  CartItem toEntity() => CartItem(productId: productId, quantity: quantity);
}
