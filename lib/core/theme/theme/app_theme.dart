import 'package:flutter/material.dart';

import '../design_tokens/app_colors.dart';
import '../design_tokens/app_typography.dart';

/// Page transition builder used when Reduced Motion is enabled
/// (Settings, Chat 09). Renders the destination immediately with no
/// slide/fade rather than trying to retrofit every individual
/// animation in the app -- go_router page transitions are the one
/// motion effect common to every screen, so this is the honest,
/// meaningfully-wired slice of "respect reduced motion" for this
/// chat. Per-widget animations (hover, dialog open/close, etc.) are
/// not yet audited against this preference -- see Master Plan
/// Section 2.
class _InstantPageTransitionsBuilder extends PageTransitionsBuilder {
  const _InstantPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

const _instantPageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: _InstantPageTransitionsBuilder(),
    TargetPlatform.iOS: _InstantPageTransitionsBuilder(),
    TargetPlatform.linux: _InstantPageTransitionsBuilder(),
    TargetPlatform.macOS: _InstantPageTransitionsBuilder(),
    TargetPlatform.windows: _InstantPageTransitionsBuilder(),
  },
);

final class AureusTheme {
  AureusTheme._();

  static ThemeData light({bool reducedMotion = false}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      textTheme: AppTypography.textTheme,
      dividerColor: AppColors.outline,
      pageTransitionsTheme: reducedMotion
          ? _instantPageTransitionsTheme
          : const PageTransitionsTheme(),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: AppColors.backgroundLight,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
    );
  }

  static ThemeData dark({bool reducedMotion = false}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      textTheme: AppTypography.textTheme,
      dividerColor: AppColors.outlineDark,
      pageTransitionsTheme: reducedMotion
          ? _instantPageTransitionsTheme
          : const PageTransitionsTheme(),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: AppColors.backgroundDark,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.outlineDark, width: 1),
        ),
      ),
    );
  }
}