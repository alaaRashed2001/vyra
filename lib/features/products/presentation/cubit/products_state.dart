import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_sort.dart';

sealed class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

final class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsLoaded extends ProductsState {
  const ProductsLoaded({
    required this.products,
    required this.categories,
    required this.sort,
    required this.isGrid,
    required this.hasMore,
    this.selectedCategory,
    this.searchQuery = '',
    this.totalCount = 0,
    this.isRefreshing = false,
    this.isLoadingMore = false,
  });

  final List<Product> products;
  final List<String> categories;
  final String? selectedCategory;
  final String searchQuery;
  final ProductSort sort;
  final bool isGrid;
  final bool hasMore;
  final int totalCount;
  final bool isRefreshing;
  final bool isLoadingMore;

  bool get isEmpty => products.isEmpty && searchQuery.isEmpty;

  bool get hasNoSearchResults => products.isEmpty && searchQuery.isNotEmpty;

  ProductsLoaded copyWith({
    List<Product>? products,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    ProductSort? sort,
    bool? isGrid,
    bool? hasMore,
    int? totalCount,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool clearCategory = false,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategory: clearCategory
          ? null
          : selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      sort: sort ?? this.sort,
      isGrid: isGrid ?? this.isGrid,
      hasMore: hasMore ?? this.hasMore,
      totalCount: totalCount ?? this.totalCount,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    products,
    categories,
    selectedCategory,
    searchQuery,
    sort,
    isGrid,
    hasMore,
    totalCount,
    isRefreshing,
    isLoadingMore,
  ];
}

final class ProductsFailure extends ProductsState {
  const ProductsFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
