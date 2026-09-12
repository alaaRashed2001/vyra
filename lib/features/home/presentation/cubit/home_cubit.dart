import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/home/domain/entities/home_catalog.dart';
import 'package:vyra/features/home/domain/usecases/get_home_catalog_usecase.dart';
import 'package:vyra/features/home/presentation/cubit/home_state.dart';
import 'package:vyra/features/products/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:vyra/features/products/domain/usecases/recently_viewed_usecases.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetHomeCatalogUseCase getHomeCatalogUseCase,
    required GetRecentlyViewedIdsUseCase getRecentlyViewedIdsUseCase,
    required GetFavoriteIdsUseCase getFavoriteIdsUseCase,
  }) : _getHomeCatalogUseCase = getHomeCatalogUseCase,
       _getRecentlyViewedIdsUseCase = getRecentlyViewedIdsUseCase,
       _getFavoriteIdsUseCase = getFavoriteIdsUseCase,
       super(const HomeInitial());

  final GetHomeCatalogUseCase _getHomeCatalogUseCase;
  final GetRecentlyViewedIdsUseCase _getRecentlyViewedIdsUseCase;
  final GetFavoriteIdsUseCase _getFavoriteIdsUseCase;

  String _query = '';

  Future<void> load({bool refresh = false}) async {
    if (!refresh || state is! HomeLoaded) {
      emit(const HomeLoading());
    } else {
      emit(
        HomeLoaded(
          catalog: (state as HomeLoaded).catalog,
          query: _query,
          isRefreshing: true,
        ),
      );
    }

    final recents = (await _getRecentlyViewedIdsUseCase(
      const NoParams(),
    )).fold((_) => const <int>[], (value) => value);
    final favorites = (await _getFavoriteIdsUseCase(
      const NoParams(),
    )).fold((_) => const <int>{}, (value) => value);
    final result = await _getHomeCatalogUseCase(
      HomeCatalogParams(
        recentlyViewedIds: recents,
        favoriteIds: favorites,
        query: _query,
      ),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(HomeFailure(failure)),
      (catalog) => emit(HomeLoaded(catalog: catalog, query: _query)),
    );
  }

  Future<void> retry() => load();

  Future<void> refresh() => load(refresh: true);

  Future<void> refreshLocal() async {
    final current = state;
    if (current is! HomeLoaded) {
      await load();
      return;
    }

    final recents = (await _getRecentlyViewedIdsUseCase(
      const NoParams(),
    )).fold((_) => const <int>[], (value) => value);
    final favorites = (await _getFavoriteIdsUseCase(
      const NoParams(),
    )).fold((_) => const <int>{}, (value) => value);
    if (isClosed) return;
    emit(
      HomeLoaded(
        catalog: HomeCatalogComposer.compose(
          products: current.catalog.allProducts,
          categories: current.catalog.categories,
          recentlyViewedIds: recents,
          favoriteIds: favorites,
          query: _query,
        ),
        query: _query,
      ),
    );
  }

  void search(String query) {
    _query = query;
    final current = state;
    if (current is! HomeLoaded) return;
    emit(
      HomeLoaded(
        catalog: HomeCatalogComposer.compose(
          products: current.catalog.allProducts,
          categories: current.catalog.categories,
          recentlyViewedIds: [
            for (final product in current.catalog.recentlyViewed) product.id,
          ],
          favoriteIds: {
            for (final product in current.catalog.favorites) product.id,
          },
          query: query,
        ),
        query: query,
      ),
    );
  }
}
