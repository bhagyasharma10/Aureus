class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.metric,
    required this.value,
  });

  final String metric;
  final double value;
}