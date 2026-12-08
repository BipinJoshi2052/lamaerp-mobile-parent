import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';

class ExamResult {
  final String examId, examName, examType, className, sectionName, division, status;
  final double obtained, fullMarks, percent, gpa;
  final bool isFail, isPublished;
  final int rank;
  final DateTime startDate;

  ExamResult({
    required this.examId, required this.examName, required this.examType, required this.className,
    required this.sectionName, required this.division, required this.status, required this.obtained,
    required this.fullMarks, required this.percent, required this.gpa, required this.isFail,
    required this.isPublished, required this.rank, required this.startDate,
  });

  factory ExamResult.fromJson(Map json) => ExamResult(
        examId: json['ExamId'] as String,
        examName: json['ExamName'] as String? ?? '',
        examType: json['ExamType'] as String? ?? '',
        className: json['ClassName'] as String? ?? '',
        sectionName: json['SectionName'] as String? ?? '',
        division: json['Division'] as String? ?? '',
        status: json['Status'] as String? ?? '',
        obtained: (json['Obtained'] as num?)?.toDouble() ?? 0,
        fullMarks: (json['FullMarks'] as num?)?.toDouble() ?? 0,
        percent: (json['Percent'] as num?)?.toDouble() ?? 0,
        gpa: (json['Gpa'] as num?)?.toDouble() ?? 0,
        isFail: json['IsFail'] as bool? ?? false,
        isPublished: json['IsPublished'] as bool? ?? false,
        rank: json['Rank'] as int? ?? 0,
        startDate: DateTime.parse(json['StartDate'] as String),
      );
}

final _resultsProvider = FutureProvider.autoDispose.family<List<ExamResult>, String>((ref, studentId) async {
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    '/api/exams/students/$studentId/results',
    query: {'publishedOnly': true},
    fromData: (d) => (d as List).map((e) => ExamResult.fromJson(e as Map)).toList(),
  );
  return result.data ?? [];
});

class ResultsScreen extends ConsumerWidget {
  final String studentId;
  const ResultsScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_resultsProvider(studentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: async.when(
        data: (results) {
          if (results.isEmpty) {
            return const Center(child: Text('No published results yet.', style: TextStyle(color: AppColors.textSecondary)));
          }
          final sorted = [...results]..sort((a, b) => b.startDate.compareTo(a.startDate));
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_resultsProvider(studentId)),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final r = sorted[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(r.examName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: r.isFail ? AppColors.dangerBg : AppColors.tilePurple,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('GPA ${r.gpa.toStringAsFixed(2)} · ${r.division}',
                                  style: TextStyle(color: r.isFail ? AppColors.danger : const Color(0xFF7C3AED), fontWeight: FontWeight.w700, fontSize: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(DateFormat.yMMMd().format(r.startDate), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _Stat(label: 'Rank', value: r.rank > 0 ? '${r.rank}' : '—'),
                            ),
                            Expanded(
                              child: _Stat(label: 'Marks', value: '${r.obtained.toStringAsFixed(0)} / ${r.fullMarks.toStringAsFixed(0)}'),
                            ),
                            Expanded(
                              child: _Stat(label: 'Percent', value: '${r.percent.toStringAsFixed(1)}%'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => const Center(child: Text('Could not load results.', style: TextStyle(color: AppColors.danger))),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      ],
    );
  }
}
