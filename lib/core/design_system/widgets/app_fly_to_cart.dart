import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';

/// Flies [child] from the widget behind [from] to the widget behind [to]
/// along a quadratic Bezier curve, on top of the whole app (root [Overlay]).
class AppFlyToCart {
  AppFlyToCart._();

  /// Completes when the item arrives (or immediately when the animation is
  /// skipped: reduced motion, unattached keys, or no overlay).
  static Future<void> launch(
    BuildContext context, {
    required GlobalKey from,
    required GlobalKey to,
    required Widget child,
    double size = 72,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) return Future.value();

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final overlayBox = overlay?.context.findRenderObject();
    final start = _globalCenter(from);
    final end = _globalCenter(to);
    if (overlay == null ||
        overlayBox is! RenderBox ||
        start == null ||
        end == null) {
      return Future.value();
    }

    final done = Completer<void>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FlyingItem(
        start: overlayBox.globalToLocal(start),
        end: overlayBox.globalToLocal(end),
        size: size,
        onArrived: () {
          entry.remove();
          entry.dispose();
        },
        onDisposed: () {
          if (!done.isCompleted) done.complete();
        },
        child: child,
      ),
    );
    overlay.insert(entry);
    return done.future;
  }

  static Offset? _globalCenter(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }
}

class _FlyingItem extends StatefulWidget {
  const _FlyingItem({
    required this.start,
    required this.end,
    required this.size,
    required this.onArrived,
    required this.onDisposed,
    required this.child,
  });

  final Offset start;
  final Offset end;
  final double size;
  final VoidCallback onArrived;
  final VoidCallback onDisposed;
  final Widget child;

  @override
  State<_FlyingItem> createState() => _FlyingItemState();
}

class _FlyingItemState extends State<_FlyingItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: AppAnimations.fly,
  );
  late final Offset _control = Offset(
    (widget.start.dx + widget.end.dx) / 2,
    (widget.start.dy < widget.end.dy ? widget.start.dy : widget.end.dy) - 140,
  );

  @override
  void initState() {
    super.initState();
    _ctrl.forward().whenComplete(widget.onArrived);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    widget.onDisposed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        final a = Offset.lerp(widget.start, _control, t)!;
        final b = Offset.lerp(_control, widget.end, t)!;
        final pos = Offset.lerp(a, b, t)!;
        final scale = 1 - 0.6 * t;
        return Stack(
          children: [
            Positioned(
              left: pos.dx - widget.size / 2,
              top: pos.dy - widget.size / 2,
              width: widget.size,
              height: widget.size,
              child: IgnorePointer(
                child: Transform.scale(scale: scale, child: child),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Pops [child] (1 → 1.3 → 1) whenever [count] increases.
class AppCartBump extends StatefulWidget {
  const AppCartBump({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  State<AppCartBump> createState() => _AppCartBumpState();
}

class _AppCartBumpState extends State<AppCartBump>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: AppAnimations.medium,
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 60),
  ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

  @override
  void didUpdateWidget(AppCartBump oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count > oldWidget.count &&
        !MediaQuery.disableAnimationsOf(context)) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}
