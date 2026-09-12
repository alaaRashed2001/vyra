import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primaryColor,
    required this.onPrimaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.cardColor,
    required this.surfaceMutedColor,
    required this.inputBorderColor,
    required this.inputFocusedBorderColor,
    required this.inputErrorBorderColor,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.borderColor,
    required this.selectedBackgroundColor,
    required this.iconBackgroundColor,
    required this.successColor,
    required this.dangerColor,
    required this.shadowColor,
    required this.overlayColor,
  });

  final Color primaryColor;
  final Color onPrimaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final Color cardColor;
  final Color surfaceMutedColor;
  final Color inputBorderColor;
  final Color inputErrorBorderColor;
  final Color inputFocusedBorderColor;
  final Color textPrimaryColor;
  final Color textSecondaryColor;
  final Color borderColor;
  final Color selectedBackgroundColor;
  final Color iconBackgroundColor;
  final Color successColor;
  final Color dangerColor;
  final Color shadowColor;
  final Color overlayColor;

  @override
  AppColors copyWith({
    Color? primaryColor,
    Color? onPrimaryColor,
    Color? accentColor,
    Color? backgroundColor,
    Color? cardColor,
    Color? surfaceMutedColor,
    Color? inputBorderColor,
    Color? inputErrorBorderColor,
    Color? inputFocusedBorderColor,
    Color? textPrimaryColor,
    Color? textSecondaryColor,
    Color? borderColor,
    Color? selectedBackgroundColor,
    Color? iconBackgroundColor,
    Color? successColor,
    Color? dangerColor,
    Color? shadowColor,
    Color? overlayColor,
  }) {
    return AppColors(
      primaryColor: primaryColor ?? this.primaryColor,
      onPrimaryColor: onPrimaryColor ?? this.onPrimaryColor,
      accentColor: accentColor ?? this.accentColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      cardColor: cardColor ?? this.cardColor,
      surfaceMutedColor: surfaceMutedColor ?? this.surfaceMutedColor,
      inputBorderColor: inputBorderColor ?? this.inputBorderColor,
      inputErrorBorderColor:
          inputErrorBorderColor ?? this.inputErrorBorderColor,
      inputFocusedBorderColor:
          inputFocusedBorderColor ?? this.inputFocusedBorderColor,
      textPrimaryColor: textPrimaryColor ?? this.textPrimaryColor,
      textSecondaryColor: textSecondaryColor ?? this.textSecondaryColor,
      borderColor: borderColor ?? this.borderColor,
      selectedBackgroundColor:
          selectedBackgroundColor ?? this.selectedBackgroundColor,
      iconBackgroundColor: iconBackgroundColor ?? this.iconBackgroundColor,
      successColor: successColor ?? this.successColor,
      dangerColor: dangerColor ?? this.dangerColor,
      shadowColor: shadowColor ?? this.shadowColor,
      overlayColor: overlayColor ?? this.overlayColor,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t)!,
      onPrimaryColor: Color.lerp(onPrimaryColor, other.onPrimaryColor, t)!,
      accentColor: Color.lerp(accentColor, other.accentColor, t)!,
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      cardColor: Color.lerp(cardColor, other.cardColor, t)!,
      surfaceMutedColor: Color.lerp(
        surfaceMutedColor,
        other.surfaceMutedColor,
        t,
      )!,
      inputBorderColor: Color.lerp(
        inputBorderColor,
        other.inputBorderColor,
        t,
      )!,
      inputErrorBorderColor: Color.lerp(
        inputErrorBorderColor,
        other.inputErrorBorderColor,
        t,
      )!,
      inputFocusedBorderColor: Color.lerp(
        inputFocusedBorderColor,
        other.inputFocusedBorderColor,
        t,
      )!,
      textPrimaryColor: Color.lerp(
        textPrimaryColor,
        other.textPrimaryColor,
        t,
      )!,
      textSecondaryColor: Color.lerp(
        textSecondaryColor,
        other.textSecondaryColor,
        t,
      )!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      selectedBackgroundColor: Color.lerp(
        selectedBackgroundColor,
        other.selectedBackgroundColor,
        t,
      )!,
      iconBackgroundColor: Color.lerp(
        iconBackgroundColor,
        other.iconBackgroundColor,
        t,
      )!,
      successColor: Color.lerp(successColor, other.successColor, t)!,
      dangerColor: Color.lerp(dangerColor, other.dangerColor, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      overlayColor: Color.lerp(overlayColor, other.overlayColor, t)!,
    );
  }
}
