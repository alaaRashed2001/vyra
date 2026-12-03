import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/design_system/widgets/app_messenger.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';
import 'package:vyra/core/design_system/widgets/app_text_field.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';
import 'package:vyra/features/auth/presentation/login_args.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.args = const LoginArgs()});

  final LoginArgs args;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController(text: 'mor_2314');
  final _password = TextEditingController(text: '83r5^_');
  var _obscure = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().login(
      username: _username.text.trim(),
      password: _password.text,
    );
  }

  void _continue(String? redirectRoute) {
    final next = redirectRoute ?? widget.args.redirectRoute ?? Routes.main;
    if (Navigator.of(context).canPop() &&
        next != Routes.onboarding &&
        next != Routes.login) {
      Navigator.of(context).pop(next);
      return;
    }
    context.pushNamedAndRemoveUntil(next, predicate: (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthLocked) {
          context.read<AuthCubit>().unlockWithBiometrics();
          return;
        }
        if (state is Authenticated) {
          _continue(widget.args.redirectRoute);
        }
        if (state is AuthFailureState) {
          AppMessenger.error(context, state.failure.message);
        }
      },
      builder: (context, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          backgroundColor: context.colors.backgroundColor,
          appBar: AppBar(
            automaticallyImplyLeading: Navigator.of(context).canPop(),
            actions: [
              if (widget.args.allowSkip)
                AppButton.ghost(
                  label: 'Browse',
                  expand: false,
                  onPressed: loading
                      ? null
                      : () => _continue(widget.args.redirectRoute),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              AppFadeSlide(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('VYRA', style: context.overline),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Welcome back',
                      style: context.font34Bold?.copyWith(
                        color: context.colors.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Sign in with Fake Store credentials or a social provider.',
                      style: context.font16Regular,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppTextField(
                controller: _username,
                label: 'Username',
                prefixIcon: Icons.person_outline,
                enabled: !loading,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _password,
                label: 'Password',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscure,
                enabled: !loading,
                onSubmitted: (_) => _submit(),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Demo account is prefilled from Fake Store docs.',
                style: context.font14Regular,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton.primary(
                label: loading ? 'Signing in' : 'Sign in',
                loading: loading,
                onPressed: loading ? null : _submit,
              ),
              if (widget.args.allowSkip) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton.secondary(
                  label: 'Continue browsing',
                  onPressed: loading
                      ? null
                      : () => _continue(widget.args.redirectRoute),
                ),
              ],
              // const SizedBox(height: AppSpacing.xl),
              // Text(
              //   'Or continue with',
              //   textAlign: TextAlign.center,
              //   style: context.overline,
              // ),
              // const SizedBox(height: AppSpacing.md),
              // AppButton.secondary(
              //   label: 'Google',
              //   icon: Icons.g_mobiledata,
              //   onPressed: loading
              //       ? null
              //       : () => context.read<AuthCubit>().loginWithProvider(
              //           AuthProviderType.google,
              //         ),
              // ),
              // const SizedBox(height: AppSpacing.sm),
              // AppButton.secondary(
              //   label: 'Facebook',
              //   icon: Icons.facebook,
              //   onPressed: loading
              //       ? null
              //       : () => context.read<AuthCubit>().loginWithProvider(
              //           AuthProviderType.facebook,
              //         ),
              // ),
              // const SizedBox(height: AppSpacing.sm),
              // AppButton.secondary(
              //   label: 'GitHub',
              //   icon: Icons.code,
              //   onPressed: loading
              //       ? null
              //       : () => context.read<AuthCubit>().loginWithProvider(
              //           AuthProviderType.github,
              //         ),
              // ),
            ],
          ),
        );
      },
    );
  }
}
