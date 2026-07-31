import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engines/analytics/analytics_engine.dart';

final analyticsEngineProvider = Provider<AnalyticsEngine>(
  (ref) => const AnalyticsEngine(),
);