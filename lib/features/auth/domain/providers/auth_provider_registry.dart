import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/providers/auth_provider.dart';

class AuthProviderRegistry {
  AuthProviderRegistry([Iterable<AuthProvider> providers = const []]) {
    for (final provider in providers) {
      register(provider);
    }
  }

  final Map<AuthProviderType, AuthProvider> _providers = {};

  void register(AuthProvider provider) {
    _providers[provider.type] = provider;
  }

  void unregister(AuthProviderType type) {
    _providers.remove(type);
  }

  AuthProvider? get(AuthProviderType type) => _providers[type];

  List<AuthProvider> get all => List.unmodifiable(_providers.values);

  List<AuthProvider> get social => all
      .where((provider) => provider.type != AuthProviderType.credentials)
      .toList(growable: false);
}
