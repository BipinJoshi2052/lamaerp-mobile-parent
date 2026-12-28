import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/clock.dart';
import '../../features/timetable/timetable_data.dart';
import 'class_list.dart';
import 'class_room.dart';
import 'online.dart';

class Period {
  final int weekday; // Sunday = 0
  final int order;
  final String? startTime, endTime, subjectName;
  final String roomName, room;

  Period.fromJson(Map json)
      : weekday = weekdayIndex(json['day'] as String? ?? ''),
        order = json['order'] as int? ?? 0,
        startTime = json['startTime'] as String?,
        endTime = json['endTime'] as String?,
        subjectName = json['subjectName'] as String?,
        roomName = '${json['className'] ?? ''} ${json['sectionName'] ?? ''}'.trim(),
        room = roomKey(json['classId'] as String, json['sectionId'] as String);
}

/// A period on a certain date. [takenBy] is set when another teacher takes it that day; [isExtra] when
/// it is another teacher's period that this one takes.
typedef PeriodOnDay = ({Period period, String? takenBy, bool isExtra});

class TeacherTimetable {
  final List<Period> periods;
  final List<({String day, bool takenByMe, String? substitute, Period period})> changes;

  TeacherTimetable.fromJson(Map json)
      : periods = [for (final p in (json['periods'] as List?) ?? const []) Period.fromJson(p as Map)],
        changes = [
          for (final c in (json['changes'] as List?) ?? const [])
            (
              day: ((c as Map)['date'] as String).substring(0, 10),
              takenByMe: c['takenByMe'] as bool? ?? false,
              substitute: c['substituteTeacherName'] as String?,
              period: Period.fromJson(c['period'] as Map),
            ),
        ];

  bool get isEmpty => periods.isEmpty && changes.isEmpty;

  List<PeriodOnDay> on(DateTime date) {
    final changed = changes.where((c) => c.day == dayKey(date)).toList();
    final all = <PeriodOnDay>[
      for (final p in periods)
        if (p.weekday == date.weekday % 7)
          (
            period: p,
            takenBy: changed
                .where((c) => !c.takenByMe && c.period.room == p.room && c.period.order == p.order)
                .map((c) => c.substitute ?? '')
                .firstOrNull,
            isExtra: false,
          ),
      for (final c in changed)
        if (c.takenByMe) (period: c.period, takenBy: null, isExtra: true),
    ];
    int start(PeriodOnDay p) => clockMinutes(p.period.startTime) ?? 24 * 60 + p.period.order;
    return all..sort((a, b) => start(a).compareTo(start(b)));
  }

  /// The class going on at [now], or else the next one that day. [minutes] is how long until it starts.
  ({Period period, int minutes})? nextClass(DateTime now) {
    final minute = now.hour * 60 + now.minute;
    for (final (:period, :takenBy, isExtra: _) in on(now)) {
      final start = clockMinutes(period.startTime);
      if (takenBy != null || start == null) continue;
      if (minute < start) return (period: period, minutes: start - minute);
      final end = clockMinutes(period.endTime);
      if (end != null && minute < end) return (period: period, minutes: 0);
    }
    return null;
  }
}

final teacherTimetableProvider = FutureProvider<Loaded<TeacherTimetable>>((ref) => loadOrSaved(
      ref,
      key: 'timetable',
      path: '/api/timetable/teacher/me',
      parse: (d) => TeacherTimetable.fromJson(d as Map),
    ));
