enum CalendarEventType {
  classSession,
  assignment,
  exam,
  meeting,
  reminder,
  custom,
}

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.type,
    this.description,
    this.location,
    this.isAllDay = false,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final CalendarEventType type;
  final String? description;
  final String? location;
  final bool isAllDay;

  Duration get duration => end.difference(start);

  bool overlaps(CalendarEvent other) {
    return start.isBefore(other.end) && end.isAfter(other.start);
  }
}