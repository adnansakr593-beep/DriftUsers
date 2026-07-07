// lib/core/design/tokens/app_tokens.dart

import 'package:flutter/material.dart';

// ─── Spacing ────────────────────────────────────────────────────────────────
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double x2l = 32;
  static const double x3l = 40;
  static const double x4l = 48;
  static const double x5l = 64;

  static const EdgeInsets pagePadding =
      EdgeInsets.symmetric(horizontal: base);
  static const EdgeInsets cardPadding = EdgeInsets.all(base);
  static const EdgeInsets chipPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: sm);
}

// ─── Radius ─────────────────────────────────────────────────────────────────
class AppRadius {
  AppRadius._();
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double x2l = 32;
  static const double full = 999;

  static BorderRadius get xs_ => BorderRadius.circular(xs);
  static BorderRadius get sm_ => BorderRadius.circular(sm);
  static BorderRadius get md_ => BorderRadius.circular(md);
  static BorderRadius get lg_ => BorderRadius.circular(lg);
  static BorderRadius get xl_ => BorderRadius.circular(xl);
  static BorderRadius get x2l_ => BorderRadius.circular(x2l);
  static BorderRadius get full_ => BorderRadius.circular(full);
  static BorderRadius get topXl => const BorderRadius.vertical(
        top: Radius.circular(xl),
      );
  static BorderRadius get topX2l => const BorderRadius.vertical(
        top: Radius.circular(x2l),
      );
}

// ─── Duration ────────────────────────────────────────────────────────────────
class AppDuration {
  AppDuration._();
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 380);
  static const Duration xslow = Duration(milliseconds: 500);
  static const Duration page = Duration(milliseconds: 320);
}

// ─── Curves ──────────────────────────────────────────────────────────────────
class AppCurve {
  AppCurve._();
  static const Curve standard = Curves.easeInOut;
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve spring = Curves.elasticOut;
  static const Curve bounce = Curves.bounceOut;
  static const Curve decelerate = Curves.decelerate;
}

// ─── Typography ──────────────────────────────────────────────────────────────
class AppText {
  AppText._();
  static const String fontFamily = 'SpaceGrotesk';

  static const TextStyle displayLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.1,
  );
  static const TextStyle displayMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.2,
  );
  static const TextStyle displaySm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    height: 1.2,
  );
  static const TextStyle headingLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
    height: 1.3,
  );
  static const TextStyle headingMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static const TextStyle headingSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );
  static const TextStyle bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );
  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );
  static const TextStyle bodySm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static const TextStyle labelLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );
  static const TextStyle labelMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );
  static const TextStyle labelSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
  static const TextStyle mono = TextStyle(
    fontFamily: 'monospace',
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );
}

// ─── Shadows ─────────────────────────────────────────────────────────────────
class AppShadow {
  AppShadow._();

  static List<BoxShadow> soft(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> medium(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.12),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: color.withOpacity(0.06),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> strong(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.20),
          blurRadius: 30,
          offset: const Offset(0, 10),
          spreadRadius: 2,
        ),
        BoxShadow(
          color: color.withOpacity(0.10),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ];

  static List<BoxShadow> glow(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.35),
          blurRadius: 24,
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> glass(Color bg) => [
        BoxShadow(
          color: bg.withOpacity(0.5),
          blurRadius: 40,
          spreadRadius: 5,
        ),
      ];
}
