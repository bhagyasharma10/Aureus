import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engines/conflict/conflict_engine.dart';

final conflictEngineProvider = Provider<ConflictEngine>(
  (ref) => const ConflictEngine(),
);