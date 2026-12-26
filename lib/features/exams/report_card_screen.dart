import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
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
    return PageFrame(
      title: l10n.reportCard,
      onRefresh: () async => ref.invalidate(provider),
      children: [
        ref.watch(provider).when(
              data: (card) => card == null ? EmptyNote(l10n.reportCardUnavailable) : _Card(card: card),
              loading: () => const LoadingBlock(),
              error: (e, st) => ErrorRetry(title: l10n.loadReportCardFailed, error: e, onRetry: () => ref.invalidate(provider)),
            ),
      ],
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(card.examName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          [card.studentName, '${card.className} ${card.sectionName}'.trim()].where((s) => s.isNotEmpty).join(', '),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        if (card.summary != null) _Summary(card: card, summary: card.summary!),
        if (present != null && card.workingDays > 0) ...[
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.fact_check_outlined, color: AppColors.success),
              title: Text(l10n.attendance, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: Text(l10n.presentOfDays(dates.digits(present), dates.digits(card.workingDays))),
            ),
          ),
        ],
        if (card.weightedParts.isNotEmpty) ...[
          SectionTitle(l10n.howFinalIsMade),
          Card(
            child: Column(
              children: [
                for (final p in card.weightedParts)
                  ListTile(
                    title: Text(p.name ?? l10n.thisExam, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(l10n.weight(dates.digits('${formatMarks(p.weight)}%'))),
                    trailing: Text(dates.digits('${formatMarks(p.percent)}%'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  ),
              ],
            ),
          ),
        ],
        if (card.subjects.isNotEmpty) ...[
          SectionTitle(l10n.subjectMarks),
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
          SectionTitle(s.subject),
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
                        child: Text(area.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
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
                                style: const TextStyle(fontWeight: FontWeight.w600),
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

class _Summary extends ConsumerWidget {
  final ReportCard card;
  final ResultSummary summary;
  const _Summary({required this.card, required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final figures = [
      if (card.showResult) (l10n.resultLabel, summary.isFail ? l10n.resultFail : l10n.resultPass),
      if (card.showPercent) (l10n.percent, dates.digits('${summary.percent.toStringAsFixed(1)}%')),
      if (card.showGpa) (l10n.gpaLabel, dates.digits(summary.gpa.toStringAsFixed(2))),
      if (card.showGrade && card.overallGrade != null) (l10n.gradeLabel, card.overallGrade!),
      if (card.showDivision && summary.division.isNotEmpty) (l10n.divisionLabel, summary.division),
      if (summary.rank > 0)
        (
          l10n.rank,
          card.totalStudents > 0
              ? l10n.rankOf(dates.digits(summary.rank), dates.digits(card.totalStudents))
              : dates.digits(summary.rank),
        ),
    ];

    if (figures.isEmpty) return const SizedBox.shrink();
    return HeroCard(
      children: [
        Wrap(
          spacing: 32,
          runSpacing: 14,
          children: [for (final (label, value) in figures) HeroFigure(label: label, value: value)],
        ),
      ],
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
    ].join(', ');

    return ListTile(
      title: Text(result.subject, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: details.isEmpty ? null : Text(details, style: const TextStyle(fontSize: 14)),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            result.isAbsent ? l10n.absent : '${n(result.total)} / ${n(result.fullMarks)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: result.isFail ? AppColors.danger : null,
            ),
          ),
          if (!result.isAbsent && (result.grade ?? '').isNotEmpty)
            Text(result.grade!, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
