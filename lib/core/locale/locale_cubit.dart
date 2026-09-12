import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/constants/app_constants.dart';
import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/locale/locale_state.dart';
import 'package:vyra/core/storage/local_storage.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._localStorage) : super(const LocaleState());

  final LocalStorage _localStorage;

  Future<void> load() async {
    final stored = await _localStorage.readString(StorageKeys.localeCode);
    emit(LocaleState(locale: _parse(stored)));
  }

  Future<void> setLocale(Locale locale) async {
    await _localStorage.writeString(
      StorageKeys.localeCode,
      locale.languageCode,
    );
    emit(LocaleState(locale: locale));
  }

  Future<void> toggle() {
    final next = state.locale.languageCode == AppLocales.arabic.languageCode
        ? AppLocales.english
        : AppLocales.arabic;
    return setLocale(next);
  }

  Locale _parse(String? raw) {
    if (raw == AppLocales.arabic.languageCode) {
      return AppLocales.arabic;
    }
    return AppLocales.english;
  }
}
