import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/constants/app_constants.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';
import 'package:vyra/core/di/injection_container.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/routing/launch_intent.dart';
import 'package:vyra/core/routing/route_guard.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';
import 'package:vyra/features/auth/presentation/login_args.dart';
import 'package:vyra/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:vyra/features/splash/presentation/cubit/splash_state.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SplashCubit, SplashState>(
          listener: (context, state) {
            if (state is SplashReady) {
              _navigateWhenReady(context);
            }
          },
        ),
        BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthLocked) {
              context.read<AuthCubit>().unlockWithBiometrics();
              return;
            }
            if (state is! AuthInitial && state is! AuthLoading) {
              _navigateWhenReady(context);
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: context.colors.backgroundColor,
        body: Center(
          child: AppFadeSlide(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppConstants.appName.toUpperCase(),
                  style: context.font34Bold?.copyWith(
                    letterSpacing: 6,
                    color: context.colors.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('A quieter kind of store', style: context.overline),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.colors.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateWhenReady(BuildContext context) {
    final splash = context.read<SplashCubit>().state;
    if (splash is! SplashReady) return;
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthInitial || authState is AuthLoading) return;
    if (authState is AuthLocked) {
      context.read<AuthCubit>().unlockWithBiometrics();
      return;
    }

    final authenticated = authState is Authenticated;
    final pending = splash.pendingRoute;
    final guard = const RouteGuard();

    if (!splash.onboardingCompleted) {
      if (!authenticated) {
        context.pushNamedAndRemoveUntil(
          Routes.login,
          arguments: const LoginArgs(
            redirectRoute: Routes.onboarding,
            allowSkip: true,
          ),
          predicate: (_) => false,
        );
        return;
      }
      context.pushNamedAndRemoveUntil(
        Routes.onboarding,
        predicate: (_) => false,
      );
      return;
    }

    if (pending != null) {
      if (guard.canActivate(pending, authState)) {
        sl<LaunchIntent>().consume();
        context.pushNamedAndRemoveUntil(pending, predicate: (_) => false);
        return;
      }
      context.pushNamedAndRemoveUntil(
        Routes.login,
        arguments: LoginArgs(redirectRoute: pending),
        predicate: (_) => false,
      );
      return;
    }

    context.pushNamedAndRemoveUntil(Routes.main, predicate: (_) => false);
  }
}
