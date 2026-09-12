import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/widgets/app_bottom_nav.dart';
import 'package:vyra/core/di/injection_container.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';
import 'package:vyra/features/auth/presentation/login_args.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_state.dart';
import 'package:vyra/features/carts/presentation/pages/cart_page.dart';
import 'package:vyra/features/home/presentation/cubit/home_cubit.dart';
import 'package:vyra/features/home/presentation/cubit/shell_cubit.dart';
import 'package:vyra/features/home/presentation/pages/home_page.dart';
import 'package:vyra/features/products/presentation/cubit/products_cubit.dart';
import 'package:vyra/features/products/presentation/pages/categories_page.dart';
import 'package:vyra/features/products/presentation/pages/products_page.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:vyra/features/profile/presentation/pages/profile_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    this.initialTab = ShellTab.home,
    this.initialCategory,
  });

  final ShellTab initialTab;
  final String? initialCategory;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncSession(context.read<AuthCubit>().state);
    });
  }

  void _syncSession(AuthState auth) {
    if (auth is Authenticated) {
      sl<CartCubit>().load(userId: auth.session.userId ?? 0);
      sl<ProfileCubit>().load();
    } else {
      sl<ProfileCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<ShellCubit>()..selectTab(widget.initialTab),
        ),
        BlocProvider(create: (_) => sl<HomeCubit>()..load()),
        BlocProvider(
          create: (_) {
            final cubit = sl<ProductsCubit>();
            if (widget.initialCategory != null) {
              cubit.selectCategory(widget.initialCategory);
            } else {
              cubit.load();
            }
            return cubit;
          },
        ),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (previous, current) {
          return current is Unauthenticated ||
              (current is Authenticated && previous is! Authenticated);
        },
        listener: (context, state) {
          if (state is Unauthenticated) {
            context.read<ShellCubit>().selectTab(ShellTab.home);
          }
          _syncSession(state);
        },
        child: const _MainShellView(),
      ),
    );
  }
}

class _MainShellView extends StatelessWidget {
  const _MainShellView();

  Future<void> _onSelect(BuildContext context, ShellTab tab) async {
    final isAuthenticated = context.read<AuthCubit>().state is Authenticated;
    if (ShellCubit.protectedTabs.contains(tab) && !isAuthenticated) {
      final result = await context.pushNamed(
        Routes.login,
        arguments: LoginArgs(redirectRoute: Routes.shellPath(tab)),
      );
      if (!context.mounted) return;
      if (context.read<AuthCubit>().state is Authenticated ||
          result == Routes.shellPath(tab)) {
        context.read<ShellCubit>().selectTab(tab);
      }
      return;
    }
    if (tab == ShellTab.home) {
      context.read<HomeCubit>().refreshLocal();
    }
    if (tab == ShellTab.profile) {
      context.read<ProfileCubit>().refreshFavorites();
    }
    context.read<ShellCubit>().selectTab(tab);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShellCubit, ShellTab>(
      builder: (context, tab) {
        return PopScope(
          canPop: tab == ShellTab.home,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              context.read<ShellCubit>().selectTab(ShellTab.home);
            }
          },
          child: Scaffold(
            body: IndexedStack(
              index: tab.index,
              children: const [
                HomePage(),
                ProductsPage(),
                CategoriesPage(),
                CartPage(),
                ProfilePage(),
              ],
            ),
            bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
              builder: (context, cartState) {
                final count = cartState is CartLoaded
                    ? cartState.snapshot.totals.totalItems
                    : 0;
                return AppBottomNav(
                  selected: tab,
                  cartCount: count,
                  onSelected: (selected) => _onSelect(context, selected),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
