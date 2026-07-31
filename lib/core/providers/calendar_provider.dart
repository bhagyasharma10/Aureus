import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engines/calendar/calendar_engine.dart';

final calendarEngineProvider = Provider<CalendarEngine>(
  (ref) => const CalendarEngine(),
);