import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'online.dart';

/// One class and section the teacher was given in the portal, with the subjects they teach there.
class ClassRoom {
  final String classId, className, sectionId, sectionName;
  final bool isClassTeacher;
  final List<({String id, String name})> subjects;

  ClassRoom.fromJson(Map json)
      : classId = json['classId'] as String,
        className = json['className'] as String? ?? '',
        sectionId = json['sectionId'] as String,
        sectionName = json['sectionName'] as String? ?? '',
        isClassTeacher = json['isClassTeacher'] as bool? ?? false,
        subjects = [
          for (final s in (json['subjects'] as List?) ?? const [])
            (id: (s as Map)['id'] as String, name: s['name'] as String? ?? ''),
        ];

  String get key => roomKey(classId, sectionId);

  /// "Grade 8 A".
  String get name => '$className $sectionName'.trim();

  /// "8A", or "NA" for a class without a number, such as Nursery.
  String get shortName {
    final number = RegExp(r'\d+').firstMatch(className)?[0];
    String first(String s) => s.isEmpty ? '' : s.substring(0, 1).toUpperCase();
    return '${number ?? first(className)}${sectionName.length <= 2 ? sectionName.toUpperCase() : first(sectionName)}';
  }

  String get subjectNames => subjects.map((s) => s.name).join(', ');
}

String roomKey(String classId, String sectionId) => '${classId}_$sectionId';

/// The teacher's own classes. Empty when the school hasn't given them any yet.
final myRoomsProvider = FutureProvider<Loaded<List<ClassRoom>>>((ref) => loadOrSaved(
      ref,
      key: 'classes',
      path: '/api/academic/my-classes',
      parse: (d) => [for (final r in d as List) ClassRoom.fromJson(r as Map)],
    ));

/// The same, for places that can do without while it loads.
final roomsProvider = Provider<List<ClassRoom>>(
  (ref) => ref.watch(myRoomsProvider).maybeWhen(data: (r) => r.data, orElse: () => const []),
);

final roomProvider = Provider.family<ClassRoom?, String>(
  (ref, key) => ref.watch(roomsProvider).where((r) => r.key == key).firstOrNull,
);
