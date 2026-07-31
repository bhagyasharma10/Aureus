import 'package:flutter/material.dart';

/// Centralized color tokens used across Aureus, based on the frozen
/// Aureus Visual Identity spec ("Quiet Luxury" — Deep Emerald, Soft Ivory,
/// Muted Gold). Never use Colors.* directly inside feature modules.
final class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF0E9F6E); // Deep Emerald
  static const Color primaryDark = Color(0xFF0B7A55); // Emerald, pressed/darker
  static const Color secondary = Color(0xFFF4EFE4); // Soft Ivory White
  static const Color tertiary = Color(0xFFC5A253); // Muted Gold — rare, for emphasis only

  // Status
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);

  // Light surfaces — ivory-tinted, never pure white
  static const Color backgroundLight = Color(0xFFFAF9F5);
  static const Color surfaceLight = Color(0xFFFFFDF9);
  static const Color surfaceVariantLight = Color(0xFFF1EEE5);

  // Dark surfaces — layered charcoal (Level 0 → Level 3)
  static const Color backgroundDark = Color(0xFF0E1211); // Level 0 — app shell
  static const Color pageDark = Color(0xFF141817); // Level 1 — page background
  static const Color surfaceDark = Color(0xFF1B2020); // Level 2 — cards
  static const Color surfaceVariantDark = Color(0xFF242A29); // Level 3 — dialogs/popovers

  // Borders
  static const Color outline = Color(0xFFD8D3C6);
  static const Color outlineDark = Color(0xFF313836);

  // Text
  static const Color textPrimary = Color(0xFF1B1F1E);
  static const Color textPrimaryDark = Color(0xFFF4EFE4); // Ivory on dark surfaces
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF9CA3AF);
}