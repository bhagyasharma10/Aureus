import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dashboard/registry/default_dashboard_widgets.dart';
import 'app.dart';

void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();

  DefaultDashboardWidgets.initialize();

  runApp(
    const ProviderScope(
      child: AureusApp(),
    ),
  );
}