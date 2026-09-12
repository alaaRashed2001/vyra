import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/app_color/app_colors.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';

extension ThemeExtension on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  TextTheme get texts => Theme.of(this).textTheme;

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  EdgeInsets get pagePadding =>
      const EdgeInsets.symmetric(horizontal: AppSpacing.page);

  BorderRadius get cardRadius => AppRadius.mdAll;
}
