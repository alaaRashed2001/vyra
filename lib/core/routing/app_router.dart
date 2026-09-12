import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/widgets/app_page_route.dart';
import 'package:vyra/core/di/injection_container.dart';
import 'package:vyra/core/routing/app_route_parser.dart';
import 'package:vyra/core/routing/launch_intent.dart';
import 'package:vyra/core/routing/route_guard.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/core/routing/shell_tab.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';
import 'package:vyra/features/auth/presentation/login_args.dart';
import 'package:vyra/features/auth/presentation/pages/login_page.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/checkout_cubit.dart';
import 'package:vyra/features/carts/presentation/pages/checkout_page.dart';
import 'package:vyra/features/home/presentation/pages/main_shell.dart';
import 'package:vyra/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:vyra/features/products/presentation/pages/product_details_page.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:vyra/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:vyra/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:vyra/features/splash/presentation/pages/splash_page.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/presentation/cubit/user_cubit.dart';
import 'package:vyra/features/users/presentation/cubit/users_cubit.dart';
import 'package:vyra/features/users/presentation/pages/create_user_page.dart';
import 'package:vyra/features/users/presentation/pages/user_details_page.dart';
import 'package:vyra/features/users/presentation/pages/users_page.dart';
import 'package:vyra/core/design_system/widgets/app_feedback.dart';

class AppRouter {
  const AppRouter({
    this.routeGuard = const RouteGuard(),
    this.parser = const AppRouteParser(),
  });

  final RouteGuard routeGuard;
  final AppRouteParser parser;

  List<Route<dynamic>> generateInitialRoutes(String initialRoute) {
    sl<LaunchIntent>().setPending(initialRoute);
    return [generateRoute(const RouteSettings(name: Routes.splash))];
  }

  Route<dynamic> generateRoute(RouteSettings settings) {
    final match = parser.parse(settings);
    final authState = sl.isRegistered<AuthCubit>()
        ? sl<AuthCubit>().state
        : const Unauthenticated();

    if (!routeGuard.canActivate(match.name, authState) &&
        !routeGuard.canActivate(settings.name, authState)) {
      return AppPageRoute(
        builder: (_) => LoginPage(
          args: LoginArgs(redirectRoute: settings.name ?? match.name),
        ),
        settings: const RouteSettings(name: Routes.login),
      );
    }

    final args = settings.arguments;

    switch (match.name) {
      case Routes.splash:
        return AppPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<SplashCubit>()..bootstrap(),
            child: const SplashPage(),
          ),
          settings: settings,
        );
      case Routes.login:
        final loginArgs = args is LoginArgs
            ? args
            : LoginArgs(
                redirectRoute: args is String ? args : null,
                allowSkip: args == Routes.onboarding,
              );
        return AppPageRoute(
          builder: (_) => LoginPage(args: loginArgs),
          settings: settings,
        );
      case Routes.onboarding:
        return AppPageRoute(
          builder: (_) => const OnboardingPage(),
          settings: settings,
        );
      case Routes.main:
        return AppPageRoute(
          builder: (_) => MainShell(
            initialTab: match.tab ?? ShellTab.home,
            initialCategory: match.categoryParam ?? match.query['category'],
          ),
          settings: settings,
        );
      case Routes.productDetails:
        final preview = args is Product ? args : null;
        final productId =
            preview?.id ?? match.idParam ?? (args is int ? args : 0);
        return AppPageRoute(
          builder: (_) => BlocProvider(
            create: (_) =>
                sl<ProductDetailsCubit>()..load(productId, preview: preview),
            child: ProductDetailsPage(productId: productId, preview: preview),
          ),
          settings: settings,
        );
      case Routes.checkout:
        final auth = sl<AuthCubit>().state;
        final userId = auth is Authenticated ? auth.session.userId ?? 0 : 0;
        return AppPageRoute(
          builder: (_) => BlocProvider(
            create: (_) =>
                sl<CheckoutCubit>()
                  ..start(snapshot: sl<CartCubit>().snapshot, userId: userId),
            child: const CheckoutPage(),
          ),
          settings: settings,
        );
      case Routes.editProfile:
        return AppPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<ProfileCubit>(),
            child: const EditProfilePage(),
          ),
          settings: settings,
        );
      case Routes.users:
        return AppPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<UsersCubit>()..load(),
            child: const UsersPage(),
          ),
          settings: settings,
        );
      case Routes.userDetails:
        final preview = args is User ? args : null;
        final userId = preview?.id ?? match.idParam ?? (args is int ? args : 0);
        return AppPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<UserCubit>()..load(userId, preview: preview),
            child: UserDetailsPage(userId: userId, preview: preview),
          ),
          settings: settings,
        );
      case Routes.createUser:
        return AppPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<UsersCubit>(),
            child: const CreateUserPage(),
          ),
          settings: settings,
        );
      default:
        return AppPageRoute(
          builder: (_) => Scaffold(
            body: AppEmptyState(
              icon: Icons.map_outlined,
              title: 'Page not found',
              message: 'No route matches ${settings.name}.',
            ),
          ),
          settings: settings,
        );
    }
  }
}
