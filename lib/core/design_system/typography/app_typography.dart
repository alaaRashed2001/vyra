import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vyra/core/design_system/font_weight/font_weight_helper.dart';

class AppTypography {
  AppTypography._();

  static TextStyle _sans({
    required double size,
    required FontWeight weight,
    required double height,
    required Color color,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: height / size,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle _display({
    required double size,
    required FontWeight weight,
    required double height,
    required Color color,
    double letterSpacing = -0.4,
  }) {
    return GoogleFonts.fraunces(
      fontSize: size,
      fontWeight: weight,
      height: height / size,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
  }) {
    return TextTheme(
      displayLarge: _display(
        size: 34,
        weight: FontWeightHelper.semiBold,
        height: 40,
        color: primary,
      ),
      displayMedium: _display(
        size: 34,
        weight: FontWeightHelper.regular,
        height: 40,
        color: primary,
      ),
      displaySmall: _display(
        size: 28,
        weight: FontWeightHelper.semiBold,
        height: 34,
        color: primary,
      ),
      headlineLarge: _display(
        size: 28,
        weight: FontWeightHelper.regular,
        height: 34,
        color: primary,
      ),
      headlineMedium: _display(
        size: 26,
        weight: FontWeightHelper.semiBold,
        height: 32,
        color: primary,
      ),
      headlineSmall: _sans(
        size: 22,
        weight: FontWeightHelper.semiBold,
        height: 28,
        color: primary,
        letterSpacing: -0.2,
      ),
      titleLarge: _display(
        size: 22,
        weight: FontWeightHelper.semiBold,
        height: 28,
        color: primary,
      ),
      titleMedium: _sans(
        size: 18,
        weight: FontWeightHelper.semiBold,
        height: 24,
        color: primary,
      ),
      titleSmall: _sans(
        size: 16,
        weight: FontWeightHelper.semiBold,
        height: 22,
        color: primary,
      ),
      bodyLarge: _sans(
        size: 16,
        weight: FontWeightHelper.regular,
        height: 24,
        color: primary,
      ),
      bodyMedium: _sans(
        size: 14,
        weight: FontWeightHelper.medium,
        height: 20,
        color: primary,
      ),
      bodySmall: _sans(
        size: 14,
        weight: FontWeightHelper.regular,
        height: 20,
        color: secondary,
      ),
      labelLarge: _sans(
        size: 13,
        weight: FontWeightHelper.semiBold,
        height: 18,
        color: primary,
        letterSpacing: 0.2,
      ),
      labelMedium: _sans(
        size: 12,
        weight: FontWeightHelper.medium,
        height: 16,
        color: secondary,
        letterSpacing: 0.4,
      ),
      labelSmall: _sans(
        size: 11,
        weight: FontWeightHelper.semiBold,
        height: 14,
        color: secondary,
        letterSpacing: 1.2,
      ),
    );
  }
}
