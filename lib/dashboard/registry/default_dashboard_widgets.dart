import 'package:flutter/material.dart';

import '../../features/academic/widgets/academic_dashboard_widget.dart';
import '../../features/dashboard/components/recent_activity_widget.dart';
import '../../features/documents/widgets/documents_dashboard_widget.dart';
import '../../features/finance/widgets/finance_dashboard_widget.dart';
import '../models/dashboard_widget.dart';
import 'widget_registry.dart';

class DefaultDashboardWidgets {
  DefaultDashboardWidgets._();

  static bool _initialized = false;

  static void initialize() {
    if (_initialized) return;
    _initialized = true;

    WidgetRegistry.register(
      DashboardWidgetModel(
        id: 'welcome',
        title: 'Welcome',
        size: DashboardWidgetSize.large,
        order: 1,
        builder: (_) => const Card(
          child: Center(child: Text('Welcome to Aureus')),
        ),
      ),
    );

    WidgetRegistry.register(
      DashboardWidgetModel(
        id: 'finance',
        title: 'Finance',
        size: DashboardWidgetSize.medium,
        order: 2,
        builder: (_) => const Padding(
          padding: EdgeInsets.all(4),
          child: FinanceDashboardWidget(),
        ),
      ),
    );

    WidgetRegistry.register(
      DashboardWidgetModel(
        id: 'academic',
        title: 'Academic',
        size: DashboardWidgetSize.medium,
        order: 3,
        builder: (_) => const Padding(
          padding: EdgeInsets.all(4),
          child: AcademicDashboardWidget(),
        ),
      ),
    );

    WidgetRegistry.register(
      DashboardWidgetModel(
        id: 'documents',
        title: 'Documents',
        size: DashboardWidgetSize.medium,
        order: 4,
        builder: (_) => const Padding(
          padding: EdgeInsets.all(4),
          child: DocumentsDashboardWidget(),
        ),
      ),
    );

    // 'System Status' placeholder removed (Chat 10) -- it was a Chat 1
    // registry smoke-test that was never meant to ship.

    WidgetRegistry.register(
      DashboardWidgetModel(
        id: 'recent_activity',
        title: 'Recent Activity',
        size: DashboardWidgetSize.large,
        order: 5,
        builder: (_) => const RecentActivityWidget(),
      ),
    );
  }
}