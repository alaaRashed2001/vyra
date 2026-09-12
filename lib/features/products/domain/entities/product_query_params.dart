import 'package:equatable/equatable.dart';

class ProductQueryParams extends Equatable {
  const ProductQueryParams({this.limit, this.sort});

  final int? limit;
  final String? sort;

  @override
  List<Object?> get props => [limit, sort];
}

class CategoryParams extends Equatable {
  const CategoryParams(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}
