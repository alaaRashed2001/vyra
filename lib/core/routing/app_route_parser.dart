import 'package:flutter/widgets.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/core/routing/shell_tab.dart';

class AppRouteMatch {
  const AppRouteMatch({
    required this.name,
    this.params = const {},
    this.query = const {},
    this.tab,
  });

  final String name;
  final Map<String, String> params;
  final Map<String, String> query;
  final ShellTab? tab;

  int? get idParam {
    final raw = params['id'];
    return raw == null ? null : int.tryParse(raw);
  }

  String? get categoryParam {
    final encoded = params['category'];
    if (encoded == null || encoded.isEmpty) return null;
    return Uri.decodeComponent(encoded);
  }
}

class AppRouteParser {
  const AppRouteParser();

  AppRouteMatch parse(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? Routes.splash);
    final path = uri.path.isEmpty ? Routes.splash : uri.path;
    final query = uri.queryParameters;
    final segments = path.split('/').where((part) => part.isNotEmpty).toList();

    switch (path) {
      case Routes.splash:
        return AppRouteMatch(name: Routes.splash, query: query);
      case Routes.login:
        return AppRouteMatch(name: Routes.login, query: query);
      case Routes.onboarding:
        return AppRouteMatch(name: Routes.onboarding, query: query);
      case Routes.checkout:
        return AppRouteMatch(name: Routes.checkout, query: query);
      case Routes.editProfile:
        return AppRouteMatch(name: Routes.editProfile, query: query);
      case Routes.createUser:
        return AppRouteMatch(name: Routes.createUser, query: query);
      case Routes.userDetails:
        return AppRouteMatch(name: Routes.userDetails, query: query);
      case Routes.productDetails:
        return AppRouteMatch(name: Routes.productDetails, query: query);
      case Routes.main:
      case Routes.home:
        return AppRouteMatch(
          name: Routes.main,
          query: query,
          tab: ShellTab.home,
        );
      case Routes.products:
        return AppRouteMatch(
          name: Routes.main,
          query: query,
          tab: ShellTab.products,
        );
      case Routes.categories:
        return AppRouteMatch(
          name: Routes.main,
          query: query,
          tab: ShellTab.categories,
        );
      case Routes.cart:
        return AppRouteMatch(
          name: Routes.main,
          query: query,
          tab: ShellTab.cart,
        );
      case Routes.profile:
        return AppRouteMatch(
          name: Routes.main,
          query: query,
          tab: ShellTab.profile,
        );
      case Routes.users:
        return AppRouteMatch(name: Routes.users, query: query);
    }

    if (segments.length == 2 && segments.first == 'products') {
      return AppRouteMatch(
        name: Routes.productDetails,
        params: {'id': segments[1]},
        query: query,
      );
    }

    if (segments.length == 2 && segments.first == 'categories') {
      return AppRouteMatch(
        name: Routes.main,
        params: {'category': segments[1]},
        query: query,
        tab: ShellTab.products,
      );
    }

    if (segments.length == 2 &&
        segments.first == 'users' &&
        segments[1] != 'create' &&
        segments[1] != 'details') {
      return AppRouteMatch(
        name: Routes.userDetails,
        params: {'id': segments[1]},
        query: query,
      );
    }

    return AppRouteMatch(name: path, query: query);
  }
}
