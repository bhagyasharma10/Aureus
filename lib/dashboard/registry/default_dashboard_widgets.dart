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
          child: Center(
            child: Text('Welcome to Aureus'),
          ),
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

    WidgetRegistry.register(
      DashboardWidgetModel(
        id: 'status',
        title: 'System Status',
        size: DashboardWidgetSize.medium,
        order: 5,
        builder: (_) => const Card(
          child: Center(
            child: Text('System Ready'),
          ),
        ),
      ),
    );

    WidgetRegistry.register(
      DashboardWidgetModel(
        id: 'recent_activity',
        title: 'Recent Activity',
        size: DashboardWidgetSize.large,
        order: 6,
        builder: (_) => const RecentActivityWidget(),
      ),
    );
  }
}