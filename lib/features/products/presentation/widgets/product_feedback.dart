import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_feedback.dart';
import 'package:vyra/core/widgets/app_shimmer.dart';
import 'package:vyra/features/products/presentation/widgets/product_formatters.dart';

class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = ProductLayout.gridCount(constraints.maxWidth);
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.xs,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          itemCount: count * 3,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 0.62,
          ),
          itemBuilder: (_, _) {
            return Container(
              decoration: BoxDecoration(
                color: context.colors.cardColor,
                borderRadius: AppRadius.mdAll,
              ),
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: AppShimmerBox(borderRadius: AppRadius.sm)),
                  SizedBox(height: AppSpacing.sm),
                  AppShimmerBox(height: 14, width: double.infinity),
                  SizedBox(height: AppSpacing.xs),
                  AppShimmerBox(height: 14, width: 96),
                  SizedBox(height: AppSpacing.xs),
                  AppShimmerBox(height: 12, width: 72),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class ProductDetailsSkeleton extends StatelessWidget {
  const ProductDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppShimmerBox(height: 18, width: 160),
          SizedBox(height: AppSpacing.sm),
          AppShimmerBox(height: 22, width: 120),
          SizedBox(height: AppSpacing.md),
          AppShimmerBox(height: 14, width: double.infinity),
          SizedBox(height: AppSpacing.xs),
          AppShimmerBox(height: 14, width: double.infinity),
          SizedBox(height: AppSpacing.xs),
          AppShimmerBox(height: 14, width: 220),
        ],
      ),
    );
  }
}

class ProductErrorView extends StatelessWidget {
  const ProductErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.offline = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    return AppErrorState(message: message, onRetry: onRetry, offline: offline);
  }
}

class ProductEmptyView extends StatelessWidget {
  const ProductEmptyView({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.inventory_2_outlined,
      title: title,
      message: message,
    );
  }
}
