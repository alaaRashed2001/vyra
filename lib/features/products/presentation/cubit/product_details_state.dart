import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/products/domain/entities/product.dart';

sealed class ProductDetailsState extends Equatable {
  const ProductDetailsState();

  @override
  List<Object?> get props => [];
}

final class ProductDetailsInitial extends ProductDetailsState {
  const ProductDetailsInitial();
}

final class ProductDetailsLoading extends ProductDetailsState {
  const ProductDetailsLoading({this.preview});

  final Product? preview;

  @override
  List<Object?> get props => [preview];
}

final class ProductDetailsLoaded extends ProductDetailsState {
  const ProductDetailsLoaded(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

final class ProductDetailsFailure extends ProductDetailsState {
  const ProductDetailsFailure(this.failure, {this.preview});

  final Failure failure;
  final Product? preview;

  @override
  List<Object?> get props => [failure, preview];
}
