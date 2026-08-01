import 'package:flutter/material.dart';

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
        id: 'status',
        title: 'System Status',
        size: DashboardWidgetSize.medium,
        order: 3,
        builder: (_) => const Card(
          child: Center(
            child: Text('System Ready'),
          ),
        ),
      ),
    );
  }
}  