import 'package:flutter/material.dart';

/// Dark Minimalist / Cyber Calm design tokens for Unscroll.
class AppPalette {
  const AppPalette._();

  static const Color background = Color(0xFF090B10);
  static const Color backgroundElevated = Color(0xFF0E131D);
  static const Color surface = Color(0xFF121824);
  static const Color surfaceGlass = Color(0xCC131926);
  static const Color surfaceHover = Color(0xFF192233);
  static const Color border = Color(0xFF232D40);
  static const Color borderGlow = Color(0x40FFFFFF);

  // Cyber Calm accents
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldGlow = Color(0xFF34D399);
  static const Color emeraldSoft = Color(0x2210B981);

  static const Color violet = Color(0xFF8B5CF6);
  static const Color violetGlow = Color(0xFFA78BFA);
  static const Color violetSoft = Color(0x228B5CF6);

  static const Color amber = Color(0xFFF59E0B);
  static const Color amberSoft = Color(0x24F59E0B);

  static const Color coral = Color(0xFFF43F5E);
  static const Color coralSoft = Color(0x24F43F5E);

  static const Color cyan = Color(0xFF38BDF8);
  static const Color cyanSoft = Color(0x2238BDF8);

  // Typography colors
  static const Color textPrimary = Color(0xFFF3F6FA);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emeraldGlow, cyan, violetGlow],
  );

  static const LinearGradient cardSheen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x18FFFFFF),
      Color(0x05FFFFFF),
      Color(0x00FFFFFF),
    ],
  );
}
