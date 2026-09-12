import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyra/core/constants/api_constants.dart';
import 'package:vyra/core/locale/locale_cubit.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/auth_interceptor.dart';
import 'package:vyra/core/network/connectivity_cubit.dart';
import 'package:vyra/core/network/logging_interceptor.dart';
import 'package:vyra/core/network/network_info.dart';
import 'package:vyra/core/routing/launch_intent.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/core/storage/secure_token_storage.dart';
import 'package:vyra/core/storage/shared_prefs_storage.dart';
import 'package:vyra/core/storage/token_storage.dart';
import 'package:vyra/core/theme/theme_cubit.dart';

Future<void> registerCoreDependencies(GetIt sl) async {
  final prefs = await SharedPreferences.getInstance();

  sl
    ..registerLazySingleton<SharedPreferences>(() => prefs)
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    )
    ..registerLazySingleton<Connectivity>(Connectivity.new)
    ..registerLazySingleton<LocalStorage>(
      () => SharedPrefsStorage(sl<SharedPreferences>()),
    )
    ..registerLazySingleton<TokenStorage>(
      () => SecureTokenStorage(sl<FlutterSecureStorage>()),
    )
    ..registerLazySingleton<NetworkInfo>(
      () => NetworkInfoImpl(sl<Connectivity>()),
    )
    ..registerLazySingleton<Dio>(() {
      final dio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: ApiConstants.connectTimeout,
          receiveTimeout: ApiConstants.receiveTimeout,
          sendTimeout: ApiConstants.sendTimeout,
          responseType: ResponseType.json,
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );
      dio.interceptors.add(AuthInterceptor(sl<TokenStorage>()));
      if (kDebugMode) {
        dio.interceptors.add(LoggingInterceptor());
      }
      return dio;
    })
    ..registerLazySingleton<ApiClient>(() => ApiClient(sl<Dio>()))
    ..registerLazySingleton<ThemeCubit>(() => ThemeCubit(sl<LocalStorage>()))
    ..registerLazySingleton<LocaleCubit>(() => LocaleCubit(sl<LocalStorage>()))
    ..registerLazySingleton<LaunchIntent>(LaunchIntent.new)
    ..registerLazySingleton<ConnectivityCubit>(
      () => ConnectivityCubit(sl<NetworkInfo>()),
    );
}
