import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/design_system/widgets/app_card.dart';
import 'package:vyra/core/design_system/widgets/app_messenger.dart';
import 'package:vyra/core/design_system/widgets/app_overlays.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/core/routing/shell_tab.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_state.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_feedback.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_formatters.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_line_tile.dart';
import 'package:vyra/features/carts/presentation/widgets/cart_totals_card.dart';
import 'package:vyra/features/home/presentation/navigation/app_navigator.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  int get _userId {
    final auth = context.read<AuthCubit>().state;
    if (auth is Authenticated) return auth.session.userId ?? 0;
    return 0;
  }

  void _load() {
    if (!mounted) return;
    context.read<CartCubit>().load(userId: _userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundColor,
      appBar: AppBar(
        title: const Text('Cart'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              final canClear = state is CartLoaded && !state.isEmpty;
              return IconButton(
                tooltip: 'Clear cart',
                onPressed: canClear
                    ? () async {
                        final confirmed = await AppDialogs.confirm(
                          context: context,
                          title: 'Clear cart',
                          message:
                              'Remove every item from this cart? This stays on this device.',
                          confirmLabel: 'Clear',
                        );
                        if (!context.mounted || !confirmed) return;
                        await context.read<CartCubit>().clear();
                      }
                    : null,
                icon: const Icon(Icons.delete_sweep_outlined),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<CartCubit, CartState>(
        listenWhen: (previous, current) {
          return current is CartLoaded &&
              current.notice != null &&
              (previous is! CartLoaded || previous.notice != current.notice);
        },
        listener: (context, state) {
          if (state is CartLoaded && state.notice != null) {
            AppMessenger.show(context, state.notice!);
          }
        },
        builder: (context, state) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: switch (state) {
              CartInitial() ||
              CartLoading() => const CartSkeleton(key: ValueKey('loading')),
              CartFailure(:final failure) => CartErrorView(
                key: const ValueKey('error'),
                message: failure.message,
                onRetry: () => context.read<CartCubit>().retry(),
              ),
              CartLoaded() => _CartBody(state: state),
            },
          );
        },
      ),
    );
  }
}

class _CartBody extends StatelessWidget {
  const _CartBody({required this.state});

  final CartLoaded state;

  @override
  Widget build(BuildContext context) {
    if (state.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<CartCubit>().refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.sizeOf(context).height * 0.18),
            CartEmptyView(
              onBrowse: () => AppNavigator.openTab(context, ShellTab.products),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (state.isSyncing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<CartCubit>().refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.md,
              ),
              itemCount: state.snapshot.lines.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final line = state.snapshot.lines[index];
                return CartLineTile(
                  line: line,
                  onIncrement: () =>
                      context.read<CartCubit>().increment(line.productId),
                  onDecrement: () =>
                      context.read<CartCubit>().decrement(line.productId),
                  onRemove: () {
                    final quantity = line.quantity;
                    context.read<CartCubit>().removeItem(line.productId);
                    AppMessenger.show(
                      context,
                      'Item removed',
                      action: SnackBarAction(
                        label: 'Undo',
                        onPressed: () {
                          context.read<CartCubit>().restoreItem(
                            productId: line.productId,
                            quantity: quantity,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        AppSurface(
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.sm,
              ),
              child: Column(
                children: [
                  CartTotalsCard(
                    totals: state.snapshot.totals,
                    showEstimateNote: false,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.primary(
                    label:
                        'Checkout · ${CartFormatters.money(state.snapshot.totals.estimatedTotal)}',
                    onPressed: () => context.pushNamed(Routes.checkout),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
