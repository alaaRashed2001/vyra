import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/carts/domain/entities/cart_snapshot.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

final class CartInitial extends CartState {
  const CartInitial();
}

final class CartLoading extends CartState {
  const CartLoading();
}

final class CartLoaded extends CartState {
  const CartLoaded({
    required this.snapshot,
    this.isRefreshing = false,
    this.isSyncing = false,
    this.notice,
  });

  final CartSnapshot snapshot;
  final bool isRefreshing;
  final bool isSyncing;
  final String? notice;

  bool get isEmpty => snapshot.isEmpty;

  CartLoaded copyWith({
    CartSnapshot? snapshot,
    bool? isRefreshing,
    bool? isSyncing,
    String? notice,
    bool clearNotice = false,
  }) {
    return CartLoaded(
      snapshot: snapshot ?? this.snapshot,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isSyncing: isSyncing ?? this.isSyncing,
      notice: clearNotice ? null : notice ?? this.notice,
    );
  }

  @override
  List<Object?> get props => [snapshot, isRefreshing, isSyncing, notice];
}

final class CartFailure extends CartState {
  const CartFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
