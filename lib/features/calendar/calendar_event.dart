/// GET /api/calendar/events' row (CalendarEventDto). Times are converted to the phone's timezone.
class CalendarEvent {
  final String id, title;
  final DateTime start;
  final DateTime? end;
  final bool allDay;
  final String? location, notes;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.allDay,
    required this.location,
    required this.notes,
  });

  factory CalendarEvent.fromJson(Map json) => CalendarEvent(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        start: DateTime.parse(json['startAtUtc'] as String).toLocal(),
        end: json['endAtUtc'] != null ? DateTime.parse(json['endAtUtc'] as String).toLocal() : null,
        allDay: json['allDay'] as bool? ?? false,
        location: json['location'] as String?,
        notes: json['notes'] as String?,
      );

  DateTime get firstDay => _day(start);

  /// An event ending exactly at midnight belongs to the day before.
  DateTime get lastDay {
    final e = end;
    if (e == null || !e.isAfter(start)) return firstDay;
    return _day(e.subtract(const Duration(milliseconds: 1)));
  }

  bool overlaps(DateTime from, DateTime to) => !firstDay.isAfter(_day(to)) && !lastDay.isBefore(_day(from));

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}
