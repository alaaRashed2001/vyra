import 'package:intl/intl.dart';
import 'package:vyra/core/design_system/tokens/app_breakpoints.dart';
import 'package:vyra/features/products/domain/entities/product_sort.dart';

class ProductFormatters {
  ProductFormatters._();

  static final NumberFormat _currency = NumberFormat.simpleCurrency(
    name: 'USD',
  );

  static String price(double value) => _currency.format(value);

  static String rating(double value) => value.toStringAsFixed(1);

  static String sortLabel(ProductSort sort) {
    switch (sort) {
      case ProductSort.titleAsc:
        return 'Title';
      case ProductSort.priceAsc:
        return 'Price: low to high';
      case ProductSort.priceDesc:
        return 'Price: high to low';
      case ProductSort.ratingDesc:
        return 'Top rated';
    }
  }
}

class ProductLayout {
  ProductLayout._();

  static int gridCount(double width) => AppBreakpoints.productColumns(width);
}
