import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:vyra/features/products/domain/usecases/toggle_favorite_usecase.dart';
import 'package:vyra/features/products/presentation/cubit/favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required GetFavoriteIdsUseCase getFavoriteIdsUseCase,
    required ToggleFavoriteUseCase toggleFavoriteUseCase,
  }) : _getFavoriteIdsUseCase = getFavoriteIdsUseCase,
       _toggleFavoriteUseCase = toggleFavoriteUseCase,
       super(const FavoritesState());

  final GetFavoriteIdsUseCase _getFavoriteIdsUseCase;
  final ToggleFavoriteUseCase _toggleFavoriteUseCase;

  Future<void> _pending = Future.value();

  Future<void> load() async {
    final result = await _getFavoriteIdsUseCase(const NoParams());
    result.fold(
      (_) => emit(const FavoritesState()),
      (ids) => emit(FavoritesState(ids: ids)),
    );
  }

  Future<void> toggle(int productId) {
    _pending = _pending.catchError((_) {}).then((_) => _toggle(productId));
    return _pending;
  }

  /// Idempotent like (double-tap): checked inside the queue so rapid taps
  /// can never flip a like back off.
  Future<void> like(int productId) {
    _pending = _pending.catchError((_) {}).then((_) async {
      if (!state.isFavorite(productId)) await _toggle(productId);
    });
    return _pending;
  }

  Future<void> _toggle(int productId) async {
    if (isClosed) return;
    final previous = state.ids;
    final optimistic = Set<int>.of(previous);
    if (!optimistic.add(productId)) {
      optimistic.remove(productId);
    }
    emit(FavoritesState(ids: optimistic));

    final result = await _toggleFavoriteUseCase(IdParams(productId));
    if (isClosed) return;
    result.fold(
      (_) => emit(FavoritesState(ids: previous)),
      (ids) => emit(FavoritesState(ids: ids)),
    );
  }
}
