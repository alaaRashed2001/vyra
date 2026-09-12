import 'package:get_it/get_it.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/auth/domain/usecases/get_biometric_capability_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/get_cached_session_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:vyra/features/products/domain/usecases/get_products_usecase.dart';
import 'package:vyra/features/profile/data/repositories/local_profile_repository_impl.dart';
import 'package:vyra/features/profile/domain/repositories/local_profile_repository.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:vyra/features/users/domain/usecases/get_user_usecase.dart';

void registerProfileDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<LocalProfileRepository>(
      () => LocalProfileRepositoryImpl(sl<LocalStorage>()),
    )
    ..registerLazySingleton(
      () => ProfileCubit(
        getCachedSessionUseCase: sl<GetCachedSessionUseCase>(),
        getUserUseCase: sl<GetUserUseCase>(),
        localProfileRepository: sl<LocalProfileRepository>(),
        getProductsUseCase: sl<GetProductsUseCase>(),
        getFavoriteIdsUseCase: sl<GetFavoriteIdsUseCase>(),
        getBiometricCapabilityUseCase: sl<GetBiometricCapabilityUseCase>(),
      ),
    );
}
