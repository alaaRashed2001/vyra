import 'package:get_it/get_it.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/products/data/datasources/product_local_data_source.dart';
import 'package:vyra/features/products/data/datasources/product_remote_data_source.dart';
import 'package:vyra/features/products/data/datasources/recently_viewed_store.dart';
import 'package:vyra/features/products/data/repositories/favorite_repository_impl.dart';
import 'package:vyra/features/products/data/repositories/product_repository_impl.dart';
import 'package:vyra/features/products/domain/repositories/favorite_repository.dart';
import 'package:vyra/features/products/domain/repositories/product_repository.dart';
import 'package:vyra/features/products/domain/repositories/recently_viewed_repository.dart';
import 'package:vyra/features/products/domain/usecases/get_categories_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_product_details_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_products_by_category_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_products_usecase.dart';
import 'package:vyra/features/products/domain/usecases/recently_viewed_usecases.dart';
import 'package:vyra/features/products/domain/usecases/toggle_favorite_usecase.dart';
import 'package:vyra/features/products/presentation/cubit/favorites_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/products_cubit.dart';

void registerProductsDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<ProductLocalDataSource>(
      () => ProductLocalDataSourceImpl(sl<LocalStorage>()),
    )
    ..registerLazySingleton<RecentlyViewedRepository>(
      () => RecentlyViewedStoreImpl(sl<LocalStorage>()),
    )
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(
        remoteDataSource: sl<ProductRemoteDataSource>(),
        localDataSource: sl<ProductLocalDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton<FavoriteRepository>(
      () => FavoriteRepositoryImpl(sl<ProductLocalDataSource>()),
    )
    ..registerLazySingleton(() => GetProductsUseCase(sl<ProductRepository>()))
    ..registerLazySingleton(
      () => GetProductDetailsUseCase(sl<ProductRepository>()),
    )
    ..registerLazySingleton(() => GetCategoriesUseCase(sl<ProductRepository>()))
    ..registerLazySingleton(
      () => GetProductsByCategoryUseCase(sl<ProductRepository>()),
    )
    ..registerLazySingleton(
      () => GetFavoriteIdsUseCase(sl<FavoriteRepository>()),
    )
    ..registerLazySingleton(
      () => ToggleFavoriteUseCase(sl<FavoriteRepository>()),
    )
    ..registerLazySingleton(
      () => GetRecentlyViewedIdsUseCase(sl<RecentlyViewedRepository>()),
    )
    ..registerLazySingleton(
      () => AddRecentlyViewedUseCase(sl<RecentlyViewedRepository>()),
    )
    ..registerLazySingleton(
      () => FavoritesCubit(
        getFavoriteIdsUseCase: sl<GetFavoriteIdsUseCase>(),
        toggleFavoriteUseCase: sl<ToggleFavoriteUseCase>(),
      ),
    )
    ..registerFactory(
      () => ProductsCubit(
        getProductsUseCase: sl<GetProductsUseCase>(),
        getCategoriesUseCase: sl<GetCategoriesUseCase>(),
        getProductsByCategoryUseCase: sl<GetProductsByCategoryUseCase>(),
      ),
    )
    ..registerFactory(
      () => ProductDetailsCubit(
        getProductDetailsUseCase: sl<GetProductDetailsUseCase>(),
        addRecentlyViewedUseCase: sl<AddRecentlyViewedUseCase>(),
      ),
    );
}
