import 'package:flutter/material.dart';

/// Design tokens for PeakPath (Deep Forest-Obsidian + Cream-White + Lime/Mint)
class AppColors {
  AppColors._();

  // PeakPath Core Tokens
  static const Color primary = Color(0xFFC9F46B);
  static const Color secondary = Color(0xFF000000);
  static const Color accent = Color(0xFFA7FFD0);
  static const Color background = Color(0xFF03110E);
  static const Color surface = Color(0xFFF6F0DD);
  static const Color surfaceElevated = Color(0xFFEDE5CE);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textOnSurface = Color(0xFF03110E);
  static const Color textSecondaryOnSurface = Color(0xFF4A4A42);

  static const Color border = Color(0xFF27272A);
  static const Color borderOnSurface = Color(0xFFDCD3B8);

  // Surface & Token Aliases
  static const Color surfaceBase = background;
  static const Color surfaceContainer = surface;
  static const Color surfaceContainerLow = surface;
  static const Color surfaceContainerHigh = Color(0xFFE5DEC9);
  static const Color surfaceContainerLowest = background;
  static const Color surfaceBright = surfaceElevated;
  static const Color surfaceVariant = Color(0xFFE5DEC9);

  // Brand Primaries & Accents
  static const Color primaryContainer = primary;
  static const Color onPrimary = secondary;
  static const Color onPrimaryContainer = secondary;

  // Secondaries & Ratings
  static const Color secondaryVariant = Color(0xFFD97706);
  static const Color secondaryContainer = Color(0xFFFEF3C7);
  static const Color onSecondaryContainer = Color(0xFF78350F);

  // Tertiaries & Badges
  static const Color tertiary = Color(0xFF0369A1);
  static const Color tertiaryContainer = Color(0xFFE0F2FE);
  static const Color onTertiary = Color(0xFFFFFFFF);

  // Feedback & Status
  static const Color success = Color(0xFF15803D);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorContainer = Color(0xFFFEE2E2);

  // Typography & Content Aliases
  static const Color onSurface = textOnSurface;
  static const Color actionLight = secondary;

  // Dividers & Hairlines
  static const Color borderHairline = borderOnSurface;
  static const Color borderSubtle = border;
}
