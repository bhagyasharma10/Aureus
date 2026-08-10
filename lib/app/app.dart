import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/router/app_router.dart';
import '../core/services/notification_service.dart';
import '../core/theme/theme/app_theme.dart';
import '../core/theme/theme/theme_provider.dart';
import '../shared/providers/notification_provider.dart';
import '../shared/providers/preference_provider.dart';

class AureusApp extends ConsumerStatefulWidget {
  const AureusApp({super.key});

  @override
  ConsumerState<AureusApp> createState() => _AureusAppState();
}

/// Chat 12: owns the notification lifecycle -- initializes the plugin
/// once, cancels the re-engagement nudge whenever the app is actually
/// opened (opening the app IS the "come back" already happening), and
/// re-schedules it whenever the app is backgrounded. See
/// NotificationService's doc comment for the Windows limitation this
/// inherits.
class _AureusAppState extends ConsumerState<AureusApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrapNotifications();
  }

  Future<void> _bootstrapNotifications() async {
    await NotificationService.instance.initialize();
    await ref.read(notificationSchedulerProvider).cancelReengagementNudge();

    if (ref.read(preferenceRepositoryProvider).getFinanceReminderEnabled()) {
      await ref
          .read(notificationSchedulerProvider)
          .scheduleWeeklyFinanceReminder();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final scheduler = ref.read(notificationSchedulerProvider);

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      scheduler.scheduleReengagementNudge();
    } else if (state == AppLifecycleState.resumed) {
      scheduler.cancelReengagementNudge();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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