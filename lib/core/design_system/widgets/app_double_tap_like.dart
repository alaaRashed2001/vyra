import 'package:flutter/material.dart';

/// Double-tap on [child] calls [onLike] and bursts a heart over it.
/// The heart is feedback only: [onLike] must be idempotent (never un-like).
class AppDoubleTapLike extends StatefulWidget {
  const AppDoubleTapLike({
    super.key,
    required this.onLike,
    required this.child,
  });

  final VoidCallback onLike;
  final Widget child;

  @override
  State<AppDoubleTapLike> createState() => _AppDoubleTapLikeState();
}

class _AppDoubleTapLikeState extends State<AppDoubleTapLike>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: 1.5,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 40,
    ),
    TweenSequenceItem(tween: Tween(begin: 1.5, end: 1.0), weight: 20),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
  ]).animate(_controller);

  late final Animation<double> _fade = Tween(begin: 1.0, end: 0.0).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.8, 1.0)),
  );

  void _onDoubleTap() {
    widget.onLike();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: _onDoubleTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          widget.child,
          IgnorePointer(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.white,
                  size: 110,
                  shadows: [Shadow(blurRadius: 24, color: Colors.black38)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
