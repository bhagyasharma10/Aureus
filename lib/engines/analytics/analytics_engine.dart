import 'services/analytics_service.dart';

class AnalyticsEngine {
  const AnalyticsEngine({
    this.service = const AnalyticsService(),
  });

  final AnalyticsService service;
}