import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'class_room.dart';
import 'online.dart';

class GivenHomework {
  final String id, title, description, room, roomName, subjectName;
  final DateTime dueDate;
  final int handedIn;

  GivenHomework.fromJson(Map json)
      : id = json['id'] as String,
        title = json['title'] as String? ?? '',
        description = json['description'] as String? ?? '',
        room = roomKey(json['classId'] as String, json['sectionId'] as String),
        roomName = '${json['className'] ?? ''} ${json['sectionName'] ?? ''}'.trim(),
        subjectName = json['subjectName'] as String? ?? '',
        dueDate = _day(json['dueDate'] as String),
        handedIn = json['totalSubmissions'] as int? ?? 0;

  /// The calendar day as it was typed, whatever the phone's time zone.
  static DateTime _day(String text) {
    final d = DateTime.parse(text);
    return DateTime(d.year, d.month, d.day);
  }
}

typedef HomeworkPage = ({List<GivenHomework> items, bool hasMore});

/// Homework in the teacher's classes, newest first, one page at a time.
final givenHomeworkProvider = FutureProvider.autoDispose.family<Loaded<HomeworkPage>, int>((ref, page) => loadOrSaved(
      ref,
      key: 'homework_$page',
      path: '/api/homework',
      query: {'page': page, 'pageSize': 30},
      parse: (d) => (
        items: [for (final h in (d as Map)['items'] as List) GivenHomework.fromJson(h as Map)],
        hasMore: page * 30 < (d['totalCount'] as int? ?? 0),
      ),
    ));
