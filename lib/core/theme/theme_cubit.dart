import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/core/theme/theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._localStorage) : super(const ThemeState());

  final LocalStorage _localStorage;

  Future<void> load() async {
    final stored = await _localStorage.readString(StorageKeys.themeMode);
    emit(ThemeState(themeMode: _parse(stored)));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _localStorage.writeString(StorageKeys.themeMode, mode.name);
    emit(ThemeState(themeMode: mode));
  }

  Future<void> toggleDarkMode() {
    final next = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    return setThemeMode(next);
  }

  ThemeMode _parse(String? raw) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ThemeMode.system,
    );
  }
}
