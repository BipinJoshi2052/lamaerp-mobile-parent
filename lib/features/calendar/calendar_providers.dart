import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/providers.dart';
import '../home/application/home_providers.dart';
import 'calendar_event.dart';

/// First and last calendar day, both included.
typedef DayRange = ({DateTime from, DateTime to});

/// The school's shared events. The backend already leaves out CRM meetings for parents and
/// students.
final calendarEventsProvider = FutureProvider.autoDispose.family<List<CalendarEvent>, DayRange>((ref, range) async {
  ref.watch(sessionUserIdProvider);
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    '/api/calendar/events',
    query: {
      // The API matches on start time only, so look back a month to catch an event that is
      // already running when the range begins.
      'fromUtc': DateTime(range.from.year, range.from.month, range.from.day - 31).toUtc().toIso8601String(),
      'toUtc': DateTime(range.to.year, range.to.month, range.to.day, 23, 59, 59).toUtc().toIso8601String(),
    },
    fromData: (d) => (d as List)
        .map((e) => e as Map)
        // Staff can mark an event private; those aren't meant for families.
        .where((e) => e['visibility'] != 'private')
        .map(CalendarEvent.fromJson)
        .where((e) => e.overlaps(range.from, range.to))
        .toList(),
  );
  return result.dataOrThrow;
});

/// Today and the next 30 days, for Home.
final upcomingEventsProvider = FutureProvider.autoDispose<List<CalendarEvent>>((ref) {
  final now = DateTime.now();
  return ref.watch(calendarEventsProvider((
    from: DateTime(now.year, now.month, now.day),
    to: DateTime(now.year, now.month, now.day + 30),
  )).future);
});
