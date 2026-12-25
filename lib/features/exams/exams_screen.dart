import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import 'exam_models.dart';
import 'exam_providers.dart';

/// Exam timetables for one student, or for every child.
class ExamsScreen extends ConsumerWidget {
  final String studentUserId;
  const ExamsScreen({super.key, required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final showAll = studentUserId == allChildrenRouteSegment;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.exams)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(studentExamsProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: !showAll
              ? [_ExamsBody(studentUserId: studentUserId)]
              : ref.watch(myChildrenProvider).when(
                    data: (children) => [
                      if (children.isEmpty)
                        Text(l10n.noChildrenLinked, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                      for (final c in children) ...[
                        Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        const SizedBox(height: 10),
                        _ExamsBody(studentUserId: c.studentUserId),
                        const SizedBox(height: 24),
                      ],
                    ],
                    loading: () => [const Center(child: CircularProgressIndicator())],
                    error: (e, st) => [
                      ErrorRetry(title: l10n.loadChildrenFailed, error: e, onRetry: () => ref.invalidate(myChildrenProvider)),
                    ],
                  ),
        ),
      ),
    );
  }
}

class _ExamsBody extends ConsumerWidget {
  final String studentUserId;
  const _ExamsBody({required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ref.watch(studentExamsProvider(studentUserId)).when(
          data: (exams) => exams.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.noExams, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                )
              : Column(
                  children: [
                    for (final e in exams)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExamCard(key: ValueKey(e.id), exam: e, studentUserId: studentUserId),
                      ),
                  ],
                ),
          loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
          error: (e, st) => ErrorRetry(
            title: l10n.loadExamsFailed,
            error: e,
            onRetry: () => ref.invalidate(studentExamsProvider(studentUserId)),
          ),
        );
  }
}

class _ExamCard extends ConsumerWidget {
  final StudentExam exam;
  final String studentUserId;
  const _ExamCard({super.key, required this.exam, required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final phase = exam.phaseOn(DateTime.now());
    final (label, color) = switch (phase) {
      ExamPhase.ongoing => (l10n.examOngoing, AppColors.success),
      ExamPhase.upcoming => (l10n.examUpcoming, AppColors.info),
      ExamPhase.finished => (l10n.examFinished, AppColors.textSecondary),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: phase != ExamPhase.finished,
        shape: const Border(),
        title: Text(exam.name, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text.rich(
          TextSpan(children: [
            TextSpan(text: label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
            TextSpan(text: ' · ${dates.short(exam.startDate)} - ${dates.short(exam.endDate)}'),
          ]),
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (exam.schedule.isEmpty)
            Text(l10n.noExamSchedule, style: const TextStyle(color: AppColors.textSecondary))
          else
            for (final s in exam.schedule) _SittingRow(sitting: s, dates: dates),
          if (exam.resultPublished) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/report-card/$studentUserId/${exam.id}'),
              icon: const Icon(Icons.emoji_events_outlined),
              label: Text(l10n.viewReportCard),
            ),
          ],
        ],
      ),
    );
  }
}

class _SittingRow extends StatelessWidget {
  final ExamSitting sitting;
  final AppDates dates;
  const _SittingRow({required this.sitting, required this.dates});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = sitting.date;
    final details = [
      if (sitting.time.isNotEmpty) _time(context),
      if (sitting.venue.isNotEmpty) l10n.examRoom(sitting.venue),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              date == null ? l10n.dateNotSet : '${dates.weekdaysShort[date.weekday % 7]}, ${dates.short(date)}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sitting.subject, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (details.isNotEmpty) Text(details, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _time(BuildContext context) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(sitting.time.trim());
    if (m == null) return dates.digits(sitting.time);
    final hour = int.parse(m[1]!), minute = int.parse(m[2]!);
    if (hour > 23 || minute > 59) return dates.digits(sitting.time);
    return TimeOfDay(hour: hour, minute: minute).format(context);
  }
}
