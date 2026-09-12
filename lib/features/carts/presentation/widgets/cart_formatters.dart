import 'package:intl/intl.dart';

class CartFormatters {
  CartFormatters._();

  static final NumberFormat _currency = NumberFormat.simpleCurrency(
    name: 'USD',
  );

  static String money(double value) => _currency.format(value);

  static String itemCount(int count) {
    return count == 1 ? '1 item' : '$count items';
  }
}
