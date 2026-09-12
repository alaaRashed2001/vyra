import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/app_color/app_colors.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';

class AppShadows {
  AppShadows._();

  static List<BoxShadow> card(AppColors colors) {
    return [
      BoxShadow(
        color: colors.shadowColor,
        blurRadius: 24,
        offset: const Offset(0, 10),
        spreadRadius: -8,
      ),
    ];
  }

  static List<BoxShadow> soft(AppColors colors) {
    return [
      BoxShadow(
        color: colors.shadowColor,
        blurRadius: 16,
        offset: const Offset(0, 6),
        spreadRadius: -6,
      ),
    ];
  }

  static List<BoxShadow> bar(AppColors colors) {
    return [
      BoxShadow(
        color: colors.shadowColor,
        blurRadius: 20,
        offset: const Offset(0, -4),
        spreadRadius: -8,
      ),
    ];
  }

  static BoxDecoration cardDecoration(AppColors colors) {
    return BoxDecoration(
      color: colors.cardColor,
      borderRadius: AppRadius.mdAll,
      boxShadow: card(colors),
    );
  }
}
