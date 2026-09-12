import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_sort.dart';

class ProductCatalog {
  ProductCatalog._();

  static List<Product> apply({
    required List<Product> products,
    required String query,
    required ProductSort sort,
  }) {
    final normalized = query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? List<Product>.of(products)
        : products.where((product) {
            return product.title.toLowerCase().contains(normalized) ||
                product.category.toLowerCase().contains(normalized) ||
                product.description.toLowerCase().contains(normalized);
          }).toList();

    filtered.sort((left, right) {
      switch (sort) {
        case ProductSort.priceAsc:
          return left.price.compareTo(right.price);
        case ProductSort.priceDesc:
          return right.price.compareTo(left.price);
        case ProductSort.ratingDesc:
          return right.rating.rate.compareTo(left.rating.rate);
        case ProductSort.titleAsc:
          return left.title.toLowerCase().compareTo(right.title.toLowerCase());
      }
    });

    return filtered;
  }
}
