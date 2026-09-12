import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_catalog.dart';
import 'package:vyra/features/products/domain/entities/product_query_params.dart';
import 'package:vyra/features/products/domain/entities/product_sort.dart';
import 'package:vyra/features/products/domain/usecases/get_categories_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_products_by_category_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_products_usecase.dart';
import 'package:vyra/features/products/presentation/cubit/products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({
    required GetProductsUseCase getProductsUseCase,
    required GetCategoriesUseCase getCategoriesUseCase,
    required GetProductsByCategoryUseCase getProductsByCategoryUseCase,
  }) : _getProductsUseCase = getProductsUseCase,
       _getCategoriesUseCase = getCategoriesUseCase,
       _getProductsByCategoryUseCase = getProductsByCategoryUseCase,
       super(const ProductsInitial());

  static const int pageSize = 8;

  final GetProductsUseCase _getProductsUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final GetProductsByCategoryUseCase _getProductsByCategoryUseCase;

  List<Product> _source = const [];
  List<String> _categories = const [];
  String? _selectedCategory;
  String _searchQuery = '';
  ProductSort _sort = ProductSort.titleAsc;
  bool _isGrid = true;
  int _visibleCount = pageSize;
  Timer? _searchDebounce;

  Future<void> load() {
    return _fetch(showFullLoading: true);
  }

  Future<void> retry() => load();

  Future<void> refresh() {
    return _fetch(showFullLoading: false);
  }

  Future<void> selectCategory(String? category) async {
    if (_selectedCategory == category && state is ProductsLoaded) {
      return;
    }
    _selectedCategory = category;
    _visibleCount = pageSize;
    await _fetch(showFullLoading: true);
  }

  void search(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 280), () {
      if (isClosed) return;
      _searchQuery = query;
      _visibleCount = pageSize;
      _emitLoaded();
    });
  }

  void changeSort(ProductSort sort) {
    _sort = sort;
    _visibleCount = pageSize;
    _emitLoaded();
  }

  void toggleLayout() {
    _isGrid = !_isGrid;
    _emitLoaded();
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductsLoaded ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (isClosed) return;
    _visibleCount += pageSize;
    _emitLoaded();
  }

  Future<void> _fetch({required bool showFullLoading}) async {
    if (showFullLoading) {
      emit(const ProductsLoading());
    } else if (state is ProductsLoaded) {
      emit((state as ProductsLoaded).copyWith(isRefreshing: true));
    }

    final categoriesResult = await _getCategoriesUseCase(const NoParams());
    if (isClosed) return;
    _categories = categoriesResult.fold((_) => _categories, (value) => value);

    final productsResult = _selectedCategory == null
        ? await _getProductsUseCase(const ProductQueryParams())
        : await _getProductsByCategoryUseCase(
            CategoryParams(_selectedCategory!),
          );
    if (isClosed) return;

    productsResult.fold(
      (failure) {
        if (showFullLoading || _source.isEmpty) {
          emit(ProductsFailure(failure));
        } else {
          _emitLoaded();
        }
      },
      (products) {
        _source = products;
        _visibleCount = pageSize;
        _emitLoaded();
      },
    );
  }

  void _emitLoaded() {
    if (isClosed) return;
    final filtered = ProductCatalog.apply(
      products: _source,
      query: _searchQuery,
      sort: _sort,
    );
    final visible = filtered.take(_visibleCount).toList();

    emit(
      ProductsLoaded(
        products: visible,
        categories: _categories,
        selectedCategory: _selectedCategory,
        searchQuery: _searchQuery,
        sort: _sort,
        isGrid: _isGrid,
        hasMore: visible.length < filtered.length,
        totalCount: filtered.length,
      ),
    );
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
