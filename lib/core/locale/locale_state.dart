import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:vyra/core/constants/app_constants.dart';

class LocaleState extends Equatable {
  const LocaleState({this.locale = AppLocales.english});

  final Locale locale;

  bool get isRtl => AppLocales.isRtl(locale);

  LocaleState copyWith({Locale? locale}) {
    return LocaleState(locale: locale ?? this.locale);
  }

  @override
  List<Object?> get props => [locale];
}
