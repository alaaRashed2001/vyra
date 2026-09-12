import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';

class RouteGuard {
  const RouteGuard();

  static const Set<String> publicRoutes = {
    Routes.splash,
    Routes.login,
    Routes.onboarding,
    Routes.main,
    Routes.home,
    Routes.products,
    Routes.categories,
    Routes.productDetails,
  };

  static const Set<String> protectedRoutes = {
    Routes.cart,
    Routes.checkout,
    Routes.profile,
    Routes.editProfile,
    Routes.users,
    Routes.userDetails,
    Routes.createUser,
  };

  bool isProtected(String? routeName) {
    if (routeName == null) return false;
    if (publicRoutes.contains(routeName)) return false;
    if (protectedRoutes.contains(routeName)) return true;
    if (routeName.startsWith('/checkout')) return true;
    if (routeName.startsWith('/profile')) return true;
    if (routeName.startsWith('/users')) return true;
    if (routeName == Routes.cart || routeName.startsWith('/main/cart')) {
      return true;
    }
    if (routeName.startsWith('/main/profile')) return true;
    return false;
  }

  bool canActivate(String? routeName, AuthState authState) {
    if (!isProtected(routeName)) return true;
    return authState is Authenticated;
  }
}
