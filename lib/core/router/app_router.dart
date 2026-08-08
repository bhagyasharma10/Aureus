import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/academic/pages/academic_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/dashboard/widgets/app_shell.dart';
import '../../features/documents/pages/documents_page.dart';
import '../../features/finance/pages/finance_page.dart';
import '../../features/onboarding/pages/onboarding_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/splash/pages/splash_page.dart';
import '../../features/tasks/pages/tasks_page.dart';
import '../../shared/providers/preference_provider.dart';
import 'navigation_targets.dart';

/// The router is built through a provider so its redirect logic can
/// read saved preferences (Chat 09's Default Landing Page, Chat 11's
/// onboarding-completed flag) at construction time. Navigation itself
/// still goes exclusively through go_router (Rule 10).
///
/// Every launch now starts at '/splash' -- SplashPage handles its own
/// timer-based navigation to either '/onboarding' (first run) or the
/// resolved landing page, rather than the router redirecting away from
/// splash immediately.
final appRouterProvider = Provider<GoRouter>((ref) {
  final prefs = ref.read(preferenceRepositoryProvider);
  final postOnboardingLocation = resolvePostOnboardingLocation(prefs);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final path = state.uri.toString();

      if (path == '/splash') return null;

      final completed = prefs.getHasCompletedOnboarding();
      final atOnboarding = path == '/onboarding';

      if (!completed && !atOnboarding) return '/onboarding';
      if (completed && atOnboarding) return postOnboardingLocation;
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(
            location: state.uri.toString(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/tasks',
            builder: (context, state) => const TasksPage(),
          ),
          GoRoute(
            path: '/finance',
            builder: (context, state) => const FinancePage(),
          ),
          GoRoute(
            path: '/academic',
            builder: (context, state) => const AcademicPage(),
          ),
          GoRoute(
            path: '/documents',
            builder: (context, state) => const DocumentsPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
    ],
  );
});