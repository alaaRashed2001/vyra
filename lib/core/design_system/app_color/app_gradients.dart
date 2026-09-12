import 'package:flutter/material.dart';
import 'package:vyra/core/extension/opacity_of_color.dart';

class AppGradients {
  AppGradients._();

  static LinearGradient surface(Color from, Color to) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [from, to],
    );
  }

  static LinearGradient heroScrim(Color color) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color.changeOpacity(0), color.changeOpacity(0.08)],
    );
  }
}
