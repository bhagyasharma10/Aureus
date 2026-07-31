import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/router/app_router.dart';
import '../core/theme/theme/app_theme.dart';
import '../core/theme/theme/theme_provider.dart';

class AureusApp extends ConsumerWidget {
  const AureusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Aureus',
      debugShowCheckedModeBanner: false,
      theme: AureusTheme.light,
      darkTheme: AureusTheme.dark,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}