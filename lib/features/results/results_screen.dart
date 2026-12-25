import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/error_retry.dart';
import '../home/application/home_providers.dart';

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
        examId: json['examId'] as String,
        examName: json['examName'] as String? ?? '',
        examType: json['examType'] as String? ?? '',
        className: json['className'] as String? ?? '',
        sectionName: json['sectionName'] as String? ?? '',
        division: json['division'] as String? ?? '',
        status: json['status'] as String? ?? '',
        obtained: (json['obtained'] as num?)?.toDouble() ?? 0,
        fullMarks: (json['fullMarks'] as num?)?.toDouble() ?? 0,
        percent: (json['percent'] as num?)?.toDouble() ?? 0,
        gpa: (json['gpa'] as num?)?.toDouble() ?? 0,
        isFail: json['isFail'] as bool? ?? false,
        isPublished: json['isPublished'] as bool? ?? false,
        rank: json['rank'] as int? ?? 0,
        startDate: DateTime.parse(json['startDate'] as String),
      );

  /// GET /api/exams/me/exams' row (StudentExamDto). It lists every published exam; the marks are
  /// only filled in once that exam's results are published.
  factory ExamResult.fromStudentExam(Map json) => ExamResult.fromJson({
        ...json,
        'examName': json['name'],
        'examType': json['type'],
        'isPublished': json['resultPublished'],
      });
}

final _resultsProvider = FutureProvider.autoDispose.family<List<ExamResult>, String>((ref, studentId) async {
  final api = ref.watch(apiClientProvider);
  if (ref.watch(isStudentProvider)) {
    final mine = await api.get(
      '/api/exams/me/exams',
      fromData: (d) => (d as List)
          .map((e) => e as Map)
          .where((e) => e['resultPublished'] == true && e['obtained'] != null)
          .map(ExamResult.fromStudentExam)
          .toList(),
    );
    return mine.dataOrThrow;
  }
  final result = await api.get(
    '/api/exams/students/$studentId/results',
    query: {'publishedOnly': true},
    fromData: (d) => (d as List).map((e) => ExamResult.fromJson(e as Map)).toList(),
  );
  return result.dataOrThrow;
});

class ResultsScreen extends ConsumerWidget {
  final String studentId;
  const ResultsScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (studentId == allChildrenRouteSegment) {
      final childrenAsync = ref.watch(myChildrenProvider);
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.results)),
        body: childrenAsync.when(
          data: (children) {
            if (children.isEmpty) {
              return Center(child: Text(context.l10n.noChildrenLinked, style: const TextStyle(color: AppColors.textSecondary)));
            }
            return RefreshIndicator(
              onRefresh: () async {
                for (final c in children) {
                  ref.invalidate(_resultsProvider(c.studentId));
                }
              },
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  for (final c in children) ...[
                    Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 10),
                    _ChildResultsBody(studentId: c.studentId),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => ErrorRetry(title: context.l10n.loadChildrenFailed, error: e, onRetry: () => ref.invalidate(myChildrenProvider)),
        ),
      );
    }

    final async = ref.watch(_resultsProvider(studentId));

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.results)),
      body: async.when(
        data: (results) {
          if (results.isEmpty) {
            return Center(child: Text(context.l10n.noResults, style: const TextStyle(color: AppColors.textSecondary)));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_resultsProvider(studentId)),
            child: _ResultsList(studentId: studentId, results: results, padding: const EdgeInsets.all(20)),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => ErrorRetry(
          title: context.l10n.loadResultsFailed,
          error: e,
          onRetry: () => ref.invalidate(_resultsProvider(studentId)),
        ),
      ),
    );
  }
}

/// One child's published results — reused inside "All children" mode's section list.
class _ChildResultsBody extends ConsumerWidget {
  final String studentId;
  const _ChildResultsBody({required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_resultsProvider(studentId));
    return async.when(
      data: (results) => results.isEmpty
          ? Text(context.l10n.noResults, style: const TextStyle(color: AppColors.textSecondary))
          : _ResultsList(studentId: studentId, results: results, shrinkWrap: true),
      loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: CircularProgressIndicator())),
      error: (e, st) => ErrorRetry(
        title: context.l10n.loadResultsFailed,
        error: e,
        onRetry: () => ref.invalidate(_resultsProvider(studentId)),
      ),
    );
  }
}

class _ResultsList extends ConsumerWidget {
  final String studentId;
  final List<ExamResult> results;
  final bool shrinkWrap;
  final EdgeInsets padding;
  const _ResultsList({required this.studentId, required this.results, this.shrinkWrap = false, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final l10n = context.l10n;
    // Results are listed by student record, but a report card is asked for by the student's user id.
    final studentUserId = ref.watch(myChildrenProvider).maybeWhen(
          data: (children) => children.where((c) => c.studentId == studentId).map((c) => c.studentUserId).firstOrNull,
          orElse: () => null,
        );
    final sorted = [...results]..sort((a, b) => b.startDate.compareTo(a.startDate));
    return ListView.separated(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final r = sorted[i];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: studentUserId == null ? null : () => context.push('/report-card/$studentUserId/${r.examId}'),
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
                      child: Text([l10n.gpa(dates.digits(r.gpa.toStringAsFixed(2))), if (r.division.isNotEmpty) r.division].join(' · '),
                          style: TextStyle(color: r.isFail ? AppColors.danger : const Color(0xFF7C3AED), fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(dates.full(r.startDate), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Stat(label: l10n.rank, value: r.rank > 0 ? dates.digits(r.rank) : '—'),
                    ),
                    Expanded(
                      child: _Stat(label: l10n.marks, value: dates.digits('${r.obtained.toStringAsFixed(0)} / ${r.fullMarks.toStringAsFixed(0)}')),
                    ),
                    Expanded(
                      child: _Stat(label: l10n.percent, value: dates.digits('${r.percent.toStringAsFixed(1)}%')),
                    ),
                  ],
                ),
                if (studentUserId != null) ...[
                  const SizedBox(height: 12),
                  Text(l10n.viewReportCard, style: const TextStyle(color: AppColors.info, fontWeight: FontWeight.w700, fontSize: 13)),
                ],
              ],
            ),
            ),
          ),
        );
      },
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
