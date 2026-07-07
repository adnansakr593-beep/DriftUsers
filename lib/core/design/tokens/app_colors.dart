// lib/core/design/tokens/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Brand ─────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF0D46F2);
  static const Color primaryLight = Color(0xFF4570FF);
  static const Color primaryDark = Color(0xFF0835C4);
  static const Color primarySoft = Color(0x1A0D46F2);

  // ─── Semantic ──────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF00C9A7);
  static const Color successSoft = Color(0x1A00C9A7);
  static const Color warning = Color(0xFFFFBE0B);
  static const Color warningSoft = Color(0x1AFFBE0B);
  static const Color error = Color(0xFFFF4757);
  static const Color errorSoft = Color(0x1AFF4757);
  static const Color info = Color(0xFF4285F4);
  static const Color infoSoft = Color(0x1A4285F4);

  // ─── Trip Modes ────────────────────────────────────────────────────────────
  static const Color modeRide = Color(0xFF6C63FF);
  static const Color modeCity = Color(0xFF00C9A7);
  static const Color modeDelivery = Color(0xFFFF6B6B);
  static const Color modeTakeMeOut = Color(0xFFFFBE0B);

  // ─── Dark Theme ────────────────────────────────────────────────────────────
  static const Color darkBg = Color(0xFF010E1F);
  static const Color darkBgSecondary = Color(0xFF021024);
  static const Color darkSurface = Color(0xFF052659);
  static const Color darkSurface2 = Color(0xFF0A1F4E);
  static const Color darkBorder = Color(0xFF1A3060);
  static const Color darkBorderSoft = Color(0xFF0F2248);
  static const Color darkText = Color(0xFFE8F4FF);
  static const Color darkTextSecondary = Color(0xFFC1E8FF);
  static const Color darkTextMuted = Color(0xFF6B8CAE);

  // ─── Light Theme ───────────────────────────────────────────────────────────
  static const Color lightBg = Color(0xFFF0F6FF);
  static const Color lightBgSecondary = Color(0xFFDEEBF7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFC8D9F5);
  static const Color lightBorder = Color(0xFFD1E3F8);
  static const Color lightBorderSoft = Color(0xFFE8F2FF);
  static const Color lightText = Color(0xFF010E1F);
  static const Color lightTextSecondary = Color(0xFF334E6B);
  static const Color lightTextMuted = Color(0xFF8A9BAA);

  // ─── Neutral ───────────────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
  static const Color glassWhite = Color(0x0DFFFFFF);
  static const Color glassDark = Color(0x0D000000);
}

// ─── Theme Extension ─────────────────────────────────────────────────────────
class DriftColors extends ThemeExtension<DriftColors> {
  final Color bgPrimary;
  final Color bgSecondary;
  final Color surface1;
  final Color surface2;
  final Color border;
  final Color borderSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color glass;
  final bool isDark;

  const DriftColors({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.surface1,
    required this.surface2,
    required this.border,
    required this.borderSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.glass,
    required this.isDark,
  });

  static const dark = DriftColors(
    bgPrimary: AppColors.darkBg,
    bgSecondary: AppColors.darkBgSecondary,
    surface1: AppColors.darkSurface,
    surface2: AppColors.darkSurface2,
    border: AppColors.darkBorder,
    borderSoft: AppColors.darkBorderSoft,
    textPrimary: AppColors.darkText,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    glass: AppColors.glassWhite,
    isDark: true,
  );

  static const light = DriftColors(
    bgPrimary: AppColors.lightBg,
    bgSecondary: AppColors.lightBgSecondary,
    surface1: AppColors.lightSurface,
    surface2: AppColors.lightSurface2,
    border: AppColors.lightBorder,
    borderSoft: AppColors.lightBorderSoft,
    textPrimary: AppColors.lightText,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    glass: AppColors.glassDark,
    isDark: false,
  );

  @override
  DriftColors copyWith({
    Color? bgPrimary,
    Color? bgSecondary,
    Color? surface1,
    Color? surface2,
    Color? border,
    Color? borderSoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? glass,
    bool? isDark,
  }) {
    return DriftColors(
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSecondary: bgSecondary ?? this.bgSecondary,
      surface1: surface1 ?? this.surface1,
      surface2: surface2 ?? this.surface2,
      border: border ?? this.border,
      borderSoft: borderSoft ?? this.borderSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      glass: glass ?? this.glass,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  DriftColors lerp(DriftColors? other, double t) {
    if (other == null) return this;
    return DriftColors(
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      bgSecondary: Color.lerp(bgSecondary, other.bgSecondary, t)!,
      surface1: Color.lerp(surface1, other.surface1, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderSoft: Color.lerp(borderSoft, other.borderSoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension DriftColorsX on BuildContext {
  DriftColors get dc =>
      Theme.of(this).extension<DriftColors>() ?? DriftColors.dark;
}
