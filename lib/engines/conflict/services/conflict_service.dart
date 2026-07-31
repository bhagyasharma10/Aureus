import '../../calendar/models/calendar_event.dart';
import '../models/conflict.dart';

class ConflictService {
  const ConflictService();

  List<Conflict> detect(
    List<CalendarEvent> events,
  ) {
    final conflicts = <Conflict>[];

    for (var i = 0; i < events.length; i++) {
      for (var j = i + 1; j < events.length; j++) {
        if (events[i].overlaps(events[j])) {
          conflicts.add(
            Conflict(
              id: '${events[i].id}-${events[j].id}',
              title: 'Schedule Conflict',
              description:
                  '${events[i].title} overlaps ${events[j].title}',
            ),
          );
        }
      }
    }

    return conflicts;
  }
}