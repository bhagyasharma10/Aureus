import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/router/app_router.dart';
import '../core/theme/theme/app_theme.dart';
import '../core/theme/theme/theme_provider.dart';
import '../shared/providers/preference_provider.dart';

class AureusApp extends ConsumerWidget {
  const AureusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final reducedMotion = ref.watch(reducedMotionProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Aureus',
      debugShowCheckedModeBanner: false,
      theme: AureusTheme.light(reducedMotion: reducedMotion),
      darkTheme: AureusTheme.dark(reducedMotion: reducedMotion),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}