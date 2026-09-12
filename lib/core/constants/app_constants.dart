import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Vyra';
}

class AppLocales {
  AppLocales._();

  static const Locale english = Locale('en');
  static const Locale arabic = Locale('ar');

  static const List<Locale> supported = [english, arabic];

  static bool isRtl(Locale locale) =>
      locale.languageCode == arabic.languageCode;
}
