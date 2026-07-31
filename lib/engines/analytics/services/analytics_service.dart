import '../models/analytics_snapshot.dart';

class AnalyticsService {
  const AnalyticsService();

  double totalValue(List<AnalyticsSnapshot> snapshots) {
    return snapshots.fold(
      0,
      (sum, item) => sum + item.value,
    );
  }
}