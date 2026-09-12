import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';
import 'package:vyra/core/design_system/widgets/app_haptics.dart';

class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.985,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final BorderRadius? borderRadius;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap == null
          ? null
          : () {
              AppHaptics.selection();
              widget.onTap?.call();
            },
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null
          ? null
          : () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: AppAnimations.fast,
        curve: AppAnimations.standard,
        child: widget.child,
      ),
    );
  }
}

class AppFadeSlide extends StatelessWidget {
  const AppFadeSlide({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 12),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    final begin = context.isRtl ? Offset(-offset.dx, offset.dy) : offset;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppAnimations.slow + delay,
      curve: AppAnimations.enter,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(begin.dx * (1 - value), begin.dy * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class AppStaggeredItem extends StatelessWidget {
  const AppStaggeredItem({
    super.key,
    required this.index,
    required this.child,
    this.maxDelay = const Duration(milliseconds: 240),
  });

  final int index;
  final Widget child;
  final Duration maxDelay;

  @override
  Widget build(BuildContext context) {
    final delayMs = (36 * index).clamp(0, maxDelay.inMilliseconds);
    return AppFadeSlide(
      delay: Duration(milliseconds: delayMs),
      offset: const Offset(0, 10),
      child: child,
    );
  }
}

class AppAnimatedCounter extends StatelessWidget {
  const AppAnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.fractionDigits = 0,
  });

  final double value;
  final TextStyle? style;
  final String prefix;
  final int fractionDigits;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: AppAnimations.slow,
      curve: AppAnimations.standard,
      builder: (context, animated, _) {
        final text = fractionDigits == 0
            ? animated.round().toString()
            : animated.toStringAsFixed(fractionDigits);
        return Text('$prefix$text', style: style);
      },
    );
  }
}
