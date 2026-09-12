import 'package:vyra/core/routing/shell_tab.dart';

class Routes {
  Routes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String main = '/main';
  static const String home = '/main/home';
  static const String products = '/main/products';
  static const String categories = '/main/categories';
  static const String cart = '/main/cart';
  static const String checkout = '/checkout';
  static const String profile = '/main/profile';
  static const String editProfile = '/profile/edit';
  static const String users = '/users';
  static const String userDetails = '/users/details';
  static const String createUser = '/users/create';
  static const String productDetails = '/products/details';

  static String productPath(int id) => '/products/$id';

  static String categoryPath(String name) =>
      '/categories/${Uri.encodeComponent(name)}';

  static String userPath(int id) => '/users/$id';

  static String shellPath(ShellTab tab) {
    return switch (tab) {
      ShellTab.home => home,
      ShellTab.products => products,
      ShellTab.categories => categories,
      ShellTab.cart => cart,
      ShellTab.profile => profile,
    };
  }
}
