import 'dart:convert';

/// One comment from the teacher on handed-in work.
class TeacherRemark {
  final String text;
  final String? teacherName;
  final DateTime? date;
  const TeacherRemark(this.text, {this.teacherName, this.date});

  /// The portal keeps comments as JSON text, {"comments": [{text, date, teacherName}]}. Older ones are
  /// {"text": ...} or just the words themselves.
  static List<TeacherRemark> listFrom(Object? value) {
    final raw = value is String ? value.trim() : '';
    if (raw.isEmpty) return const [];
    Object? parsed;
    try {
      parsed = jsonDecode(raw);
    } on FormatException {
      // Plain words.
    }
    if (parsed is! Map) return [TeacherRemark(raw)];
    final comments = parsed['comments'];
    return [
      for (final c in comments is List ? comments : [parsed])
        if (c is Map && '${c['text'] ?? ''}'.trim().isNotEmpty)
          TeacherRemark(
            '${c['text']}'.trim(),
            teacherName: HomeworkItem._text(c['teacherName']),
            date: DateTime.tryParse('${c['date']}'),
          ),
    ];
  }
}

/// HomeworkSubmissionResponse: one row per homework item for a given student.
class HomeworkItem {
  final String homeworkId, title, subjectName;

  /// The calendar day it's due.
  final DateTime dueDate;
  final DateTime? handedInAt;
  final String? studentComments, grade, description;
  final List<TeacherRemark> remarks;

  /// Files the teacher attached, and files the student handed in.
  final List<String> teacherFiles, handedInFiles;

  HomeworkItem({
    required this.homeworkId,
    required this.title,
    required this.subjectName,
    required this.dueDate,
    required this.handedInAt,
    required this.studentComments,
    required this.grade,
    required this.remarks,
    required this.description,
    required this.teacherFiles,
    required this.handedInFiles,
  });

  factory HomeworkItem.fromJson(Map json) {
    final due = DateTime.parse(json['dueDate'] as String);
    return HomeworkItem(
      homeworkId: json['homeworkId'] as String? ?? '',
      title: json['homeworkTitle'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? '',
      dueDate: DateTime(due.year, due.month, due.day),
      handedInAt: json['submittedAt'] != null ? DateTime.tryParse(json['submittedAt'] as String)?.toLocal() : null,
      studentComments: _text(json['studentComments']),
      grade: _text(json['grade']),
      remarks: TeacherRemark.listFrom(json['remarks']),
      description: _text(json['description']),
      teacherFiles: _ids(json['homeworkAttachmentIds']),
      handedInFiles: _ids(json['attachmentIds']),
    );
  }

  static String? _text(Object? v) {
    final s = (v as String?)?.trim() ?? '';
    return s.isEmpty ? null : s;
  }

  static List<String> _ids(Object? v) => ((v as List?) ?? const []).map((e) => '$e').toList();

  bool get isToDo => handedInAt == null;
  bool get isChecked => grade != null || remarks.isNotEmpty;

  /// Whole days until it's due: 0 today, negative when it's late.
  int daysLeft(DateTime now) =>
      DateTime.utc(dueDate.year, dueDate.month, dueDate.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}
