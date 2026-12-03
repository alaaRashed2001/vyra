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
    bool arabic = false,
  }) {
    // Plus Jakarta Sans / Fraunces have no Arabic glyphs, and letter spacing
    // breaks Arabic letter joining: use Cairo at zero tracking instead.
    TextStyle sans({
      required double size,
      required FontWeight weight,
      required double height,
      required Color color,
      double letterSpacing = 0,
    }) => arabic
        ? GoogleFonts.cairo(
            fontSize: size,
            fontWeight: weight,
            height: (height + 4) / size,
            color: color,
          )
        : _sans(
            size: size,
            weight: weight,
            height: height,
            color: color,
            letterSpacing: letterSpacing,
          );
    TextStyle display({
      required double size,
      required FontWeight weight,
      required double height,
      required Color color,
      double letterSpacing = -0.4,
    }) => arabic
        ? sans(size: size, weight: weight, height: height, color: color)
        : _display(
            size: size,
            weight: weight,
            height: height,
            color: color,
            letterSpacing: letterSpacing,
          );

    return TextTheme(
      displayLarge: display(
        size: 34,
        weight: FontWeightHelper.semiBold,
        height: 40,
        color: primary,
      ),
      displayMedium: display(
        size: 34,
        weight: FontWeightHelper.regular,
        height: 40,
        color: primary,
      ),
      displaySmall: display(
        size: 28,
        weight: FontWeightHelper.semiBold,
        height: 34,
        color: primary,
      ),
      headlineLarge: display(
        size: 28,
        weight: FontWeightHelper.regular,
        height: 34,
        color: primary,
      ),
      headlineMedium: display(
        size: 26,
        weight: FontWeightHelper.semiBold,
        height: 32,
        color: primary,
      ),
      headlineSmall: sans(
        size: 22,
        weight: FontWeightHelper.semiBold,
        height: 28,
        color: primary,
        letterSpacing: -0.2,
      ),
      titleLarge: display(
        size: 22,
        weight: FontWeightHelper.semiBold,
        height: 28,
        color: primary,
      ),
      titleMedium: sans(
        size: 18,
        weight: FontWeightHelper.semiBold,
        height: 24,
        color: primary,
      ),
      titleSmall: sans(
        size: 16,
        weight: FontWeightHelper.semiBold,
        height: 22,
        color: primary,
      ),
      bodyLarge: sans(
        size: 16,
        weight: FontWeightHelper.regular,
        height: 24,
        color: primary,
      ),
      bodyMedium: sans(
        size: 14,
        weight: FontWeightHelper.medium,
        height: 20,
        color: primary,
      ),
      bodySmall: sans(
        size: 14,
        weight: FontWeightHelper.regular,
        height: 20,
        color: secondary,
      ),
      labelLarge: sans(
        size: 13,
        weight: FontWeightHelper.semiBold,
        height: 18,
        color: primary,
        letterSpacing: 0.2,
      ),
      labelMedium: sans(
        size: 12,
        weight: FontWeightHelper.medium,
        height: 16,
        color: secondary,
        letterSpacing: 0.4,
      ),
      labelSmall: sans(
        size: 11,
        weight: FontWeightHelper.semiBold,
        height: 14,
        color: secondary,
        letterSpacing: 1.2,
      ),
    );
  }
}
