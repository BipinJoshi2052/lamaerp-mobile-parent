import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/providers.dart';
import '../home/application/home_providers.dart';
import 'exam_models.dart';

/// Students are refused the `/student/{id}` addresses and have their own `/me` ones instead.
String _base(Ref ref, String studentUserId) =>
    ref.watch(isStudentProvider) ? '/api/exams/me/exams' : '/api/exams/student/$studentUserId/exams';

final studentExamsProvider = FutureProvider.autoDispose.family<List<StudentExam>, String>((ref, studentUserId) async {
  ref.watch(sessionUserIdProvider);
  final path = _base(ref, studentUserId);
  final result = await ref.watch(apiClientProvider).get(
        path,
        fromData: (d) => (d as List).map((e) => StudentExam.fromJson(e as Map)).toList(),
      );
  return StudentExam.sorted(result.dataOrThrow, DateTime.now());
});

typedef ReportCardKey = ({String studentUserId, String examId});

/// Null when the server has no card to show: the exam was for an earlier class, or its results
/// aren't published.
final reportCardProvider = FutureProvider.autoDispose.family<ReportCard?, ReportCardKey>((ref, key) async {
  ref.watch(sessionUserIdProvider);
  final path = '${_base(ref, key.studentUserId)}/${key.examId}/report-card';
  final result = await ref.watch(apiClientProvider).get(path, fromData: (d) => ReportCard.fromJson(d as Map));
  if (result.statusCode == 404) return null;
  return result.dataOrThrow;
});
