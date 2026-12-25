import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../l10n/l10n.dart';
import 'exam_models.dart';
import 'exam_providers.dart';

/// The full result of one exam. For reading on a phone: the school's own printed layout, with its
/// signatures and seal, stays in the portal.
class ReportCardScreen extends ConsumerWidget {
  final String studentUserId, examId;
  const ReportCardScreen({super.key, required this.studentUserId, required this.examId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = reportCardProvider((studentUserId: studentUserId, examId: examId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportCard)),
      body: ref.watch(provider).when(
            data: (card) => card == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.reportCardUnavailable,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
                      ),
                    ),
                  )
                : RefreshIndicator(onRefresh: () async => ref.invalidate(provider), child: _Card(card: card)),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => ErrorRetry(title: l10n.loadReportCardFailed, error: e, onRetry: () => ref.invalidate(provider)),
          ),
    );
  }
}

class _Card extends ConsumerWidget {
  final ReportCard card;
  const _Card({required this.card});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final present = card.presentDays;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Text(card.examName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(
          [card.studentName, '${card.className} ${card.sectionName}'.trim()].where((s) => s.isNotEmpty).join(' · '),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        if (card.summary != null) _Summary(card: card, summary: card.summary!),
        if (present != null && card.workingDays > 0) ...[
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.fact_check_outlined, color: AppColors.success),
              title: Text(l10n.attendance, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: Text(l10n.presentOfDays(dates.digits(present), dates.digits(card.workingDays))),
            ),
          ),
        ],
        if (card.weightedParts.isNotEmpty) ...[
          _Heading(l10n.howFinalIsMade),
          Card(
            child: Column(
              children: [
                for (final p in card.weightedParts)
                  ListTile(
                    title: Text(p.name ?? l10n.thisExam, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(l10n.weight(dates.digits('${formatMarks(p.weight)}%'))),
                    trailing: Text(dates.digits('${formatMarks(p.percent)}%'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
              ],
            ),
          ),
        ],
        if (card.subjects.isNotEmpty) ...[
          _Heading(l10n.subjectMarks),
          Card(
            child: Column(
              children: [
                for (final (i, s) in card.subjects.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  _SubjectRow(result: s, dates: dates),
                ],
              ],
            ),
          ),
        ],
        for (final s in card.skills) ...[
          _Heading(s.subject),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final area in s.areas) ...[
                    if (area.name.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 4),
                        child: Text(area.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                    for (final skill in area.skills)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Text(skill.name)),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                dates.digits(skill.value),
                                textAlign: TextAlign.end,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      );
}

class _Summary extends ConsumerWidget {
  final ReportCard card;
  final ResultSummary summary;
  const _Summary({required this.card, required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final figures = <(String, String, Color?)>[
      if (card.showResult)
        (
          l10n.resultLabel,
          summary.isFail ? l10n.resultFail : l10n.resultPass,
          summary.isFail ? AppColors.danger : AppColors.success,
        ),
      if (card.showPercent) (l10n.percent, dates.digits('${summary.percent.toStringAsFixed(1)}%'), null),
      if (card.showGpa) (l10n.gpaLabel, dates.digits(summary.gpa.toStringAsFixed(2)), null),
      if (card.showGrade && card.overallGrade != null) (l10n.gradeLabel, card.overallGrade!, null),
      if (card.showDivision && summary.division.isNotEmpty) (l10n.divisionLabel, summary.division, null),
      if (summary.rank > 0)
        (
          l10n.rank,
          card.totalStudents > 0
              ? l10n.rankOf(dates.digits(summary.rank), dates.digits(card.totalStudents))
              : dates.digits(summary.rank),
          null,
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, box) => Wrap(
            runSpacing: 16,
            children: [
              for (final (label, value, color) in figures)
                SizedBox(
                  width: box.maxWidth / 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  final SubjectResult result;
  final AppDates dates;
  const _SubjectRow({required this.result, required this.dates});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String n(double v) => dates.digits(formatMarks(v));
    final theory = result.theory, practical = result.practical;
    final details = [
      // Theory on its own is just the total again, so only split it out next to a practical.
      if (!result.isAbsent && practical != null) ...[
        if (theory != null) l10n.theoryMarks(n(theory)),
        l10n.practicalMarks(n(practical)),
      ],
      if (result.passMarks > 0) l10n.passMarks(n(result.passMarks)),
    ].join(' · ');

    return ListTile(
      title: Text(result.subject, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: details.isEmpty ? null : Text(details, style: const TextStyle(fontSize: 12)),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            result.isAbsent ? l10n.absent : '${n(result.total)} / ${n(result.fullMarks)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: result.isFail ? AppColors.danger : null,
            ),
          ),
          if (!result.isAbsent && (result.grade ?? '').isNotEmpty)
            Text(result.grade!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
