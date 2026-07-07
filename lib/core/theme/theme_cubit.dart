import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ThemeState {
  final ThemeMode themeMode;
  const ThemeState(this.themeMode);
}

class ThemeCubit extends Cubit<ThemeState> {
  final SharedPreferences _prefs;

  ThemeCubit({required SharedPreferences prefs})
      : _prefs = prefs,
        super(const ThemeState(ThemeMode.system)) {
    _loadTheme();
  }

  void _loadTheme() {
    final isDark = _prefs.getBool(AppConfig.prefIsDarkMode);
    if (isDark == null) {
      emit(const ThemeState(ThemeMode.system));
    } else {
      emit(ThemeState(isDark ? ThemeMode.dark : ThemeMode.light));
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    await _prefs.setBool(AppConfig.prefIsDarkMode, isDark);
    emit(ThemeState(isDark ? ThemeMode.dark : ThemeMode.light));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == ThemeMode.dark) {
      await _prefs.setBool(AppConfig.prefIsDarkMode, true);
    } else if (mode == ThemeMode.light) {
      await _prefs.setBool(AppConfig.prefIsDarkMode, false);
    } else {
      await _prefs.remove(AppConfig.prefIsDarkMode);
    }
    emit(ThemeState(mode));
  }
}