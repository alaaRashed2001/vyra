import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/products/presentation/widgets/product_card.dart';

class ProductShowcaseCard extends StatelessWidget {
  const ProductShowcaseCard({
    super.key,
    required this.product,
    this.width = 176,
  });

  final Product product;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ProductCard(product: product),
    );
  }
}

class ProductHorizontalSection extends StatelessWidget {
  const ProductHorizontalSection({
    super.key,
    required this.title,
    required this.products,
    this.subtitle,
    this.onSeeAll,
  });

  final String title;
  final String? subtitle;
  final List<Product> products;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.font22Bold?.copyWith(
                        color: context.colors.textPrimaryColor,
                      ),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: context.font14Regular),
                  ],
                ),
              ),
              if (onSeeAll != null)
                AppButton.ghost(
                  label: 'See all',
                  expand: false,
                  onPressed: onSeeAll,
                ),
            ],
          ),
        ),
        SizedBox(
          height: 278,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              return AppStaggeredItem(
                index: index,
                child: ProductShowcaseCard(product: products[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}
