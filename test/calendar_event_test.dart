import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/features/calendar/calendar_event.dart';

void main() {
  CalendarEvent event(DateTime start, [DateTime? end]) => CalendarEvent.fromJson({
        'id': '1',
        'title': 'Sports day',
        'startAtUtc': start.toUtc().toIso8601String(),
        'endAtUtc': end?.toUtc().toIso8601String(),
      });

  test('an event spanning days shows on each of them', () {
    final e = event(DateTime(2026, 12, 30, 9), DateTime(2027, 1, 2, 16));
    expect(e.overlaps(DateTime(2026, 12, 29), DateTime(2026, 12, 29)), isFalse);
    expect(e.overlaps(DateTime(2026, 12, 30), DateTime(2026, 12, 30)), isTrue);
    expect(e.overlaps(DateTime(2027, 1, 2), DateTime(2027, 1, 2)), isTrue);
    expect(e.overlaps(DateTime(2027, 1, 3), DateTime(2027, 1, 3)), isFalse);
  });

  test('ending at midnight does not spill into the next day', () {
    expect(event(DateTime(2026, 12, 30), DateTime(2026, 12, 31)).lastDay, DateTime(2026, 12, 30));
  });

  test('no end time means a one-day event', () {
    expect(event(DateTime(2026, 12, 30, 9)).lastDay, DateTime(2026, 12, 30));
  });
}
