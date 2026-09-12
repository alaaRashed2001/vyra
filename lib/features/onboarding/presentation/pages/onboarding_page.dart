import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_animations.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/design_system/widgets/app_haptics.dart';
import 'package:vyra/core/design_system/widgets/app_motion.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/routing/launch_intent.dart';
import 'package:vyra/core/routing/routes.dart';
import 'package:vyra/core/di/injection_container.dart';
import 'package:vyra/features/onboarding/presentation/cubit/onboarding_cubit.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  var _index = 0;

  static const _slides = [
    (
      icon: Icons.auto_awesome_outlined,
      title: 'A quieter kind of store',
      body: 'Browse a curated catalog with space, proportion, and calm detail.',
    ),
    (
      icon: Icons.favorite_border_rounded,
      title: 'Saved on this device',
      body:
          'Favorites, recent views, and your cart stay local when the network drops.',
    ),
    (
      icon: Icons.shopping_bag_outlined,
      title: 'Checkout, made simple',
      body:
          'Review, confirm, and place a simulated order. Fake Store does not charge or sync orders.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    AppHaptics.medium();
    await context.read<OnboardingCubit>().complete();
    if (!mounted) return;
    final pending = sl<LaunchIntent>().consume();
    context.pushNamedAndRemoveUntil(
      pending ?? Routes.main,
      predicate: (_) => false,
    );
  }

  void _next() {
    if (_index >= _slides.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: AppAnimations.medium,
      curve: AppAnimations.standard,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppButton.ghost(
                  label: 'Skip',
                  expand: false,
                  onPressed: _finish,
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return AppFadeSlide(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                color: context.colors.cardColor,
                                borderRadius: AppRadius.xlAll,
                              ),
                              child: Icon(
                                slide.icon,
                                size: 36,
                                color: context.colors.accentColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: context.font34Bold?.copyWith(
                                color: context.colors.textPrimaryColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              slide.body,
                              textAlign: TextAlign.center,
                              style: context.font16Regular?.copyWith(
                                color: context.colors.textSecondaryColor,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: AppAnimations.fast,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 6,
                      width: i == _index ? 22 : 6,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? context.colors.primaryColor
                            : context.colors.borderColor,
                        borderRadius: AppRadius.pillAll,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton.primary(
                label: _index == _slides.length - 1 ? 'Enter Vyra' : 'Continue',
                onPressed: _next,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
