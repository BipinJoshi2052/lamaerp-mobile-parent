import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../attendance/attendance_data.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/person_avatar.dart';
import '../homework/homework_data.dart';
import '../results/results_data.dart';

/// Every child side by side. Built only from figures the other pages already show.
class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    return PageFrame(
      title: l10n.compareChildren,
      onRefresh: () async {
        refreshAttendance(ref);
        refreshResults(ref);
        ref.invalidate(homeworkListProvider);
      },
      children: ref.watch(myChildrenProvider).when(
            data: (children) => [
              _Block(title: l10n.attendance, note: dates.monthOf(DateTime.now()).title, rows: [
                for (final c in children) _attendance(ref, l10n, dates, c),
              ]),
              _Block(title: l10n.results, note: l10n.compareResultsNote, rows: [
                for (final c in children) _results(ref, l10n, dates, c),
              ]),
              _Block(title: l10n.homework, note: l10n.compareHomeworkNote, rows: [
                for (final c in children) _homework(ref, l10n, dates, c),
              ]),
            ],
            loading: () => const [LoadingBlock()],
            error: (e, st) => [
              ErrorRetry(title: l10n.loadChildrenFailed, error: e, onRetry: () => ref.invalidate(myChildrenProvider)),
            ],
          ),
    );
  }

  Widget _attendance(WidgetRef ref, AppLocalizations l10n, AppDates dates, GuardianStudent c) {
    return ref.watch(attendanceProvider(thisMonthOf(c.studentUserId, dates))).when(
          data: (d) {
            final rate = d.rate;
            return _Bar(
              child: c,
              value: rate == null ? null : dates.digits('${(rate * 100).round()}%'),
              fraction: rate,
              detail: rate == null ? l10n.noAttendance : l10n.presentOfDays(dates.digits(d.attended), dates.digits(d.total)),
            );
          },
          loading: () => _Bar.loading(c),
          error: (e, st) => _Bar(child: c, detail: l10n.loadAttendanceFailed),
        );
  }

  Widget _results(WidgetRef ref, AppLocalizations l10n, AppDates dates, GuardianStudent c) {
    return ref.watch(latestResultProvider(studentKey(c))).when(
          data: (d) {
            final headline = d == null ? null : headlineFor(d.exam, d.card);
            return _Bar(
              child: c,
              value: headline == null
                  ? null
                  : headline.kind == HeadlineKind.gpa
                      ? l10n.gpa(dates.digits(headline.value))
                      : dates.digits(headline.value),
              fraction: headline?.fraction,
              detail: d?.exam.examName ?? l10n.noResults,
            );
          },
          loading: () => _Bar.loading(c),
          error: (e, st) => _Bar(child: c, detail: l10n.loadResultsFailed),
        );
  }

  Widget _homework(WidgetRef ref, AppLocalizations l10n, AppDates dates, GuardianStudent c) {
    return ref.watch(homeworkListProvider(c.studentUserId)).when(
          data: (items) {
            final done = items.where((i) => !i.isToDo).length;
            return _Bar(
              child: c,
              value: items.isEmpty ? null : l10n.marksOf(dates.digits(done), dates.digits(items.length)),
              fraction: items.isEmpty ? null : done / items.length,
              detail: items.isEmpty ? l10n.noHomeworkGiven : null,
            );
          },
          loading: () => _Bar.loading(c),
          error: (e, st) => _Bar(child: c, detail: l10n.loadHomeworkFailed),
        );
  }
}

class _Block extends StatelessWidget {
  final String title, note;
  final List<Widget> rows;
  const _Block({required this.title, required this.note, required this.rows});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
              Text(note, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              for (final row in rows) Padding(padding: const EdgeInsets.only(top: 16), child: row),
            ],
          ),
        ),
      );
}

class _Bar extends ConsumerWidget {
  final GuardianStudent child;
  final String? value, detail;
  final double? fraction;
  final bool isLoading;
  const _Bar({required this.child, this.value, this.fraction, this.detail}) : isLoading = false;
  const _Bar.loading(this.child) : value = null, fraction = null, detail = null, isLoading = true;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(childColorsProvider(child.studentUserId));
    final value = this.value, detail = this.detail, fraction = this.fraction;
    return Row(
      children: [
        ChildAvatar(child: child),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(child.firstName, style: const TextStyle(fontWeight: FontWeight.w600))),
                  if (value != null) Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
              if (isLoading) const Padding(padding: EdgeInsets.only(top: 6), child: LinearProgressIndicator()),
              if (fraction != null)
                Padding(padding: const EdgeInsets.only(top: 6), child: StatBar(value: fraction, color: colors.bar, height: 12)),
              if (detail != null)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(detail, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
