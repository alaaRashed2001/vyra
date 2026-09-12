import 'package:flutter/services.dart';

class AppHaptics {
  AppHaptics._();

  static Future<void> selection() {
    return HapticFeedback.selectionClick();
  }

  static Future<void> light() {
    return HapticFeedback.lightImpact();
  }

  static Future<void> medium() {
    return HapticFeedback.mediumImpact();
  }
}
