import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/dates/app_dates.dart';
import 'package:lamaerp_mobile_parent/core/dates/clock.dart';
import 'package:lamaerp_mobile_parent/core/security/app_lock.dart';
import 'package:lamaerp_mobile_parent/core/storage/app_prefs.dart';
import 'package:lamaerp_mobile_parent/core/storage/startup_prefs.dart';
import 'package:lamaerp_mobile_parent/features/attendance/attendance_data.dart';
import 'package:lamaerp_mobile_parent/features/exams/exam_models.dart';
import 'package:lamaerp_mobile_parent/features/homework/homework_models.dart';
import 'package:lamaerp_mobile_parent/features/results/results_data.dart';
import 'package:lamaerp_mobile_parent/features/timetable/timetable_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('times typed in different ways', () {
    expect(clockMinutes('10:15'), 615);
    expect(clockMinutes('10:15:00'), 615);
    expect(clockMinutes('2:10 PM'), 850);
    expect(clockMinutes('12:05 am'), 5);
    expect(clockMinutes('25:00'), isNull);
    expect(clockMinutes('Morning shift'), isNull);
    expect(clockMinutes(null), isNull);
  });

  test('the next class skips breaks, and knows when one is going on', () {
    final t = StudentTimetable.fromJson({
      'entries': [
        {'day': 'Sun', 'startTime': '10:00', 'endTime': '10:45', 'subjectName': 'Maths', 'order': 1},
        {'day': 'sunday', 'startTime': '10:45', 'endTime': '11:00', 'isBreak': true, 'order': 2},
        {'day': 'Sunday', 'startTime': '11:00', 'endTime': '11:45', 'subjectName': 'Science', 'order': 3},
      ],
    });
    // 27 December 2026 is a Sunday.
    String? at(int hour, int minute) {
      final next = t.nextClass(DateTime(2026, 12, 27, hour, minute));
      return next == null ? null : '${next.entry.subjectName} ${next.isNow}';
    }

    expect(at(8, 0), 'Maths false');
    expect(at(10, 20), 'Maths true');
    expect(at(10, 50), 'Science false');
    expect(at(11, 45), isNull);
    expect(t.nextClass(DateTime(2026, 12, 28, 8)), isNull);
  });

  test('attendance: late counts as present, and no records is not 0%', () {
    AttendanceDay day(int d, int status) => AttendanceDay.fromJson({'date': '2026-12-${d}T00:00:00Z', 'status': status});
    final month = AttendanceSummary([day(20, 1), day(21, 2), day(22, 0), day(23, 1), day(23, 0)]);
    expect((month.attended, month.total, month.rate), (3, 5, 0.6));
    expect(month.statusOn(DateTime(2026, 12, 21)), AttendanceStatus.tardy);
    // Present in one subject, absent in another: the absence is what shows.
    expect(month.statusOn(DateTime(2026, 12, 23)), AttendanceStatus.absent);
    expect(AttendanceSummary(const []).rate, isNull);
  });

  test('a month follows the date format', () {
    final bs = const AppDates(DateFormatPref.bikramSambatWithAd).monthOf(DateTime(2026, 12, 26));
    expect(bs.title, 'Poush 2083');
    expect(bs.first.isAfter(DateTime(2026, 12, 26)) || bs.last.isBefore(DateTime(2026, 12, 26)), isFalse);
    final ad = const AppDates(DateFormatPref.adOnly).monthOf(DateTime(2026, 12, 26));
    expect((ad.first, ad.last, ad.subtitle), (DateTime(2026, 12), DateTime(2026, 12, 31), null));
  });

  test('days left counts calendar days, not hours', () {
    final item = HomeworkItem.fromJson({'homeworkId': '1', 'dueDate': '2026-12-27T00:00:00Z'});
    expect(item.daysLeft(DateTime(2026, 12, 26, 23, 59)), 1);
    expect(item.daysLeft(DateTime(2026, 12, 27, 23, 59)), 0);
    expect(item.daysLeft(DateTime(2026, 12, 28)), -1);
  });

  test('a figure the school hides is never the headline', () {
    final exam = ExamResult.fromJson({'examId': 'e', 'startDate': '2026-10-01', 'percent': 82.0, 'gpa': 3.4});
    ReportCard card(Map<String, bool> display) => ReportCard.fromJson({
          'exam': {'name': 'First', 'type': 'terminal'},
          'summary': {'percent': 82.0, 'gpa': 3.4},
          'scale': {
            'entries': [
              {'grade': 'A', 'minPercent': 0, 'maxPercent': 100},
            ],
          },
          'template': {'gradingDisplay': display},
        });
    expect(headlineFor(exam, null)?.value, '3.40');
    expect(headlineFor(exam, card({'showGpa': false}))?.value, '82.0%');
    expect(headlineFor(exam, card({'showGpa': false, 'showPercentage': false}))?.value, 'A');
    expect(headlineFor(exam, card({'showGpa': false, 'showPercentage': false, 'showGrade': false})), isNull);
  });

  test('signing out turns the app lock off', () async {
    SharedPreferences.setMockInitialValues({'app_lock': true});
    await StartupPrefs.load();
    final lock = AppLockController();
    addTearDown(lock.dispose);
    expect(lock.debugState, (enabled: true, locked: true));
    await lock.reset();
    expect(lock.debugState, (enabled: false, locked: false));
    expect(await AppPrefs.appLock, isFalse);
    StartupPrefs.appLock = false;
  });
}
