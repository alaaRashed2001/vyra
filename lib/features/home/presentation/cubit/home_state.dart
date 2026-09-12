import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/home/domain/entities/home_catalog.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.catalog,
    this.query = '',
    this.isRefreshing = false,
  });

  final HomeCatalog catalog;
  final String query;
  final bool isRefreshing;

  @override
  List<Object?> get props => [catalog, query, isRefreshing];
}

final class HomeFailure extends HomeState {
  const HomeFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
