import 'package:go_router/go_router.dart';

import '../../features/academic/pages/academic_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/dashboard/widgets/app_shell.dart';
import '../../features/documents/pages/documents_page.dart';
import '../../features/finance/pages/finance_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/tasks/pages/tasks_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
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