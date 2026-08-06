import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/academic/pages/academic_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/dashboard/widgets/app_shell.dart';
import '../../features/documents/pages/documents_page.dart';
import '../../features/finance/pages/finance_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/tasks/pages/tasks_page.dart';
import '../../shared/providers/preference_provider.dart';

/// The router is now built through a provider (rather than a bare
/// top-level `final`) so its `initialLocation` can read the user's
/// saved Default Landing Page preference (Chat 09) at construction
/// time. Navigation itself still goes exclusively through go_router
/// (Rule 10) -- this only changes how the GoRouter instance is
/// created, not how screens navigate. Changing the landing page
/// preference takes effect on next launch, not live, since GoRouter
/// isn't rebuilt mid-session over a settings change.
final appRouterProvider = Provider<GoRouter>((ref) {
  final landingPage =
      ref.read(preferenceRepositoryProvider).getDefaultLandingPage();

  final validPaths = aureusNavItems.map((item) => item.path).toSet();
  final initialLocation =
      validPaths.contains(landingPage) ? landingPage : '/';

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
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