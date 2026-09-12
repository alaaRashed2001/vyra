import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/widgets/app_button.dart';
import 'package:vyra/core/extension/text_style_extension.dart';

class AppDialogs {
  AppDialogs._();

  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: context.colors.cardColor,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
          title: Text(title, style: context.font18Bold),
          content: Text(
            message,
            style: context.font16Regular?.copyWith(
              color: context.colors.textSecondaryColor,
            ),
          ),
          actions: [
            AppButton.ghost(
              label: cancelLabel,
              expand: false,
              onPressed: () => Navigator.pop(context, false),
            ),
            AppButton.primary(
              label: confirmLabel,
              expand: false,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'OK',
    String? cancelLabel,
  }) {
    return showDialog<T>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: context.colors.cardColor,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
          title: Text(title, style: context.font18Bold),
          content: Text(
            message,
            style: context.font16Regular?.copyWith(
              color: context.colors.textSecondaryColor,
            ),
          ),
          actions: [
            if (cancelLabel != null)
              AppButton.ghost(
                label: cancelLabel,
                expand: false,
                onPressed: () => Navigator.pop(context),
              ),
            AppButton.primary(
              label: confirmLabel,
              expand: false,
              onPressed: () => Navigator.pop(context, true as T?),
            ),
          ],
        );
      },
    );
  }
}

class AppSheets {
  AppSheets._();

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: context.colors.cardColor,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.page,
            right: AppSpacing.page,
            bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Text(title, style: context.font18Bold),
                const SizedBox(height: AppSpacing.md),
              ],
              child,
            ],
          ),
        );
      },
    );
  }
}
