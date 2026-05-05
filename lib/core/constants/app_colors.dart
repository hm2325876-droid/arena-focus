import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Surface colors
  static const Color background = Color(0xFF131313);
  static const Color surface = Color(0xFF131313);
  static const Color surfaceDim = Color(0xFF131313);
  static const Color surfaceBright = Color(0xFF393939);
  static const Color surfaceContainerLowest = Color(0xFF0E0E0E);
  static const Color surfaceContainerLow = Color(0xFF1C1B1B);
  static const Color surfaceContainer = Color(0xFF201F1F);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighest = Color(0xFF353534);
  static const Color surfaceVariant = Color(0xFF353534);

  // Primary
  static const Color primary = Color(0xFFD0BCFF);
  static const Color primaryContainer = Color(0xFFA078FF);
  static const Color onPrimary = Color(0xFF3C0091);
  static const Color onPrimaryContainer = Color(0xFF340080);

  // Secondary
  static const Color secondary = Color(0xFF4EDEA3);
  static const Color secondaryContainer = Color(0xFF00A572);
  static const Color onSecondary = Color(0xFF003824);

  // Text
  static const Color onSurface = Color(0xFFE5E2E1);
  static const Color onSurfaceVariant = Color(0xFFCBC3D7);
  static const Color outline = Color(0xFF958EA0);
  static const Color outlineVariant = Color(0xFF494454);

  // Feedback
  static const Color error = Color(0xFFFFB4AB);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color tertiary = Color(0xFFFFB2B7);
  static const Color tertiaryContainer = Color(0xFFFF516A);

  // Aliases for convenience
  static const Color success = Color(0xFF4EDEA3);
  static const Color warning = Color(0xFFFFD600);
  static const Color danger = Color(0xFFFF5252);
  static const Color accentXP = Color(0xFFD0BCFF);
  static const Color divider = Color(0xFF262626);
  static const Color cardBorder = Color(0xFF262626);

  // Legacy aliases (backward compat)
  static const Color textPrimary = onSurface;
  static const Color textSecondary = onSurfaceVariant;
  static const Color primaryLight = Color(0xFFD0BCFF);
  static const Color ringTrack = surfaceContainerHigh;

  static Color withOpacity(Color c, double opacity) =>
      c.withValues(alpha: opacity);
}
