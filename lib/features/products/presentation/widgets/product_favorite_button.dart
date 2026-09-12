import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';
import 'package:vyra/core/design_system/widgets/app_haptics.dart';
import 'package:vyra/features/products/presentation/cubit/favorites_cubit.dart';
import 'package:vyra/features/products/presentation/cubit/favorites_state.dart';

class ProductFavoriteButton extends StatelessWidget {
  const ProductFavoriteButton({
    super.key,
    required this.productId,
    this.compact = false,
  });

  final int productId;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      buildWhen: (previous, current) {
        return previous.isFavorite(productId) != current.isFavorite(productId);
      },
      builder: (context, state) {
        final isFavorite = state.isFavorite(productId);
        return IconButton(
          tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
          visualDensity: compact
              ? VisualDensity.compact
              : VisualDensity.standard,
          onPressed: () {
            AppHaptics.light();
            context.read<FavoritesCubit>().toggle(productId);
          },
          icon: AnimatedSwitcher(
            duration: AppAnimations.fast,
            transitionBuilder: (child, animation) {
              return ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: AppAnimations.emphasized,
                ),
                child: child,
              );
            },
            child: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              key: ValueKey(isFavorite),
              color: isFavorite
                  ? context.colors.dangerColor
                  : context.colors.textSecondaryColor,
            ),
          ),
        );
      },
    );
  }
}
