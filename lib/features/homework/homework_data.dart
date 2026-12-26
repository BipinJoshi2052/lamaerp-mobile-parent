import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/providers.dart';
import '../home/application/home_providers.dart';
import 'homework_models.dart';

/// One student's homework, soonest due first.
final homeworkListProvider = FutureProvider.autoDispose.family<List<HomeworkItem>, String>((ref, studentUserId) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get(
        ref.watch(isStudentProvider) ? '/api/homework/me' : '/api/homework/student/$studentUserId',
        fromData: (d) => (d as List).map((e) => HomeworkItem.fromJson(e as Map)).toList(),
      );
  return result.dataOrThrow..sort((a, b) => a.dueDate.compareTo(b.dueDate));
});
