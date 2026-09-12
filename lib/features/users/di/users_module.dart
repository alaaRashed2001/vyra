import 'package:get_it/get_it.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/users/data/datasources/user_local_data_source.dart';
import 'package:vyra/features/users/data/datasources/user_remote_data_source.dart';
import 'package:vyra/features/users/data/repositories/user_repository_impl.dart';
import 'package:vyra/features/users/domain/repositories/user_repository.dart';
import 'package:vyra/features/users/domain/usecases/create_user_usecase.dart';
import 'package:vyra/features/users/domain/usecases/get_user_usecase.dart';
import 'package:vyra/features/users/domain/usecases/get_users_usecase.dart';
import 'package:vyra/features/users/presentation/cubit/user_cubit.dart';
import 'package:vyra/features/users/presentation/cubit/users_cubit.dart';

void registerUsersDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<UserRemoteDataSource>(
      () => UserRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<UserLocalDataSource>(
      () => UserLocalDataSourceImpl(sl<LocalStorage>()),
    )
    ..registerLazySingleton<UserRepository>(
      () => UserRepositoryImpl(
        remoteDataSource: sl<UserRemoteDataSource>(),
        localDataSource: sl<UserLocalDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton(() => GetUsersUseCase(sl<UserRepository>()))
    ..registerLazySingleton(() => GetUserUseCase(sl<UserRepository>()))
    ..registerLazySingleton(() => CreateUserUseCase(sl<UserRepository>()))
    ..registerFactory(
      () => UsersCubit(
        getUsersUseCase: sl<GetUsersUseCase>(),
        createUserUseCase: sl<CreateUserUseCase>(),
      ),
    )
    ..registerFactory(() => UserCubit(sl<GetUserUseCase>()));
}
