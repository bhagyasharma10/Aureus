import '../models/dashboard_widget.dart';
import '../registry/widget_registry.dart';

class DashboardController {
  DashboardController();

  List<DashboardWidgetModel> get widgets =>
      WidgetRegistry.widgets;

  void register(
    DashboardWidgetModel widget,
  ) {
    WidgetRegistry.register(widget);
  }

  void registerAll(
    Iterable<DashboardWidgetModel> widgets,
  ) {
    WidgetRegistry.registerAll(widgets);
  }

  void unregister(String id) {
    WidgetRegistry.unregister(id);
  }

  void clear() {
    WidgetRegistry.clear();
  }
}