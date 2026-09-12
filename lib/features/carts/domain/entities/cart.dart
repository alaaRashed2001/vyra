import 'package:equatable/equatable.dart';
import 'package:vyra/features/carts/domain/entities/cart_item.dart';

class Cart extends Equatable {
  const Cart({
    required this.id,
    required this.userId,
    required this.date,
    required this.products,
  });

  factory Cart.empty({required int userId}) {
    return Cart(
      id: 0,
      userId: userId,
      date: DateTime.now(),
      products: const [],
    );
  }

  final int id;
  final int userId;
  final DateTime date;
  final List<CartItem> products;

  bool get isRemote => id > 0;

  bool get isEmpty => products.isEmpty;

  Cart copyWith({
    int? id,
    int? userId,
    DateTime? date,
    List<CartItem>? products,
  }) {
    return Cart(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      products: products ?? this.products,
    );
  }

  @override
  List<Object?> get props => [id, userId, date, products];
}
