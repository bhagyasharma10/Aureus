import '../models/dashboard_widget.dart';

class WidgetRegistry {
  WidgetRegistry._();

  static final List<DashboardWidgetModel> _widgets = [];

  static List<DashboardWidgetModel> get widgets =>
      List.unmodifiable(_widgets);

  static void register(
    DashboardWidgetModel widget,
  ) {
    final exists = _widgets.any(
      (item) => item.id == widget.id,
    );

    if (!exists) {
      _widgets.add(widget);
    }
  }

  static void registerAll(
    Iterable<DashboardWidgetModel> widgets,
  ) {
    for (final widget in widgets) {
      register(widget);
    }
  }

  static void unregister(String id) {
    _widgets.removeWhere(
      (widget) => widget.id == id,
    );
  }

  static void clear() {
    _widgets.clear();
  }
}