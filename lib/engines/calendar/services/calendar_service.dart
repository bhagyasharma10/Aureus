import '../models/calendar_event.dart';

class CalendarService {
  const CalendarService();

  List<CalendarEvent> eventsForDay(
    DateTime day,
    List<CalendarEvent> events,
  ) {
    return events.where((event) {
      return event.start.year == day.year &&
          event.start.month == day.month &&
          event.start.day == day.day;
    }).toList();
  }
}