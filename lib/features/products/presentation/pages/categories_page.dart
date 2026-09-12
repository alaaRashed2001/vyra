import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_breakpoints.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_chip.dart';
import 'package:vyra/core/design_system/widgets/app_feedback.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';
import 'package:vyra/core/design_system/widgets/app_page_body.dart';
import 'package:vyra/core/routing/shell_tab.dart';
import 'package:vyra/core/widgets/app_shimmer.dart';
import 'package:vyra/features/home/presentation/navigation/app_navigator.dart';
import 'package:vyra/features/products/presentation/cubit/products_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/products_state.dart';
import 'package:vyra/features/products/presentation/widgets/category_visuals.dart';
import 'package:vyra/core/error/failures.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundColor,
      appBar: AppBar(title: const Text('Categories')),
      body: AppPageBody(
        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: switch (state) {
                ProductsInitial() ||
                ProductsLoading() => const _CategoriesSkeleton(),
                ProductsFailure(:final failure) => AppErrorState(
                  message: failure.message,
                  offline: failure is NetworkFailure,
                  onRetry: () => context.read<ProductsCubit>().retry(),
                ),
                ProductsLoaded() => _CategoriesGrid(
                  categories: state.categories,
                ),
              },
            );
          },
        ),
      ),
    );
  }
}

class _CategoriesGrid extends StatelessWidget {
  const _CategoriesGrid({required this.categories});

  final List<String> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const AppEmptyState(
        icon: Icons.category_outlined,
        title: 'No categories',
        message: 'Categories will appear here once the catalog is available.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = AppBreakpoints.isTablet(constraints.maxWidth) ? 3 : 2;
        return RefreshIndicator(
          color: context.colors.primaryColor,
          onRefresh: () => context.read<ProductsCubit>().refresh(),
          child: GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.page),
            itemCount: categories.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final category = categories[index];
              return AppStaggeredItem(
                index: index,
                child: AppCategoryTile(
                  label: category,
                  icon: CategoryVisuals.iconFor(category),
                  subtitle: 'Browse collection',
                  onTap: () => AppNavigator.openTab(
                    context,
                    ShellTab.products,
                    category: category,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _CategoriesSkeleton extends StatelessWidget {
  const _CategoriesSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.page),
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (_, _) => const AppShimmerBox(borderRadius: 20),
    );
  }
}
