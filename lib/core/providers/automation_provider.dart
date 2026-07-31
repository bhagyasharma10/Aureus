import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engines/automation/automation_engine.dart';

final automationEngineProvider = Provider<AutomationEngine>(
  (ref) => const AutomationEngine(),
);