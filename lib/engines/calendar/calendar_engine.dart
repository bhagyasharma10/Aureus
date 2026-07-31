import 'services/calendar_service.dart';

class CalendarEngine {
  const CalendarEngine({
    this.service = const CalendarService(),
  });

  final CalendarService service;
}