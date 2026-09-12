import 'package:equatable/equatable.dart';
import 'package:vyra/features/products/domain/entities/product.dart';

class HomeCatalog extends Equatable {
  const HomeCatalog({
    required this.categories,
    required this.featured,
    required this.trending,
    required this.topRated,
    required this.bestPrices,
    required this.recentlyViewed,
    required this.favorites,
    required this.recommended,
    required this.searchResults,
    required this.allProducts,
  });

  final List<String> categories;
  final List<Product> featured;
  final List<Product> trending;
  final List<Product> topRated;
  final List<Product> bestPrices;
  final List<Product> recentlyViewed;
  final List<Product> favorites;
  final List<Product> recommended;
  final List<Product> searchResults;
  final List<Product> allProducts;

  @override
  List<Object?> get props => [
    categories,
    featured,
    trending,
    topRated,
    bestPrices,
    recentlyViewed,
    favorites,
    recommended,
    searchResults,
    allProducts,
  ];
}

class HomeCatalogComposer {
  HomeCatalogComposer._();

  static HomeCatalog compose({
    required List<Product> products,
    required List<String> categories,
    List<int> recentlyViewedIds = const [],
    Set<int> favoriteIds = const {},
    String query = '',
  }) {
    final byId = {for (final product in products) product.id: product};
    final featured = products.take(6).toList();
    final trending = [...products]
      ..sort((left, right) => right.rating.count.compareTo(left.rating.count));
    final topRated = [...products]
      ..sort((left, right) => right.rating.rate.compareTo(left.rating.rate));
    final bestPrices = [...products]
      ..sort((left, right) => left.price.compareTo(right.price));

    final recentlyViewed = [
      for (final id in recentlyViewedIds)
        if (byId[id] != null) byId[id]!,
    ];
    final favorites = [
      for (final id in favoriteIds)
        if (byId[id] != null) byId[id]!,
    ];

    final seedCategories = {
      ...recentlyViewed.map((product) => product.category),
      ...favorites.map((product) => product.category),
    };
    final excluded = {
      ...featured.map((product) => product.id),
      ...recentlyViewed.map((product) => product.id),
      ...favorites.map((product) => product.id),
    };

    var recommended =
        products
            .where(
              (product) =>
                  seedCategories.contains(product.category) &&
                  !excluded.contains(product.id),
            )
            .toList()
          ..sort(
            (left, right) => right.rating.rate.compareTo(left.rating.rate),
          );
    if (recommended.isEmpty) {
      recommended = topRated
          .where((product) => !excluded.contains(product.id))
          .take(8)
          .toList();
    }

    final normalized = query.trim().toLowerCase();
    final searchResults = normalized.isEmpty
        ? const <Product>[]
        : products
              .where(
                (product) =>
                    product.title.toLowerCase().contains(normalized) ||
                    product.category.toLowerCase().contains(normalized),
              )
              .toList();

    return HomeCatalog(
      categories: categories,
      featured: featured,
      trending: trending.take(8).toList(),
      topRated: topRated.take(8).toList(),
      bestPrices: bestPrices.take(8).toList(),
      recentlyViewed: recentlyViewed,
      favorites: favorites,
      recommended: recommended.take(8).toList(),
      searchResults: searchResults,
      allProducts: products,
    );
  }
}
