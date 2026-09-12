import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/widgets/app_shimmer.dart';
import 'package:vyra/features/products/presentation/widgets/product_hero.dart';

class ProductNetworkImage extends StatelessWidget {
  const ProductNetworkImage({
    super.key,
    required this.imageUrl,
    required this.productId,
    this.heroEnabled = true,
    this.fit = BoxFit.contain,
  });

  final String imageUrl;
  final int productId;
  final bool heroEnabled;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final image = ColoredBox(
      color: context.colors.surfaceMutedColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Image.network(
          imageUrl,
          fit: fit,
          errorBuilder: (_, _, _) => Icon(
            Icons.image_not_supported_outlined,
            color: context.colors.textSecondaryColor,
          ),
          loadingBuilder: (context, child, progress) {
            if (progress == null) {
              return AnimatedOpacity(
                opacity: 1,
                duration: const Duration(milliseconds: 280),
                child: child,
              );
            }
            return const AppShimmerBox(borderRadius: AppRadius.sm);
          },
        ),
      ),
    );

    if (!heroEnabled) return image;

    return Hero(
      tag: ProductHero.image(productId),
      flightShuttleBuilder: (context, animation, direction, from, to) {
        return FadeTransition(opacity: animation, child: to.widget);
      },
      child: Material(color: Colors.transparent, child: image),
    );
  }
}
