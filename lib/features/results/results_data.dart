import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/providers.dart';
import '../exams/exam_models.dart';
import '../exams/exam_providers.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';

class ExamResult {
  final String examId, examName;
  final double obtained, fullMarks, percent, gpa;
  final bool isFail;
  final int rank;
  final DateTime startDate;

  ExamResult.fromJson(Map json)
      : examId = json['examId'] as String,
        examName = json['examName'] as String? ?? '',
        obtained = (json['obtained'] as num?)?.toDouble() ?? 0,
        fullMarks = (json['fullMarks'] as num?)?.toDouble() ?? 0,
        percent = (json['percent'] as num?)?.toDouble() ?? 0,
        gpa = (json['gpa'] as num?)?.toDouble() ?? 0,
        isFail = json['isFail'] as bool? ?? false,
        rank = json['rank'] as int? ?? 0,
        startDate = DateTime.parse(json['startDate'] as String);
}

/// One student's published results, newest first. A guardian's request takes the student record's
/// id, not the user id.
final resultsProvider = FutureProvider.autoDispose.family<List<ExamResult>, String>((ref, studentId) async {
  ref.watch(sessionUserIdProvider);
  final api = ref.watch(apiClientProvider);
  final result = ref.watch(isStudentProvider)
      // Lists every published exam; the marks are only filled in once its results are published.
      ? await api.get(
          '/api/exams/me/exams',
          fromData: (d) => (d as List)
              .map((e) => e as Map)
              .where((e) => e['resultPublished'] == true && e['obtained'] != null)
              .map((e) => ExamResult.fromJson({...e, 'examName': e['name']}))
              .toList(),
        )
      : await api.get(
          '/api/exams/students/$studentId/results',
          query: {'publishedOnly': true},
          fromData: (d) => (d as List).map((e) => ExamResult.fromJson(e as Map)).toList(),
        );
  return result.dataOrThrow..sort((a, b) => b.startDate.compareTo(a.startDate));
});

typedef LatestResult = ({ExamResult exam, ReportCard? card});
typedef StudentKey = ({String studentId, String studentUserId});

StudentKey studentKey(GuardianStudent s) => (studentId: s.studentId, studentUserId: s.studentUserId);

/// The newest result with its report card, which says which figures the school lets families see.
/// Null when nothing has been published.
final latestResultProvider = FutureProvider.autoDispose.family<LatestResult?, StudentKey>((ref, key) async {
  final results = await ref.watch(resultsProvider(key.studentId).future);
  if (results.isEmpty) return null;
  final exam = results.first;
  final card = await ref.watch(reportCardProvider((studentUserId: key.studentUserId, examId: exam.examId)).future);
  return (exam: exam, card: card);
});

void refreshResults(WidgetRef ref) {
  ref.invalidate(resultsProvider);
  ref.invalidate(reportCardProvider);
}

enum HeadlineKind { gpa, percent, grade }

/// The one figure that stands for a result, and how full its bar is.
typedef Headline = ({HeadlineKind kind, String value, double? fraction});

/// GPA if the school shows it, else the percentage, else the grade. Null when it shows none of
/// them. [card] may be missing (an exam from an earlier class); there is nothing hidden then.
Headline? headlineFor(ExamResult exam, ReportCard? card) {
  if ((card?.showGpa ?? true) && (exam.gpa > 0 || exam.isFail)) {
    return (kind: HeadlineKind.gpa, value: exam.gpa.toStringAsFixed(2), fraction: exam.gpa / 4);
  }
  if (card?.showPercent ?? true) {
    return (kind: HeadlineKind.percent, value: '${exam.percent.toStringAsFixed(1)}%', fraction: exam.percent / 100);
  }
  final grade = card?.overallGrade;
  return card != null && card.showGrade && grade != null ? (kind: HeadlineKind.grade, value: grade, fraction: null) : null;
}
