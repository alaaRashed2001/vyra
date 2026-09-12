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

class ProductListTileCard extends StatelessWidget {
  const ProductListTileCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: () =>
          context.pushNamed(Routes.productPath(product.id), arguments: product),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: context.colors.cardColor,
          borderRadius: AppRadius.mdAll,
          boxShadow: AppShadows.soft(context.colors),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: ClipRRect(
                borderRadius: AppRadius.smAll,
                child: ProductNetworkImage(
                  imageUrl: product.image,
                  productId: product.id,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.category.toUpperCase(), style: context.overline),
                  const SizedBox(height: 4),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.font16Bold?.copyWith(
                      color: context.colors.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    ProductFormatters.price(product.price),
                    style: context.font16Bold,
                  ),
                ],
              ),
            ),
            ProductFavoriteButton(productId: product.id),
          ],
        ),
      ),
    );
  }
}
