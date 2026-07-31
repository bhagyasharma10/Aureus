import 'package:flutter/widgets.dart';

enum DashboardWidgetSize {
  small,
  medium,
  large,
}

class DashboardWidgetModel {
  const DashboardWidgetModel({
    required this.id,
    required this.title,
    required this.builder,
    required this.size,
    this.order = 0,
    this.enabled = true,
  });

  final String id;

  final String title;

  final WidgetBuilder builder;

  final DashboardWidgetSize size;

  final int order;

  final bool enabled;
}