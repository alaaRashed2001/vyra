import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';

class AppCountBadge extends StatelessWidget {
  const AppCountBadge({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: context.colors.primaryColor,
      textColor: context.colors.onPrimaryColor,
      label: AnimatedSwitcher(
        duration: AppAnimations.fast,
        transitionBuilder: (child, animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: Text('$count', key: ValueKey(count)),
      ),
      child: child,
    );
  }
}
