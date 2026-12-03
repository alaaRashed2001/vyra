import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/design_system/widgets/app_chip.dart';
import 'package:vyra/core/design_system/widgets/app_feedback.dart';
import 'package:vyra/core/design_system/widgets/app_page_body.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/widgets/app_shimmer.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_state.dart';
import 'package:vyra/features/home/presentation/cubit/home_cubit.dart';
import 'package:vyra/features/home/presentation/cubit/home_state.dart';
import 'package:vyra/features/home/presentation/cubit/shell_cubit.dart';
import 'package:vyra/features/home/presentation/widgets/home_tour.dart';
import 'package:vyra/features/home/presentation/navigation/app_navigator.dart';
import 'package:vyra/features/products/presentation/cubit/favorites_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/favorites_state.dart';
import 'package:vyra/features/products/presentation/widgets/category_visuals.dart';
import 'package:vyra/features/products/presentation/widgets/product_filters_bar.dart';
import 'package:vyra/features/products/presentation/widgets/product_horizontal_section.dart';
import 'package:vyra/features/products/presentation/widgets/product_list_tile_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<FavoritesCubit, FavoritesState>(
      listenWhen: (previous, current) => previous.ids != current.ids,
      listener: (context, _) => context.read<HomeCubit>().refreshLocal(),
      child: Scaffold(
        backgroundColor: context.colors.backgroundColor,
        body: SafeArea(
          child: AppPageBody(
            child: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                return AnimatedSwitcher(
                  duration: AppAnimations.medium,
                  child: switch (state) {
                    HomeInitial() || HomeLoading() => const _HomeSkeleton(),
                    HomeFailure(:final failure) => AppErrorState(
                      message: failure.message,
                      offline: failure is NetworkFailure,
                      onRetry: () => context.read<HomeCubit>().retry(),
                    ),
                    HomeLoaded() => _HomeBody(state: state),
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody({required this.state});

  final HomeLoaded state;

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  final _tour = HomeTour();

  HomeLoaded get state => widget.state;

  @override
  void initState() {
    super.initState();
    _tour.register();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // The shell builds every tab; only tour the one the user is on.
      if (context.read<ShellCubit>().state != ShellTab.home) return;
      _tour.startIfFirstLaunch();
    });
  }

  @override
  void dispose() {
    _tour.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = state.catalog;
    final auth = context.watch<AuthCubit>().state;
    final name = auth is Authenticated
        ? (auth.session.displayName ?? 'there')
        : 'there';

    return RefreshIndicator(
      color: context.colors.primaryColor,
      onRefresh: () => context.read<HomeCubit>().refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.md,
                AppSpacing.page,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Good to see you', style: context.overline),
                        Text(
                          name,
                          style: context.font28Bold?.copyWith(
                            color: context.colors.textPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  BlocBuilder<CartCubit, CartState>(
                    builder: (context, cartState) {
                      final count = cartState is CartLoaded
                          ? cartState.snapshot.totals.totalItems
                          : 0;
                      return TourStep(
                        tourKey: _tour.cart,
                        title: 'Your cart',
                        description: 'Everything you add lands here.',
                        child: AppIconButton(
                          icon: Icons.shopping_bag_outlined,
                          tooltip: 'Cart',
                          onPressed: () =>
                              AppNavigator.openTab(context, ShellTab.cart),
                          badgeCount: count,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xs,
                AppSpacing.page,
                AppSpacing.md,
              ),
              child: TourStep(
                tourKey: _tour.search,
                title: 'Search',
                description: 'Find any product instantly.',
                child: ProductSearchField(
                  onChanged: context.read<HomeCubit>().search,
                ),
              ),
            ),
          ),
          if (state.query.trim().isNotEmpty)
            SliverToBoxAdapter(
              child: catalog.searchResults.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: AppEmptyState(
                        title: 'No matches',
                        message: 'Try a different search.',
                        icon: Icons.search_off_outlined,
                      ),
                    )
                  : Column(
                      children: [
                        for (final product in catalog.searchResults)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.page,
                              0,
                              AppSpacing.page,
                              AppSpacing.sm,
                            ),
                            child: ProductListTileCard(product: product),
                          ),
                      ],
                    ),
            )
          else ...[
            if (catalog.categories.isNotEmpty)
              SliverToBoxAdapter(
                child: TourStep(
                  tourKey: _tour.categories,
                  title: 'Categories',
                  description: 'Jump straight into a category.',
                  child: SizedBox(
                    height: 118,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.page,
                      ),
                      itemCount: catalog.categories.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final category = catalog.categories[index];
                        return AppCategoryCard(
                          label: category,
                          icon: CategoryVisuals.iconFor(category),
                          onTap: () => AppNavigator.openTab(
                            context,
                            ShellTab.products,
                            category: category,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: TourStep(
                tourKey: _tour.featured,
                title: 'Featured picks',
                description:
                    'Tap a product to open it. Double-tap its photo to like it.',
                child: ProductHorizontalSection(
                  title: 'Featured',
                  subtitle: 'From the live catalog',
                  products: catalog.featured,
                  onSeeAll: () =>
                      AppNavigator.openTab(context, ShellTab.products),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ProductHorizontalSection(
                title: 'Trending',
                subtitle: 'Most reviewed items',
                products: catalog.trending,
              ),
            ),
            SliverToBoxAdapter(
              child: ProductHorizontalSection(
                title: 'Highest rated',
                subtitle: 'Sorted by rating',
                products: catalog.topRated,
              ),
            ),
            SliverToBoxAdapter(
              child: ProductHorizontalSection(
                title: 'Best prices',
                subtitle: 'Lowest catalog prices — not a backend discount',
                products: catalog.bestPrices,
              ),
            ),
            SliverToBoxAdapter(
              child: ProductHorizontalSection(
                title: 'Recently viewed',
                subtitle: 'Saved on this device',
                products: catalog.recentlyViewed,
              ),
            ),
            SliverToBoxAdapter(
              child: ProductHorizontalSection(
                title: 'Favorites',
                products: catalog.favorites,
              ),
            ),
            SliverToBoxAdapter(
              child: ProductHorizontalSection(
                title: 'Recommended',
                subtitle: 'Based on recent views and favorites',
                products: catalog.recommended,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
          ],
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        const AppShimmerBox(height: 18, width: 120),
        const SizedBox(height: AppSpacing.xs),
        const AppShimmerBox(height: 32, width: 180),
        const SizedBox(height: AppSpacing.lg),
        const AppShimmerBox(height: 54),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, _) => const AppShimmerBox(width: 132, height: 100),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const AppShimmerBox(height: 22, width: 140),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, _) => const AppShimmerBox(width: 168, height: 220),
          ),
        ),
      ],
    );
  }
}
