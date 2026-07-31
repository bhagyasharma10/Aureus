import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controller/dashboard_controller.dart';

final dashboardControllerProvider =
    Provider<DashboardController>(
  (ref) => DashboardController(),
);