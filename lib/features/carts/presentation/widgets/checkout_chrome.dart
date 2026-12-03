import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/text_style_extension.dart';

class CheckoutSuccessAnimation extends StatefulWidget {
  const CheckoutSuccessAnimation({super.key});

  @override
  State<CheckoutSuccessAnimation> createState() =>
      _CheckoutSuccessAnimationState();
}

class _CheckoutSuccessAnimationState extends State<CheckoutSuccessAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _check;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.55, curve: Curves.elasticOut),
    );
    _check = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return ScaleTransition(
          scale: _scale,
          child: Container(
            width: 108,
            height: 108,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.primaryColor,
            ),
            child: FadeTransition(
              opacity: _check,
              child: ScaleTransition(
                scale: _check,
                child: Icon(
                  Icons.check_rounded,
                  size: 56,
                  color: context.colors.onPrimaryColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class CheckoutStepHeader extends StatelessWidget {
  const CheckoutStepHeader({
    super.key,
    required this.stepIndex,
    required this.title,
    required this.subtitle,
  });

  final int stepIndex;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (index) {
            final selected = index <= stepIndex;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                height: 4,
                margin: EdgeInsetsDirectional.only(end: index == 4 ? 0 : 6),
                decoration: BoxDecoration(
                  color: selected
                      ? context.colors.primaryColor
                      : context.colors.borderColor,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: context.font22Bold?.copyWith(
            color: context.colors.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: context.font16Regular?.copyWith(
            color: context.colors.textSecondaryColor,
          ),
        ),
      ],
    );
  }
}
