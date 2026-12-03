import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/design_system/widgets/app_badge.dart';
import 'package:vyra/core/design_system/widgets/app_card.dart';
import 'package:vyra/core/design_system/widgets/app_double_tap_like.dart';
import 'package:vyra/core/design_system/widgets/app_fly_to_cart.dart';
import 'package:vyra/core/design_system/widgets/app_haptics.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/core/routing/shell_tab.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';
import 'package:vyra/features/auth/presentation/login_args.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_cubit.dart';
import 'package:vyra/features/carts/presentation/cubit/cart_state.dart';
import 'package:vyra/features/home/presentation/navigation/app_navigator.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/presentation/cubit/favorites_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/product_details_state.dart';
import 'package:vyra/features/products/presentation/widgets/product_favorite_button.dart';
import 'package:vyra/features/products/presentation/widgets/product_feedback.dart';
import 'package:vyra/features/products/presentation/widgets/product_formatters.dart';
import 'package:vyra/features/products/presentation/widgets/product_network_image.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key, required this.productId, this.preview});

  final int productId;
  final Product? preview;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  // Fly-to-cart endpoints: the product image and the app-bar cart icon.
  final _imageKey = GlobalKey();
  final _cartKey = GlobalKey();

  int get productId => widget.productId;
  Product? get preview => widget.preview;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundColor,
      appBar: AppBar(
        title: const Text('Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              context.pop();
              return;
            }
            context.pushNamedAndRemoveUntil(
              Routes.main,
              predicate: (_) => false,
            );
          },
        ),
        actions: [
          ProductFavoriteButton(productId: productId),
          _CartAction(iconKey: _cartKey),
        ],
      ),
      body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
        builder: (context, state) {
          return switch (state) {
            ProductDetailsInitial() => _DetailsContent(
              imageKey: _imageKey,
              product: preview,
              isLoading: true,
            ),
            ProductDetailsLoading(:final preview) => _DetailsContent(
              imageKey: _imageKey,
              product: preview ?? this.preview,
              isLoading: true,
            ),
            ProductDetailsLoaded(:final product) => _DetailsContent(
              imageKey: _imageKey,
              product: product,
            ),
            ProductDetailsFailure(:final failure, :final preview) =>
              _DetailsContent(
                imageKey: _imageKey,
                product: preview ?? this.preview,
                errorMessage: failure.message,
                onRetry: () => context.read<ProductDetailsCubit>().retry(
                  productId,
                  preview: this.preview,
                ),
              ),
          };
        },
      ),
      bottomNavigationBar:
          BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
            builder: (context, state) {
              if (state is! ProductDetailsLoaded) {
                return const SizedBox.shrink();
              }
              return _AddToCartBar(
                product: state.product,
                imageKey: _imageKey,
                cartKey: _cartKey,
              );
            },
          ),
    );
  }
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({
    required this.imageKey,
    this.product,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  final GlobalKey imageKey;
  final Product? product;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (product == null && errorMessage != null) {
      return ProductErrorView(
        message: errorMessage!,
        onRetry: onRetry ?? () {},
      );
    }

    if (product == null) {
      return const ProductDetailsSkeleton();
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: ClipRRect(
              borderRadius: context.cardRadius,
              child: AppDoubleTapLike(
                onLike: () {
                  AppHaptics.medium();
                  context.read<FavoritesCubit>().like(product!.id);
                },
                child: AspectRatio(
                  aspectRatio: 1,
                  child: KeyedSubtree(
                    key: imageKey,
                    child: ProductNetworkImage(
                      imageUrl: product!.image,
                      productId: product!.id,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.lg,
              AppSpacing.page,
              AppSpacing.xxl,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: isLoading
                  ? const ProductDetailsSkeleton()
                  : errorMessage != null
                  ? ProductErrorView(
                      message: errorMessage!,
                      onRetry: onRetry ?? () {},
                    )
                  : _ProductDetailsBody(product: product!),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductDetailsBody extends StatelessWidget {
  const _ProductDetailsBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.category.toUpperCase(), style: context.overline),
        const SizedBox(height: AppSpacing.xs),
        Text(
          product.title,
          style: context.font28Bold?.copyWith(
            color: context.colors.textPrimaryColor,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Text(
              ProductFormatters.price(product.price),
              style: context.font22Bold,
            ),
            const Spacer(),
            Icon(Icons.star_rounded, color: context.colors.accentColor),
            const SizedBox(width: 4),
            Text(
              '${ProductFormatters.rating(product.rating.rate)}  ·  ${product.rating.count}',
              style: context.font16Regular,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Description', style: context.font18Bold),
        const SizedBox(height: AppSpacing.xs),
        Text(
          product.description,
          style: context.font16Regular?.copyWith(
            color: context.colors.textSecondaryColor,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}

class _CartAction extends StatelessWidget {
  const _CartAction({required this.iconKey});

  final GlobalKey iconKey;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final count = state is CartLoaded
            ? state.snapshot.totals.totalItems
            : 0;
        return IconButton(
          tooltip: 'Cart',
          onPressed: () => AppNavigator.openTab(context, ShellTab.cart),
          icon: AppCartBump(
            count: count,
            child: AppCountBadge(
              count: count,
              child: Icon(Icons.shopping_bag_outlined, key: iconKey),
            ),
          ),
        );
      },
    );
  }
}

class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({
    required this.product,
    required this.imageKey,
    required this.cartKey,
  });

  final Product product;
  final GlobalKey imageKey;
  final GlobalKey cartKey;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, auth) {
              if (auth is! Authenticated) {
                return AppButton.primary(
                  label: 'Sign in to add',
                  onPressed: () => context.pushNamed(
                    Routes.login,
                    arguments: LoginArgs(
                      redirectRoute: Routes.productPath(product.id),
                    ),
                  ),
                );
              }
              return AppAddToCartButton(
                onPressed: () async {
                  AppHaptics.medium();
                  final cart = context.read<CartCubit>();
                  // The count (and its bump) changes only once the item lands.
                  await AppFlyToCart.launch(
                    context,
                    from: imageKey,
                    to: cartKey,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: ColoredBox(
                        color: context.colors.surfaceMutedColor,
                        child: Image.network(
                          product.image,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  );
                  await cart.addProduct(
                    product,
                    userId: auth.session.userId ?? 0,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
