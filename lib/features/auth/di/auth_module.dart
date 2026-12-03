import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/core/storage/token_storage.dart';
import 'package:vyra/features/auth/data/config/oauth_config.dart';
import 'package:vyra/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:vyra/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:vyra/features/auth/data/providers/credentials_auth_provider.dart';
import 'package:vyra/features/auth/data/providers/facebook_auth_provider.dart';
import 'package:vyra/features/auth/data/providers/github_auth_provider.dart';
import 'package:vyra/features/auth/data/providers/google_auth_provider.dart';
import 'package:vyra/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:vyra/features/auth/data/services/biometric_auth_service_impl.dart';
import 'package:vyra/features/auth/domain/providers/auth_provider_registry.dart';
import 'package:vyra/features/auth/domain/repositories/auth_repository.dart';
import 'package:vyra/features/auth/domain/services/biometric_auth_service.dart';
import 'package:vyra/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/get_biometric_capability_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/get_cached_session_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/login_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/login_with_provider_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/logout_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/set_biometric_enabled_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/unlock_with_biometrics_usecase.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';

void registerAuthDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<OAuthConfig>(() => OAuthConfig.fromEnvironment())
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(
        tokenStorage: sl<TokenStorage>(),
        secureStorage: sl<FlutterSecureStorage>(),
      ),
    )
    ..registerLazySingleton(
      () => CredentialsAuthProvider(sl<AuthRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GoogleAuthProvider(config: sl<OAuthConfig>()))
    // ..registerLazySingleton(
    //   () => FacebookAuthProvider(config: sl<OAuthConfig>()),
    // )
    ..registerLazySingleton(() => GithubAuthProvider(config: sl<OAuthConfig>()))
    ..registerLazySingleton<AuthProviderRegistry>(
      () => AuthProviderRegistry([
        sl<CredentialsAuthProvider>(),
        sl<GoogleAuthProvider>(),
        //  sl<FacebookAuthProvider>(),
        sl<GithubAuthProvider>(),
      ]),
    )
    ..registerLazySingleton<BiometricAuthService>(
      () => BiometricAuthServiceImpl(),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        providerRegistry: sl<AuthProviderRegistry>(),
        localDataSource: sl<AuthLocalDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(
      () => LoginWithProviderUseCase(sl<AuthRepository>()),
    )
    ..registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => CheckAuthStatusUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => GetCachedSessionUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(
      () => GetBiometricCapabilityUseCase(sl<BiometricAuthService>()),
    )
    ..registerLazySingleton(
      () => UnlockWithBiometricsUseCase(
        authRepository: sl<AuthRepository>(),
        biometricAuthService: sl<BiometricAuthService>(),
      ),
    )
    ..registerLazySingleton(
      () => SetBiometricEnabledUseCase(
        authRepository: sl<AuthRepository>(),
        biometricAuthService: sl<BiometricAuthService>(),
      ),
    )
    ..registerLazySingleton(
      () => AuthCubit(
        loginUseCase: sl<LoginUseCase>(),
        loginWithProviderUseCase: sl<LoginWithProviderUseCase>(),
        logoutUseCase: sl<LogoutUseCase>(),
        checkAuthStatusUseCase: sl<CheckAuthStatusUseCase>(),
        unlockWithBiometricsUseCase: sl<UnlockWithBiometricsUseCase>(),
        setBiometricEnabledUseCase: sl<SetBiometricEnabledUseCase>(),
      ),
    );
}
