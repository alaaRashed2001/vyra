import 'package:vyra/core/routing/routes.dart';

class LaunchIntent {
  String? _pendingRoute;

  void setPending(String? route) {
    if (route == null ||
        route.isEmpty ||
        route == Routes.splash ||
        route == '/') {
      return;
    }
    _pendingRoute = route;
  }

  String? peek() => _pendingRoute;

  String? consume() {
    final value = _pendingRoute;
    _pendingRoute = null;
    return value;
  }
}
