import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/usecases/get_biometric_capability_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/get_cached_session_usecase.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/domain/entities/product_query_params.dart';
import 'package:vyra/features/products/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_products_usecase.dart';
import 'package:vyra/features/profile/domain/entities/local_profile_override.dart';
import 'package:vyra/features/profile/domain/repositories/local_profile_repository.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_state.dart';
import 'package:vyra/features/users/domain/usecases/get_user_usecase.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required GetCachedSessionUseCase getCachedSessionUseCase,
    required GetUserUseCase getUserUseCase,
    required LocalProfileRepository localProfileRepository,
    required GetProductsUseCase getProductsUseCase,
    required GetFavoriteIdsUseCase getFavoriteIdsUseCase,
    required GetBiometricCapabilityUseCase getBiometricCapabilityUseCase,
  }) : _getCachedSessionUseCase = getCachedSessionUseCase,
       _getUserUseCase = getUserUseCase,
       _localProfileRepository = localProfileRepository,
       _getProductsUseCase = getProductsUseCase,
       _getFavoriteIdsUseCase = getFavoriteIdsUseCase,
       _getBiometricCapabilityUseCase = getBiometricCapabilityUseCase,
       super(const ProfileInitial());

  final GetCachedSessionUseCase _getCachedSessionUseCase;
  final GetUserUseCase _getUserUseCase;
  final LocalProfileRepository _localProfileRepository;
  final GetProductsUseCase _getProductsUseCase;
  final GetFavoriteIdsUseCase _getFavoriteIdsUseCase;
  final GetBiometricCapabilityUseCase _getBiometricCapabilityUseCase;

  Future<void> load() async {
    emit(const ProfileLoading());
    final sessionResult = await _getCachedSessionUseCase(const NoParams());
    await sessionResult.fold((failure) async => emit(ProfileFailure(failure)), (
      session,
    ) async {
      if (session == null || !session.isAuthenticated) {
        emit(const ProfileGuest());
        return;
      }
      await _hydrate(session);
    });
  }

  Future<void> retry() => load();

  Future<void> saveLocalOverride(LocalProfileOverride override) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    final key = _storageKey(current.session);
    final result = await _localProfileRepository.saveOverride(
      key: key,
      override: override,
    );
    result.fold(
      (failure) => emit(current.copyWith(notice: failure.message)),
      (_) => emit(
        current.copyWith(
          localOverride: override,
          notice:
              'Saved on this device only. Fake Store has no profile update API.',
        ),
      ),
    );
  }

  Future<void> refreshFavorites() async {
    final current = state;
    if (current is! ProfileLoaded) return;
    final favorites = await _favoriteProducts();
    if (isClosed) return;
    emit(current.copyWith(favoriteProducts: favorites));
  }

  Future<void> _hydrate(AuthSession session) async {
    final overrideResult = await _localProfileRepository.getOverride(
      _storageKey(session),
    );
    final override = overrideResult.getOrElse(
      () => const LocalProfileOverride(),
    );
    final capabilityResult = await _getBiometricCapabilityUseCase(
      const NoParams(),
    );
    final capability = capabilityResult.fold((_) => null, (value) => value);
    final favorites = await _favoriteProducts();
    if (isClosed) return;

    if (session.userId == null) {
      emit(
        ProfileLoaded(
          session: session,
          localOverride: override,
          favoriteProducts: favorites,
          capability: capability,
        ),
      );
      return;
    }

    final userResult = await _getUserUseCase(IdParams(session.userId!));
    if (isClosed) return;
    userResult.fold(
      (_) => emit(
        ProfileLoaded(
          session: session,
          localOverride: override,
          favoriteProducts: favorites,
          capability: capability,
          serverLoadFailed: true,
        ),
      ),
      (user) => emit(
        ProfileLoaded(
          session: session,
          serverUser: user,
          localOverride: override,
          favoriteProducts: favorites,
          capability: capability,
        ),
      ),
    );
  }

  Future<List<Product>> _favoriteProducts() async {
    final idsResult = await _getFavoriteIdsUseCase(const NoParams());
    final ids = idsResult.fold((_) => <int>{}, (value) => value);
    if (ids.isEmpty) return const [];
    final productsResult = await _getProductsUseCase(
      const ProductQueryParams(),
    );
    return productsResult.fold((_) => const [], (products) {
      return [
        for (final product in products)
          if (ids.contains(product.id)) product,
      ];
    });
  }

  String _storageKey(AuthSession session) {
    return '${session.userId ?? 0}_${session.provider.name}';
  }
}
