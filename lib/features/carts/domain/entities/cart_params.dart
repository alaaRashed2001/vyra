import 'package:equatable/equatable.dart';
import 'package:vyra/features/carts/domain/entities/cart_item.dart';

class CartQueryParams extends Equatable {
  const CartQueryParams({this.limit, this.sort, this.startDate, this.endDate});

  final int? limit;
  final String? sort;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  List<Object?> get props => [limit, sort, startDate, endDate];
}

class CartWriteParams extends Equatable {
  const CartWriteParams({
    required this.userId,
    required this.date,
    required this.products,
    this.id,
  });

  final int? id;
  final int userId;
  final DateTime date;
  final List<CartItem> products;

  @override
  List<Object?> get props => [id, userId, date, products];
}
