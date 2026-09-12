import 'package:equatable/equatable.dart';

class FavoritesState extends Equatable {
  const FavoritesState({this.ids = const {}});

  final Set<int> ids;

  bool isFavorite(int productId) => ids.contains(productId);

  FavoritesState copyWith({Set<int>? ids}) {
    return FavoritesState(ids: ids ?? this.ids);
  }

  @override
  List<Object?> get props => [ids];
}
