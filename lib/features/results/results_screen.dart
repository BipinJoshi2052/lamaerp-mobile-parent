import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../exams/exam_models.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/children_page.dart';
import '../home/presentation/person_avatar.dart';
import 'results_data.dart';

String headlineLabel(AppLocalizations l10n, HeadlineKind kind) => switch (kind) {
      HeadlineKind.gpa => l10n.gpaLabel,
      HeadlineKind.percent => l10n.percent,
      HeadlineKind.grade => l10n.gradeLabel,
    };

/// One child: the newest result in full, then older ones. All children: each one's newest result.
class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(isShowingAllProvider);
    return ChildrenPage(
      title: context.l10n.results,
      onRefresh: () => refreshResults(ref),
      builder: (children) => [
        for (final child in children)
          if (all)
            Padding(padding: const EdgeInsets.only(bottom: 14), child: _ChildLine(child: child))
          else
            _ChildResults(child: child),
      ],
    );
  }
}

class _ChildLine extends ConsumerWidget {
  final GuardianStudent child;
  const _ChildLine({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final latest = ref.watch(latestResultProvider(studentKey(child)));
    final data = latest.maybeWhen(data: (d) => d, orElse: () => null);
    final headline = data == null ? null : headlineFor(data.exam, data.card);
    return SoftCard(
      onTap: () => selectChild(ref, child),
      child: Row(
        children: [
          ChildAvatar(child: child, radius: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(child.studentName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                latest.when(
                  data: (d) => Text(
                    d?.exam.examName ?? l10n.noResults,
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  loading: () => const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
                  error: (e, st) => ErrorRetry(title: l10n.loadResultsFailed, error: e, onRetry: () => refreshResults(ref)),
                ),
              ],
            ),
          ),
          if (headline != null) ...[
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(dates.digits(headline.value), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                Text(headlineLabel(l10n, headline.kind), style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ],
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

/// Follows the same choice of figures as the newest report card. That card's grade is for its own
/// exam, so it can't stand for an older one.
Headline? _olderHeadline(ExamResult exam, ReportCard? newestCard) {
  final headline = headlineFor(exam, newestCard);
  return headline?.kind == HeadlineKind.grade ? null : headline;
}

class _ChildResults extends ConsumerWidget {
  final GuardianStudent child;
  const _ChildResults({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = ref.watch(childColorsProvider(child.studentUserId));
    return ref.watch(latestResultProvider(studentKey(child))).when(
          data: (latest) {
            if (latest == null) return EmptyNote(l10n.noResults);
            final card = latest.card;
            final older = ref
                .watch(resultsProvider(child.studentId))
                .maybeWhen(data: (r) => r.skip(1).toList(), orElse: () => const <ExamResult>[]);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResultHero(exam: latest.exam, card: card),
                if (card != null && card.subjects.isNotEmpty) ...[
                  SectionTitle(l10n.subjectMarks),
                  SoftCard(
                    child: Column(
                      children: [
                        for (final (i, s) in card.subjects.indexed) ...[
                          if (i > 0) const SizedBox(height: 16),
                          SubjectBar(result: s, color: colors.bar),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => context.push('/report-card/${child.studentUserId}/${latest.exam.examId}'),
                  child: Text(l10n.viewReportCard),
                ),
                if (older.isNotEmpty) ...[
                  SectionTitle(l10n.earlierExams),
                  for (final exam in older)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _OlderExam(exam: exam, headline: _olderHeadline(exam, card), studentUserId: child.studentUserId),
                    ),
                ],
              ],
            );
          },
          loading: () => const LoadingBlock(),
          error: (e, st) => ErrorRetry(title: l10n.loadResultsFailed, error: e, onRetry: () => refreshResults(ref)),
        );
  }
}

/// The main figures of one result, on the brand colour.
class ResultHero extends ConsumerWidget {
  final ExamResult exam;
  final ReportCard? card;
  const ResultHero({super.key, required this.exam, required this.card});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final headline = headlineFor(exam, card);
    final total = card?.totalStudents ?? 0;
    final figures = [
      if (headline?.kind == HeadlineKind.gpa && (card?.showPercent ?? true))
        (l10n.percent, dates.digits('${exam.percent.toStringAsFixed(1)}%')),
      if (exam.rank > 0)
        (l10n.rank, total > 0 ? l10n.rankOf(dates.digits(exam.rank), dates.digits(total)) : dates.digits(exam.rank)),
      if (card?.showResult ?? true) (l10n.resultLabel, exam.isFail ? l10n.resultFail : l10n.resultPass),
    ];
    return HeroCard(
      children: [
        Text(exam.examName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        Text(dates.full(exam.startDate), style: const TextStyle(fontSize: 14, color: AppColors.onHeroLabel)),
        if (headline != null) ...[
          const SizedBox(height: 14),
          Text(
            dates.digits(headline.value),
            style: const TextStyle(fontSize: 42, height: 1.1, fontWeight: FontWeight.w600),
          ),
          Text(headlineLabel(l10n, headline.kind), style: const TextStyle(color: AppColors.onHeroLabel)),
        ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 28,
          runSpacing: 10,
          children: [for (final (label, value) in figures) HeroFigure(label: label, value: value)],
        ),
      ],
    );
  }
}

/// A subject with its marks, and a bar for how much of the full marks that is.
class SubjectBar extends ConsumerWidget {
  final SubjectResult result;
  final Color color;
  const SubjectBar({super.key, required this.result, required this.color});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    String n(double v) => dates.digits(formatMarks(v));
    final grade = result.grade ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(result.subject, style: const TextStyle(fontWeight: FontWeight.w600))),
            const SizedBox(width: 10),
            Text(
              result.isAbsent
                  ? l10n.absent
                  : [l10n.marksOf(n(result.total), n(result.fullMarks)), if (grade.isNotEmpty) grade].join('  '),
              style: TextStyle(fontWeight: FontWeight.w600, color: result.isFail ? AppColors.danger : null),
            ),
          ],
        ),
        const SizedBox(height: 6),
        StatBar(
          value: result.fullMarks > 0 ? result.total / result.fullMarks : 0,
          color: result.isFail ? AppColors.danger : color,
        ),
      ],
    );
  }
}

class _OlderExam extends ConsumerWidget {
  final ExamResult exam;
  final Headline? headline;
  final String studentUserId;
  const _OlderExam({required this.exam, required this.headline, required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final headline = this.headline;
    return SoftCard(
      onTap: () => context.push('/report-card/$studentUserId/${exam.examId}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exam.examName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Text(dates.full(exam.startDate), style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (headline != null) ...[
            const SizedBox(width: 10),
            Text(
              headline.kind == HeadlineKind.gpa ? context.l10n.gpa(dates.digits(headline.value)) : dates.digits(headline.value),
              style: TextStyle(fontWeight: FontWeight.w600, color: exam.isFail ? AppColors.danger : AppColors.primary),
            ),
          ],
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
