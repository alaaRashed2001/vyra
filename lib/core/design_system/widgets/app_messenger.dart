import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';

enum AppMessageTone { neutral, success, danger }

class AppMessenger {
  AppMessenger._();

  static void show(
    BuildContext context,
    String message, {
    AppMessageTone tone = AppMessageTone.neutral,
    SnackBarAction? action,
  }) {
    final colors = context.colors;
    final background = switch (tone) {
      AppMessageTone.neutral => colors.primaryColor,
      AppMessageTone.success => colors.successColor,
      AppMessageTone.danger => colors.dangerColor,
    };

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: background,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          action: action,
        ),
      );
  }

  static void success(BuildContext context, String message) {
    show(context, message, tone: AppMessageTone.success);
  }

  static void error(BuildContext context, String message) {
    show(context, message, tone: AppMessageTone.danger);
  }
}
