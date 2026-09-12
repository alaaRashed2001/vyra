import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/design_system/widgets/app_chip.dart';
import 'package:vyra/core/design_system/widgets/app_feedback.dart';
import 'package:vyra/core/design_system/widgets/app_messenger.dart';
import 'package:vyra/core/design_system/widgets/app_overlays.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/locale/locale_cubit.dart';
import 'package:vyra/core/locale/locale_state.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/core/routing/shell_tab.dart';
import 'package:vyra/core/theme/theme_cubit.dart';
import 'package:vyra/core/theme/theme_state.dart';
import 'package:vyra/core/widgets/app_shimmer.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';
import 'package:vyra/features/auth/presentation/login_args.dart';
import 'package:vyra/features/home/presentation/navigation/app_navigator.dart';
import 'package:vyra/features/products/presentation/widgets/product_horizontal_section.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<ProfileCubit>();
      if (cubit.state is ProfileInitial || cubit.state is ProfileGuest) {
        cubit.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundColor,
      appBar: AppBar(title: const Text('Profile')),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listenWhen: (previous, current) {
          return current is ProfileLoaded &&
              current.notice != null &&
              (previous is! ProfileLoaded || previous.notice != current.notice);
        },
        listener: (context, state) {
          if (state is ProfileLoaded && state.notice != null) {
            AppMessenger.show(context, state.notice!);
          }
        },
        builder: (context, state) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: switch (state) {
              ProfileInitial() || ProfileLoading() => const _ProfileSkeleton(),
              ProfileGuest() => const _GuestView(),
              ProfileFailure(:final failure) => AppErrorState(
                message: failure.message,
                onRetry: () => context.read<ProfileCubit>().retry(),
              ),
              ProfileLoaded() => _ProfileBody(state: state),
            },
          );
        },
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.state});

  final ProfileLoaded state;

  @override
  Widget build(BuildContext context) {
    final user = state.displayUser;
    final session = state.session;
    final auth = context.watch<AuthCubit>().state;
    final biometricEnabled = auth is Authenticated
        ? auth.session.biometricEnabled
        : session.biometricEnabled;
    final name = user.name.fullName.isNotEmpty
        ? user.name.fullName
        : (session.displayName ?? session.email ?? session.provider.name);
    final email = user.email.isNotEmpty
        ? user.email
        : (session.email ?? 'No email on this session');
    final initials = user.name.initials == '?'
        ? (name.isNotEmpty ? name[0].toUpperCase() : '?')
        : user.name.initials;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: context.colors.iconBackgroundColor,
                backgroundImage: session.photoUrl != null
                    ? NetworkImage(session.photoUrl!)
                    : null,
                child: session.photoUrl == null
                    ? Text(initials, style: context.font22Bold)
                    : null,
              ),
              const SizedBox(height: 12),
              Text(name, style: context.font22Bold),
              Text(
                user.username.isNotEmpty ? '@${user.username}' : 'Signed in',
                style: context.font16Regular?.copyWith(
                  color: context.colors.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  Chip(label: Text(_providerLabel(session.provider))),
                  if (state.hasLocalEdits)
                    const Chip(label: Text('Local edits')),
                  if (state.hasServerProfile)
                    const Chip(label: Text('Fake Store user'))
                  else
                    const Chip(label: Text('No server profile')),
                  if (state.serverLoadFailed)
                    const Chip(label: Text('Server profile unavailable')),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colors.iconBackgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              state.hasLocalEdits
                  ? 'Some fields include local edits. They stay on this device — Fake Store has no profile update endpoint.'
                  : 'Name, phone, and address from GET /users/{id} can be overridden locally. Nothing is sent to the server.',
              style: context.font14Regular?.copyWith(
                color: context.colors.textSecondaryColor,
              ),
            ),
          ),
        ),
        _tile(
          'Username',
          user.username.isNotEmpty
              ? user.username
              : 'Not provided by this sign-in',
          local: false,
          server: state.hasServerProfile && user.username.isNotEmpty,
        ),
        _tile('Email', email, local: state.localOverride.email != null),
        _tile(
          'Name',
          user.name.fullName.isNotEmpty ? user.name.fullName : 'Not set',
          local:
              state.localOverride.firstname != null ||
              state.localOverride.lastname != null,
        ),
        _tile(
          'Phone',
          user.phone.isNotEmpty ? user.phone : 'Not set',
          local: state.localOverride.phone != null,
        ),
        _tile(
          'Address',
          user.address.formatted.isNotEmpty
              ? user.address.formatted
              : 'Not set',
          local:
              state.localOverride.city != null ||
              state.localOverride.street != null ||
              state.localOverride.zipcode != null ||
              state.localOverride.addressNumber != null,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: OutlinedButton(
            onPressed: () => context.pushNamed(Routes.editProfile),
            child: const Text('Edit profile (local only)'),
          ),
        ),
        ProductHorizontalSection(
          title: 'Favorites',
          subtitle: 'Saved on this device',
          products: state.favoriteProducts,
        ),
        const SizedBox(height: 8),
        _SettingsCard(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.shopping_bag_outlined),
                title: const Text('Cart'),
                subtitle: const Text('Open your current cart'),
                onTap: () => AppNavigator.openTab(context, ShellTab.cart),
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Orders'),
                subtitle: const Text(
                  'Checkout is simulated locally — Fake Store has no orders API',
                ),
                onTap: () => AppNavigator.openTab(context, ShellTab.cart),
              ),
              ListTile(
                leading: const Icon(Icons.groups_outlined),
                title: const Text('Store users'),
                subtitle: const Text('GET /users'),
                onTap: () => context.pushNamed(Routes.users),
              ),
            ],
          ),
        ),
        _SettingsCard(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: const Text('Biometric unlock'),
                subtitle: Text(
                  state.capability?.canAuthenticate == true
                      ? 'Use fingerprint or face to unlock'
                      : 'Not available on this device',
                ),
                value: biometricEnabled,
                onChanged: state.capability?.canAuthenticate == true
                    ? (value) =>
                          context.read<AuthCubit>().setBiometricEnabled(value)
                    : null,
              ),
              BlocBuilder<ThemeCubit, ThemeState>(
                builder: (context, theme) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.palette_outlined,
                              color: context.colors.textSecondaryColor,
                            ),
                            const SizedBox(width: 12),
                            Text('Theme', style: context.font16Bold),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text('System'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text('Light'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text('Dark'),
                              ),
                            ],
                            selected: {theme.themeMode},
                            onSelectionChanged: (value) {
                              context.read<ThemeCubit>().setThemeMode(
                                value.first,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              BlocBuilder<LocaleCubit, LocaleState>(
                builder: (context, locale) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.language,
                              color: context.colors.textSecondaryColor,
                            ),
                            const SizedBox(width: 12),
                            Text('Language', style: context.font16Bold),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: 'en',
                                label: Text('English'),
                              ),
                              ButtonSegment(
                                value: 'ar',
                                label: Text('العربية'),
                              ),
                            ],
                            selected: {locale.locale.languageCode},
                            onSelectionChanged: (value) {
                              context.read<LocaleCubit>().setLocale(
                                Locale(value.first),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: AppButton.secondary(
            label: 'Log out',
            onPressed: () async {
              final confirmed = await AppDialogs.confirm(
                context: context,
                title: 'Log out',
                message: 'You can still browse the catalog as a guest.',
                confirmLabel: 'Log out',
              );
              if (!context.mounted || !confirmed) return;
              await context.read<AuthCubit>().logout();
            },
          ),
        ),
      ],
    );
  }

  Widget _tile(
    String label,
    String value, {
    required bool local,
    bool server = true,
  }) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value),
      trailing: AppStatusChip(
        label: local ? 'Local' : (server ? 'Server' : 'Session'),
      ),
    );
  }

  String _providerLabel(AuthProviderType type) {
    return switch (type) {
      AuthProviderType.credentials => 'Fake Store login',
      AuthProviderType.google => 'Google',
      AuthProviderType.facebook => 'Facebook',
      AuthProviderType.github => 'GitHub',
    };
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xs,
        AppSpacing.page,
        AppSpacing.xs,
      ),
      child: Material(
        color: context.colors.cardColor,
        borderRadius: AppRadius.mdAll,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          AppShimmerBox(width: 84, height: 84, borderRadius: 42),
          SizedBox(height: 16),
          AppShimmerBox(height: 22, width: 180),
          SizedBox(height: 8),
          AppShimmerBox(height: 16, width: 120),
          SizedBox(height: 24),
          AppShimmerBox(height: 72),
          SizedBox(height: 12),
          AppShimmerBox(height: 72),
        ],
      ),
    );
  }
}

class _GuestView extends StatelessWidget {
  const _GuestView();

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.person_outline,
      title: 'Sign in to continue',
      message: 'Cart, profile edits, and checkout stay behind your session.',
      actionLabel: 'Sign in',
      onAction: () => context.pushNamed(
        Routes.login,
        arguments: const LoginArgs(redirectRoute: Routes.profile),
      ),
    );
  }
}
