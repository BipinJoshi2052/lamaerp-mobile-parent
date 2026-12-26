import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/clock.dart';
import '../../core/network/providers.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';

const _dayKeys = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

/// Sunday = 0. The API sends English day names, long or short; -1 for anything else.
int weekdayIndex(String day) {
  final d = day.trim().toLowerCase();
  return d.length < 3 ? -1 : _dayKeys.indexOf(d.substring(0, 3));
}

int todayIndex() => DateTime.now().weekday % 7;

String weekdayName(AppLocalizations l10n, int index) => switch (index) {
      0 => l10n.sunday,
      1 => l10n.monday,
      2 => l10n.tuesday,
      3 => l10n.wednesday,
      4 => l10n.thursday,
      5 => l10n.friday,
      _ => l10n.saturday,
    };

class TimetableEntry {
  final int weekday; // Sunday = 0
  final String? startTime, endTime, subjectName, teacherName, substituteTeacherName;
  final int order;
  final bool isBreak;

  TimetableEntry.fromJson(Map json)
      : weekday = weekdayIndex(json['day'] as String? ?? ''),
        startTime = json['startTime'] as String?,
        endTime = json['endTime'] as String?,
        subjectName = json['subjectName'] as String?,
        teacherName = json['teacherName'] as String?,
        substituteTeacherName = json['substituteTeacherName'] as String?,
        order = json['order'] as int? ?? 0,
        isBreak = json['isBreak'] as bool? ?? false;
}

class StudentTimetable {
  final List<TimetableEntry> entries;
  StudentTimetable(this.entries);

  factory StudentTimetable.fromJson(Map json) =>
      StudentTimetable(((json['entries'] as List?) ?? const []).map((e) => TimetableEntry.fromJson(e as Map)).toList());

  List<TimetableEntry> on(int weekday) =>
      entries.where((e) => e.weekday == weekday).toList()..sort((a, b) => a.order.compareTo(b.order));

  /// The class going on at [now], or else the next one that day. Null when there are none left.
  ({TimetableEntry entry, bool isNow})? nextClass(DateTime now) {
    final minute = now.hour * 60 + now.minute;
    for (final e in on(now.weekday % 7)) {
      final start = clockMinutes(e.startTime);
      if (e.isBreak || start == null) continue;
      if (minute < start) return (entry: e, isNow: false);
      final end = clockMinutes(e.endTime);
      if (end != null && minute < end) return (entry: e, isNow: true);
    }
    return null;
  }
}

final timetableProvider = FutureProvider.autoDispose.family<StudentTimetable, String>((ref, studentUserId) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get(
        ref.watch(isStudentProvider) ? '/api/timetable/me' : '/api/timetable/student/$studentUserId',
        fromData: (d) => StudentTimetable.fromJson(d as Map),
      );
  return result.dataOrThrow;
});
