import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary Palette ──────────────────────────────────────────
  static const Color primary        = Color(0xFF00D4AA);   // Teal-Green
  static const Color primaryDark    = Color(0xFF00A884);
  static const Color primaryLight   = Color(0xFF33DDBB);

  // ── Accent ───────────────────────────────────────────────────
  static const Color accent         = Color(0xFF4FC3F7);   // Sky Blue
  static const Color accentDark     = Color(0xFF0288D1);

  // ── Background ───────────────────────────────────────────────
  static const Color background     = Color(0xFF0F1117);   // Deep Dark
  static const Color surface        = Color(0xFF1A1D27);   // Card Surface
  static const Color surfaceLight   = Color(0xFF242736);   // Elevated Surface
  static const Color surfaceBorder  = Color(0xFF2E3247);   // Border Color

  // ── Text ─────────────────────────────────────────────────────
  static const Color textPrimary    = Color(0xFFEEF0F8);
  static const Color textSecondary  = Color(0xFF9094B0);
  static const Color textHint       = Color(0xFF5A5F7D);

  // ── Status Colors ─────────────────────────────────────────────
  static const Color success        = Color(0xFF00C48C);
  static const Color warning        = Color(0xFFFFB300);
  static const Color error          = Color(0xFFFF5252);
  static const Color info           = Color(0xFF4FC3F7);

  // ── Membership Status ─────────────────────────────────────────
  static const Color statusActive   = Color(0xFF00C48C);
  static const Color statusExpired  = Color(0xFFFF5252);
  static const Color statusPending  = Color(0xFFFFB300);
  static const Color statusSuspend  = Color(0xFF9094B0);

  // ── Chart Colors ─────────────────────────────────────────────
  static const List<Color> chartColors = [
    Color(0xFF00D4AA),
    Color(0xFF4FC3F7),
    Color(0xFFFFB300),
    Color(0xFFFF5252),
    Color(0xFFAB47BC),
  ];

  // ── Gradient ─────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00D4AA), Color(0xFF4FC3F7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A1D27), Color(0xFF242736)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0F1117), Color(0xFF1A1D27)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
