import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:vyra/core/constants/app_constants.dart';
import 'package:vyra/core/design_system/theme_data/app_theme.dart';
import 'package:vyra/core/design_system/widgets/app_offline_banner.dart';
import 'package:vyra/core/di/injection_container.dart';
import 'package:vyra/core/locale/locale_cubit.dart';
import 'package:vyra/core/locale/locale_state.dart';
import 'package:vyra/core/network/connectivity_cubit.dart';
import 'package:vyra/core/network/connectivity_state.dart';
import 'package:vyra/core/routing/app_router.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/core/theme/theme_cubit.dart';
import 'package:vyra/core/theme/theme_state.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_cubit.dart';
import 'package:vyra/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/favorites_cubit.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_cubit.dart';

class VyraApp extends StatelessWidget {
  const VyraApp({super.key, this.appRouter = const AppRouter()});

  final AppRouter appRouter;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<ThemeCubit>()..load()),
        BlocProvider.value(value: sl<LocaleCubit>()..load()),
        BlocProvider.value(value: sl<OnboardingCubit>()..load()),
        BlocProvider.value(value: sl<ConnectivityCubit>()),
        BlocProvider.value(value: sl<AuthCubit>()..checkSession()),
        BlocProvider.value(value: sl<FavoritesCubit>()..load()),
        BlocProvider.value(value: sl<CartCubit>()),
        BlocProvider.value(value: sl<ProfileCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, localeState) {
              return MaterialApp(
                title: AppConstants.appName,
                restorationScopeId: 'vyra',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(arabic: localeState.isRtl),
                darkTheme: AppTheme.dark(arabic: localeState.isRtl),
                themeMode: themeState.themeMode,
                locale: localeState.locale,
                supportedLocales: AppLocales.supported,
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                onGenerateRoute: appRouter.generateRoute,
                onGenerateInitialRoutes: appRouter.generateInitialRoutes,
                initialRoute: Routes.splash,
                builder: (context, child) {
                  return BlocBuilder<ConnectivityCubit, ConnectivityState>(
                    builder: (context, network) {
                      return Column(
                        children: [
                          if (!network.isConnected) const AppOfflineBanner(),
                          Expanded(child: child ?? const SizedBox.shrink()),
                        ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
