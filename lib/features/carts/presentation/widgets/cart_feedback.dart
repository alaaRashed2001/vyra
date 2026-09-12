import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_feedback.dart';
import 'package:vyra/core/widgets/app_shimmer.dart';

class CartSkeleton extends StatelessWidget {
  const CartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, _) {
        return Container(
          height: 108,
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: context.colors.cardColor,
            borderRadius: AppRadius.mdAll,
          ),
          child: const Row(
            children: [
              AppShimmerBox(width: 84, height: 84, borderRadius: 12),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmerBox(height: 16, width: double.infinity),
                    SizedBox(height: 8),
                    AppShimmerBox(height: 14, width: 96),
                    Spacer(),
                    AppShimmerBox(height: 28, width: 120),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CartErrorView extends StatelessWidget {
  const CartErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppErrorState(message: message, onRetry: onRetry);
  }
}

class CartEmptyView extends StatelessWidget {
  const CartEmptyView({super.key, this.onBrowse});

  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.shopping_bag_outlined,
      title: 'Your cart is empty',
      message: 'Add products to review your order and check out.',
      actionLabel: onBrowse == null ? null : 'Browse products',
      onAction: onBrowse,
    );
  }
}
