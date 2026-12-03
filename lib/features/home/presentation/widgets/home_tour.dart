import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/di/injection_container.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/storage/local_storage.dart';

/// First-launch walkthrough of the home screen. Completion (finished or
/// dismissed) is persisted, so it never shows again until [reset] is called.
class HomeTour {
  HomeTour();

  final cart = GlobalKey();
  final search = GlobalKey();
  final categories = GlobalKey();
  final featured = GlobalKey();

  late final ShowcaseView _view = ShowcaseView.register(
    onFinish: markCompleted,
    onDismiss: (_) => markCompleted(),
    enableAutoScroll: true,
    overlayOpacity: 0.7,
    blurValue: 2,
  );

  static Future<bool> isCompleted() async =>
      await sl<LocalStorage>().readBool(StorageKeys.homeTourCompleted) ?? false;

  static Future<void> markCompleted() =>
      sl<LocalStorage>().writeBool(StorageKeys.homeTourCompleted, true);

  /// Explicit reset: the tour shows again on the next home load.
  static Future<void> reset() =>
      sl<LocalStorage>().delete(StorageKeys.homeTourCompleted);

  /// Must run before any [TourStep] builds: Showcase throws when unregistered.
  void register() => _view;

  /// Starts the tour if it was never completed. Call after first layout.
  Future<void> startIfFirstLaunch() async {
    if (await isCompleted()) return;
    _view.startShowCase([
      search,
      categories,
      featured,
      cart,
    ], delay: const Duration(milliseconds: 400));
  }

  void dispose() {
    _view.unregister();
  }
}

/// A themed [Showcase] step.
class TourStep extends StatelessWidget {
  const TourStep({
    super.key,
    required this.tourKey,
    required this.title,
    required this.description,
    required this.child,
    this.radius = AppRadius.md,
  });

  final GlobalKey tourKey;
  final String title;
  final String description;
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Showcase(
      key: tourKey,
      title: title,
      description: description,
      tooltipBackgroundColor: colors.cardColor,
      textColor: colors.textPrimaryColor,
      titleTextStyle: context.font16Bold,
      descTextStyle: context.font14Regular,
      targetBorderRadius: BorderRadius.circular(radius),
      targetPadding: const EdgeInsets.all(4),
      child: child,
    );
  }
}
