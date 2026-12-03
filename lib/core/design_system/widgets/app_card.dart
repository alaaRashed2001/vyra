import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_shadows.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.card),
      decoration: BoxDecoration(
        color: context.colors.cardColor,
        borderRadius: AppRadius.mdAll,
        // Hairline on every card: shadows alone vanish on the dark surface.
        border: Border.all(color: context.colors.borderColor),
        boxShadow: elevated ? AppShadows.soft(context.colors) : null,
      ),
      child: child,
    );

    if (onTap == null) return card;
    return AppPressable(onTap: onTap, child: card);
  }
}

class AppSurface extends StatelessWidget {
  const AppSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.cardColor,
        boxShadow: AppShadows.bar(context.colors),
      ),
      child: child,
    );
  }
}
