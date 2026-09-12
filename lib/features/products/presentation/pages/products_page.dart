import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/products/domain/entities/product_sort.dart';
import 'package:vyra/features/products/presentation/cubit/products_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/products_state.dart';
import 'package:vyra/features/products/presentation/widgets/product_catalog_body.dart';
import 'package:vyra/features/products/presentation/widgets/product_feedback.dart';
import 'package:vyra/features/products/presentation/widgets/product_filters_bar.dart';
import 'package:vyra/features/products/presentation/widgets/product_formatters.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          BlocBuilder<ProductsCubit, ProductsState>(
            buildWhen: (previous, current) {
              return previous is ProductsLoaded &&
                      current is ProductsLoaded &&
                      previous.isGrid != current.isGrid ||
                  current is ProductsLoaded && previous is! ProductsLoaded;
            },
            builder: (context, state) {
              final isGrid = state is ProductsLoaded ? state.isGrid : true;
              return IconButton(
                tooltip: isGrid ? 'List view' : 'Grid view',
                onPressed: state is ProductsLoaded
                    ? () => context.read<ProductsCubit>().toggleLayout()
                    : null,
                icon: Icon(isGrid ? Icons.view_list_outlined : Icons.grid_view),
              );
            },
          ),
          PopupMenuButton<ProductSort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            onSelected: (sort) =>
                context.read<ProductsCubit>().changeSort(sort),
            itemBuilder: (context) {
              return ProductSort.values.map((sort) {
                return PopupMenuItem(
                  value: sort,
                  child: Text(ProductFormatters.sortLabel(sort)),
                );
              }).toList();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.xs,
              AppSpacing.page,
              AppSpacing.xs,
            ),
            child: ProductSearchField(
              onChanged: (query) => context.read<ProductsCubit>().search(query),
            ),
          ),
          BlocBuilder<ProductsCubit, ProductsState>(
            buildWhen: (previous, current) {
              if (current is! ProductsLoaded) return false;
              if (previous is! ProductsLoaded) return true;
              return previous.categories != current.categories ||
                  previous.selectedCategory != current.selectedCategory;
            },
            builder: (context, state) {
              if (state is! ProductsLoaded || state.categories.isEmpty) {
                return const SizedBox.shrink();
              }
              return ProductCategoryChips(
                categories: state.categories,
                selectedCategory: state.selectedCategory,
                onSelected: context.read<ProductsCubit>().selectCategory,
              );
            },
          ),
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: switch (state) {
                    ProductsInitial() || ProductsLoading() =>
                      const ProductGridSkeleton(key: ValueKey('loading')),
                    ProductsFailure(:final failure) => ProductErrorView(
                      key: const ValueKey('error'),
                      message: failure.message,
                      onRetry: () => context.read<ProductsCubit>().retry(),
                      offline: failure is NetworkFailure,
                    ),
                    ProductsLoaded() => ProductCatalogBody(
                      key: const ValueKey('loaded'),
                      state: state,
                    ),
                  },
                );
              },
            ),
          ),
        ],
      ),
      backgroundColor: context.colors.backgroundColor,
    );
  }
}
