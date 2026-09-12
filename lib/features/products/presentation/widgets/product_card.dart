import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_shadows.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/presentation/widgets/product_favorite_button.dart';
import 'package:vyra/features/products/presentation/widgets/product_formatters.dart';
import 'package:vyra/features/products/presentation/widgets/product_network_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: () =>
          context.pushNamed(Routes.productPath(product.id), arguments: product),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.cardColor,
          borderRadius: AppRadius.mdAll,
          boxShadow: AppShadows.soft(context.colors),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ProductNetworkImage(
                      imageUrl: product.image,
                      productId: product.id,
                    ),
                  ),
                  PositionedDirectional(
                    top: 4,
                    end: 4,
                    child: ProductFavoriteButton(
                      productId: product.id,
                      compact: true,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.overline,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.font14Bold?.copyWith(
                      color: context.colors.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    ProductFormatters.price(product.price),
                    style: context.font16Bold?.copyWith(
                      color: context.colors.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: context.colors.accentColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${ProductFormatters.rating(product.rating.rate)}  ·  ${product.rating.count}',
                        style: context.font14Regular,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
