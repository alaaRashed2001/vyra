import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/app_color/app_color_dark.dart';
import 'package:vyra/core/design_system/app_color/app_color_light.dart';
import 'package:vyra/core/design_system/app_color/app_colors.dart';
import 'package:vyra/core/design_system/font_weight/font_weight_helper.dart';
import 'package:vyra/core/design_system/tokens/app_radius.dart';
import 'package:vyra/core/design_system/tokens/app_spacing.dart';
import 'package:vyra/core/design_system/typography/app_typography.dart';

class AppTheme {
  static ThemeData get lightTheme =>
      _build(AppColorLight.colors, Brightness.light);

  static ThemeData get darkTheme =>
      _build(AppColorDark.colors, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final textTheme = AppTypography.textTheme(
      primary: colors.textPrimaryColor,
      secondary: colors.textSecondaryColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      extensions: [colors],
      primaryColor: colors.primaryColor,
      scaffoldBackgroundColor: colors.backgroundColor,
      canvasColor: colors.backgroundColor,
      cardColor: colors.cardColor,
      dividerColor: colors.borderColor,
      splashFactory: InkRipple.splashFactory,
      textTheme: textTheme,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primaryColor,
        onPrimary: colors.onPrimaryColor,
        secondary: colors.accentColor,
        onSecondary: colors.onPrimaryColor,
        error: colors.dangerColor,
        onError: colors.onPrimaryColor,
        surface: colors.cardColor,
        onSurface: colors.textPrimaryColor,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: colors.backgroundColor,
        foregroundColor: colors.textPrimaryColor,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: colors.textPrimaryColor,
        ),
      ),
      iconTheme: IconThemeData(color: colors.textPrimaryColor),
      dividerTheme: DividerThemeData(
        color: colors.borderColor,
        space: 1,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 72,
        backgroundColor: colors.cardColor,
        indicatorColor: colors.surfaceMutedColor,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? colors.primaryColor : colors.textSecondaryColor,
            fontWeight: selected
                ? FontWeightHelper.semiBold
                : FontWeightHelper.medium,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colors.primaryColor : colors.textSecondaryColor,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceMutedColor,
        selectedColor: colors.primaryColor,
        labelStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
        side: BorderSide.none,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.primaryColor,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.onPrimaryColor,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.cardColor,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          foregroundColor: colors.onPrimaryColor,
          backgroundColor: colors.primaryColor,
          disabledBackgroundColor: colors.surfaceMutedColor,
          disabledForegroundColor: colors.textSecondaryColor,
          minimumSize: const Size(double.infinity, 54),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: textTheme.titleSmall,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primaryColor,
          minimumSize: const Size(double.infinity, 54),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          side: BorderSide(color: colors.borderColor),
          textStyle: textTheme.titleSmall,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primaryColor,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.cardColor,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: textTheme.bodySmall,
        labelStyle: textTheme.bodySmall,
        prefixIconColor: colors.textSecondaryColor,
        suffixIconColor: colors.textSecondaryColor,
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: colors.inputBorderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: colors.inputBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(
            color: colors.inputFocusedBorderColor,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: colors.inputErrorBorderColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: colors.inputErrorBorderColor),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primaryColor,
        strokeWidth: 2.2,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.onPrimaryColor;
          }
          return colors.cardColor;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primaryColor;
          }
          return colors.borderColor;
        }),
      ),
    );
  }
}
