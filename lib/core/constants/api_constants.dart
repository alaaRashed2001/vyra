class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://fakestoreapi.com';
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
}

class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/auth/login';

  static const String products = '/products';
  static const String productCategories = '/products/categories';
  static String product(int id) => '/products/$id';
  static String productsByCategory(String category) =>
      '/products/category/$category';

  static const String carts = '/carts';
  static String cart(int id) => '/carts/$id';
  static String userCarts(int userId) => '/carts/user/$userId';

  static const String users = '/users';
  static String user(int id) => '/users/$id';
}
