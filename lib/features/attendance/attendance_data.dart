import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/providers.dart';
import '../home/application/home_providers.dart';

enum AttendanceStatus { absent, present, tardy }

class AttendanceDay {
  final DateTime date;
  final AttendanceStatus status;
  final String? remarks;
  AttendanceDay({required this.date, required this.status, this.remarks});

  factory AttendanceDay.fromJson(Map json) {
    // The server stores the school day as midnight UTC. Its year, month and day are the ones meant;
    // converting it to the phone's time could move it to another day.
    final d = DateTime.parse(json['date'] as String);
    return AttendanceDay(
      date: DateTime(d.year, d.month, d.day),
      status: switch (json['status'] as int) { 1 => AttendanceStatus.present, 2 => AttendanceStatus.tardy, _ => AttendanceStatus.absent },
      remarks: json['remarks'] as String?,
    );
  }
}

/// Attendance between two days. Counted the way the server does it: late still counts as attended.
class AttendanceSummary {
  final List<AttendanceDay> records;
  AttendanceSummary(Iterable<AttendanceDay> records)
      : records = records.toList()..sort((a, b) => a.date.compareTo(b.date));

  int _count(AttendanceStatus s) => records.where((r) => r.status == s).length;
  int get present => _count(AttendanceStatus.present);
  int get lateDays => _count(AttendanceStatus.tardy);
  int get absent => _count(AttendanceStatus.absent);
  int get total => records.length;
  int get attended => present + lateDays;

  /// 0 to 1, or null when nothing has been recorded, which is not the same as 0%.
  double? get rate => total == 0 ? null : attended / total;

  /// A school that takes attendance per subject has several records a day; the day shows the one
  /// that most needs a parent's attention.
  AttendanceStatus? statusOn(DateTime day) {
    AttendanceStatus? found;
    for (final r in records) {
      if (r.date != day) continue;
      if (r.status == AttendanceStatus.absent) return r.status;
      if (found != AttendanceStatus.tardy) found = r.status;
    }
    return found;
  }
}

final _adMonthProvider =
    FutureProvider.autoDispose.family<List<AttendanceDay>, ({String studentUserId, int year, int month})>((ref, key) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get(
        ref.watch(isStudentProvider) ? '/api/attendance/me' : '/api/attendance/student/${key.studentUserId}',
        query: {'year': key.year, 'month': key.month},
        fromData: (d) => (((d as Map)['records'] as List?) ?? const []).map((e) => AttendanceDay.fromJson(e as Map)).toList(),
      );
  return result.dataOrThrow;
});

typedef AttendancePeriod = ({String studentUserId, DateTime from, DateTime to});

/// The server answers by AD month, and a Nepali month touches two of them.
final attendanceProvider = FutureProvider.autoDispose.family<AttendanceSummary, AttendancePeriod>((ref, period) async {
  final months = <Future<List<AttendanceDay>>>[];
  for (var m = DateTime(period.from.year, period.from.month); !m.isAfter(period.to); m = DateTime(m.year, m.month + 1)) {
    months.add(ref.watch(_adMonthProvider((studentUserId: period.studentUserId, year: m.year, month: m.month)).future));
  }
  final days = (await Future.wait(months)).expand((d) => d);
  return AttendanceSummary(days.where((d) => !d.date.isBefore(period.from) && !d.date.isAfter(period.to)));
});

/// The month on the calendar now, in whichever calendar the person uses.
AttendancePeriod thisMonthOf(String studentUserId, AppDates dates) {
  final month = dates.monthOf(DateTime.now());
  return (studentUserId: studentUserId, from: month.first, to: month.last);
}

void refreshAttendance(WidgetRef ref) {
  ref.invalidate(_adMonthProvider);
  ref.invalidate(attendanceProvider);
}
