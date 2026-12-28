import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_result.dart';
import '../../core/network/providers.dart';
import '../../core/storage/phone_cache.dart';
import '../../features/home/application/home_providers.dart';
import 'class_room.dart';
import 'online.dart';

/// The numbers the server uses.
enum Mark {
  absent,
  present,
  cameLate;

  static Mark? of(Object? status) => status is int && status >= 0 && status < values.length ? values[status] : null;
}

class ClassStudent {
  final String studentId, userId, name;
  final int? roll;
  final String? photoUrl;

  /// What is saved on the server for the day. Null when attendance wasn't taken.
  final Mark? mark;
  final String? remarks;

  /// Leave was asked for on this day, and not refused.
  final bool onLeave;

  /// [sameDay] is false when the list is a copy from another day: the names still help, the rest doesn't.
  ClassStudent.fromJson(Map json, {bool sameDay = true})
      : studentId = json['studentId'] as String,
        userId = json['userId'] as String,
        name = json['name'] as String? ?? '',
        roll = json['rollNumber'] as int?,
        photoUrl = (json['thumbUrl'] ?? json['photoUrl']) as String?,
        mark = sameDay ? Mark.of(json['status']) : null,
        remarks = sameDay ? json['remarks'] as String? : null,
        onLeave = sameDay && ((json['leaveNotes'] as List?) ?? const []).any((n) => (n as Map)['status'] != 2);
}

class ClassList {
  final List<ClassStudent> students;

  /// When attendance was last saved, exactly as the server wrote it: it is sent back unchanged so the
  /// server can tell whether someone else saved in between.
  final String? savedAtUtc;

  /// Whether this list knows about the day that was asked for, and not only the names.
  final bool knowsDay;
  final bool fromPhone;
  const ClassList({required this.students, this.savedAtUtc, this.knowsDay = true, this.fromPhone = false});

  bool get isTaken => savedAtUtc != null;

  factory ClassList.fromJson(List rows, {bool sameDay = true, bool fromPhone = false}) {
    final students = [for (final r in rows) ClassStudent.fromJson(r as Map, sameDay: sameDay)];
    // By roll number; students without one come last, by name.
    students.sort((a, b) {
      final byRoll = (a.roll ?? 1 << 30).compareTo(b.roll ?? 1 << 30);
      return byRoll != 0 ? byRoll : a.name.compareTo(b.name);
    });
    return ClassList(
      students: students,
      savedAtUtc: sameDay && rows.isNotEmpty ? (rows.first as Map)['savedAtUtc'] as String? : null,
      knowsDay: sameDay,
      fromPhone: fromPhone,
    );
  }
}

/// "2026-12-27", the form in which days are kept and compared.
String dayKey(DateTime d) => AppDates.toApiDate(d).substring(0, 10);

DateTime today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

typedef ClassDay = ({String room, String day});

/// The students of one class, with their attendance on one day.
final classListProvider = FutureProvider.autoDispose.family<ClassList, ClassDay>((ref, day) async {
  final userId = ref.watch(sessionUserIdProvider) ?? '';
  final api = ref.watch(apiClientProvider);
  final online = ref.watch(onlineProvider.notifier);
  final result = await fetchClass(api, userId, day);
  noteAnswer(online, result);
  if (!result.isUnreachable) return result.dataOrThrow;
  final copy = await savedClass(userId, day);
  return copy ?? result.dataOrThrow;
});

/// Asks the server. The newest day is kept on the phone; looking back at an older one doesn't replace it.
Future<ApiResult<ClassList>> fetchClass(ApiClient api, String userId, ClassDay day) {
  final [classId, sectionId] = day.room.split('_');
  return api.get<ClassList>(
    '/api/attendance/students',
    query: {'classId': classId, 'sectionId': sectionId, 'date': day.day},
    fromData: (d) {
      final list = ClassList.fromJson(d as List);
      if (day.day == dayKey(today())) PhoneCache.write(userId, _copyKey(day.room), {'day': day.day, 'students': d});
      return list;
    },
  );
}

String _copyKey(String room) => 'class_$room';

Future<ClassList?> savedClass(String userId, ClassDay day) async {
  final data = (await PhoneCache.read(userId, _copyKey(day.room)))?.data as Map?;
  if (data == null) return null;
  return ClassList.fromJson(data['students'] as List, sameDay: data['day'] == day.day, fromPhone: true);
}

/// More classes than a teacher has. Someone who sees the whole school doesn't get every student's name
/// copied to their phone.
const _mostClassesToCopy = 15;

/// How many students of a class are saved on this phone.
typedef PhoneCopy = ({ClassRoom room, int? students});

/// Saves today's list of each of the teacher's classes, one after the other, so attendance can be taken
/// without internet. A null count means that class isn't on the phone.
final phoneCopiesProvider = FutureProvider<List<PhoneCopy>>((ref) async {
  final userId = ref.watch(sessionUserIdProvider) ?? '';
  final api = ref.watch(apiClientProvider);
  final rooms = ref.watch(roomsProvider);
  final day = dayKey(today());
  final copies = <PhoneCopy>[];
  var reachable = true;
  for (final room in rooms.take(_mostClassesToCopy)) {
    final classDay = (room: room.key, day: day);
    var list = await savedClass(userId, classDay);
    if (reachable && (list == null || !list.knowsDay)) {
      final result = await fetchClass(api, userId, classDay);
      reachable = !result.isUnreachable;
      list = result.data ?? list;
    }
    copies.add((room: room, students: list?.students.length));
  }
  return copies;
});

/// Gets every list again, however new the copy on the phone is. False when that didn't work.
Future<bool> updatePhoneCopies(WidgetRef ref) async {
  final userId = ref.read(sessionUserIdProvider) ?? '';
  final api = ref.read(apiClientProvider);
  final rooms = ref.read(roomsProvider).take(_mostClassesToCopy).toList();
  final day = dayKey(today());
  var ok = true;
  for (final room in rooms) {
    ok = ok && (await fetchClass(api, userId, (room: room.key, day: day))).ok;
  }
  if (ref.context.mounted) ref.invalidate(phoneCopiesProvider);
  return ok;
}
