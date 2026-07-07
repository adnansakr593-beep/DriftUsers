import 'package:flutter/material.dart';
import '../config/app_config.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: AppConfig.fontFamily,
        colorScheme: const ColorScheme.dark(
          background: Color(0xff021024),
          surface: Color(0xff052659),
          secondary: Color(0xff0F225E),
          primary: Color(0xff0D46F2),
          onSurface: Color(0xffC1E8FF),
          surfaceContainer: Color(0xff4A6679),
        ),
        scaffoldBackgroundColor: const Color(0xff021024),
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: AppConfig.fontFamily,
        colorScheme: const ColorScheme.light(
          background: Color(0xffDEEBF7),
          surface: Color(0xffC8D9F5),
          primary: Color(0xff0D46F2),
          onSurface: Color(0xff021024),
          surfaceContainer: Color(0xff8A9BAA),
        ),
        scaffoldBackgroundColor: const Color(0xffDEEBF7),
      );
}