import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';

class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        pageBuilder: (context, _, _) => builder(context),
        transitionDuration: AppAnimations.medium,
        reverseTransitionDuration: AppAnimations.fast,
        transitionsBuilder: (context, animation, _, child) {
          return AppAnimations.fadeSlide(
            animation: CurvedAnimation(
              parent: animation,
              curve: AppAnimations.enter,
            ),
            child: child,
            begin: const Offset(0, 0.02),
          );
        },
      );
}
