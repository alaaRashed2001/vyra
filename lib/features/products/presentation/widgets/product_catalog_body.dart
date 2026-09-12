import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/presentation/cubit/products_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/products_state.dart';
import 'package:vyra/features/products/presentation/widgets/product_card.dart';
import 'package:vyra/features/products/presentation/widgets/product_feedback.dart';
import 'package:vyra/features/products/presentation/widgets/product_formatters.dart';
import 'package:vyra/features/products/presentation/widgets/product_list_tile_card.dart';

class ProductCatalogBody extends StatelessWidget {
  const ProductCatalogBody({super.key, required this.state});

  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    if (state.hasNoSearchResults) {
      return _RefreshableMessage(
        child: const ProductEmptyView(
          title: 'No matches',
          message: 'Try a different search or category.',
        ),
      );
    }

    if (state.isEmpty) {
      return _RefreshableMessage(
        child: const ProductEmptyView(
          title: 'No products',
          message: 'There are no products in this catalog yet.',
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        final reachedEnd =
            metrics.maxScrollExtent <= 0 ||
            metrics.pixels >= metrics.maxScrollExtent - 240;
        if (reachedEnd) {
          context.read<ProductsCubit>().loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () => context.read<ProductsCubit>().refresh(),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: state.isGrid
              ? _ProductGrid(
                  key: const ValueKey('grid'),
                  products: state.products,
                )
              : _ProductList(
                  key: const ValueKey('list'),
                  products: state.products,
                ),
        ),
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = ProductLayout.gridCount(constraints.maxWidth);
        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xs,
                AppSpacing.page,
                AppSpacing.md,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: count,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 0.62,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => AppStaggeredItem(
                    index: index,
                    child: ProductCard(product: products[index]),
                  ),
                  childCount: products.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: _LoadMoreFooter()),
          ],
        );
      },
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xs,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      itemCount: products.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == products.length) {
          return const _LoadMoreFooter();
        }
        return AppStaggeredItem(
          index: index,
          child: ProductListTileCard(product: products[index]),
        );
      },
    );
  }
}

class _RefreshableMessage extends StatelessWidget {
  const _RefreshableMessage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<ProductsCubit>().refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.2),
          child,
        ],
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProductsCubit>().state;
    if (state is! ProductsLoaded) {
      return const SizedBox(height: 24);
    }

    if (state.isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: context.colors.primaryColor,
            ),
          ),
        ),
      );
    }

    if (!state.hasMore) {
      return const SizedBox(height: 24);
    }

    return const SizedBox(height: 24);
  }
}
