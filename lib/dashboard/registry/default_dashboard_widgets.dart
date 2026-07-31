import 'package:flutter/material.dart';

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
        id: 'status',
        title: 'System Status',
        size: DashboardWidgetSize.medium,
        order: 2,
        builder: (_) => const Card(
          child: Center(
            child: Text('System Ready'),
          ),
        ),
      ),
    );
  }
}