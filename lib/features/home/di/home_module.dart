import 'package:get_it/get_it.dart';
import 'package:vyra/features/home/domain/usecases/get_home_catalog_usecase.dart';
import 'package:vyra/features/home/presentation/cubit/home_cubit.dart';
import 'package:vyra/features/home/presentation/cubit/shell_cubit.dart';
import 'package:vyra/features/products/domain/repositories/product_repository.dart';
import 'package:vyra/features/products/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:vyra/features/products/domain/usecases/recently_viewed_usecases.dart';
import 'package:vyra/core/routing/launch_intent.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/splash/presentation/cubit/splash_cubit.dart';

void registerHomeDependencies(GetIt sl) {
  sl
    ..registerLazySingleton(
      () => GetHomeCatalogUseCase(sl<ProductRepository>()),
    )
    ..registerFactory(
      () => HomeCubit(
        getHomeCatalogUseCase: sl<GetHomeCatalogUseCase>(),
        getRecentlyViewedIdsUseCase: sl<GetRecentlyViewedIdsUseCase>(),
        getFavoriteIdsUseCase: sl<GetFavoriteIdsUseCase>(),
      ),
    )
    ..registerFactory(ShellCubit.new)
    ..registerFactory(
      () => SplashCubit(
        localStorage: sl<LocalStorage>(),
        launchIntent: sl<LaunchIntent>(),
      ),
    );
}
