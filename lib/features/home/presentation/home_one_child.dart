import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/app_dates.dart';
import '../../../core/dates/clock.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/l10n.dart';
import '../../exams/exam_models.dart';
import '../../exams/exam_providers.dart';
import '../../homework/homework_data.dart';
import '../../timetable/timetable_data.dart';
import '../../timetable/timetable_screen.dart';
import '../application/home_providers.dart';
import '../data/guardian_student.dart';
import 'home_all_children.dart';
import 'quick_tile.dart';

/// Home for a student, or for a parent looking at one child.
class HomeOneChild extends ConsumerWidget {
  final GuardianStudent child;
  const HomeOneChild({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = ref.watch(childColorsProvider(child.studentUserId));
    final today = ref
        .watch(timetableProvider(child.studentUserId))
        .maybeWhen(data: (t) => t.on(todayIndex()), orElse: () => const <TimetableEntry>[]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Today(child: child),
        const SizedBox(height: 14),
        NeedsAttention(children: [child]),
        const SizedBox(height: 14),
        SoftCard(child: ChildFigures(child: child, background: colors.tint, foreground: colors.text)),
        SectionTitle(l10n.quickAccess),
        const _QuickAccess(),
        // The timetable page explains itself when there are no classes, or they can't be loaded.
        if (today.isNotEmpty) ...[
          SectionTitle(l10n.todaysClasses, action: l10n.seeAll, onAction: () => context.push('/timetable')),
          ClassList(entries: today),
        ],
      ],
    );
  }
}

/// The next class, the homework left and the next exam. A part with nothing to say is left out.
class _Today extends ConsumerWidget {
  final GuardianStudent child;
  const _Today({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final now = DateTime.now();
    final next = ref
        .watch(timetableProvider(child.studentUserId))
        .maybeWhen(data: (t) => t.nextClass(now), orElse: () => null);
    final toDo = ref
        .watch(homeworkListProvider(child.studentUserId))
        .maybeWhen(data: (h) => h.where((i) => i.isToDo).length, orElse: () => null);
    final exam = ref
        .watch(studentExamsProvider(child.studentUserId))
        .maybeWhen(data: (e) => e.where((x) => x.phaseOn(now) != ExamPhase.finished).firstOrNull, orElse: () => null);

    return HeroCard(
      children: [
        Text(
          next == null ? l10n.today : (next.isNow ? l10n.classNow : l10n.nextClass),
          style: const TextStyle(color: AppColors.onHeroLabel),
        ),
        const SizedBox(height: 2),
        Text(
          next?.entry.subjectName ?? l10n.noMoreClasses,
          style: TextStyle(fontSize: next == null ? 21 : 27, height: 1.2, fontWeight: FontWeight.w600),
        ),
        if (next != null)
          Text([
            '${formatClock(context, dates, next.entry.startTime ?? '')}'
                '${next.entry.endTime == null ? '' : ' - ${formatClock(context, dates, next.entry.endTime!)}'}',
            ?(next.entry.substituteTeacherName ?? next.entry.teacherName),
          ].join(', ')),
        if (toDo != null || exam != null) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 28,
            runSpacing: 10,
            children: [
              if (toDo != null)
                HeroFigure(label: l10n.homework, value: toDo == 0 ? l10n.allDone : l10n.countToDo(dates.digits(toDo))),
              if (exam != null)
                HeroFigure(
                  label: exam.phaseOn(now) == ExamPhase.ongoing ? l10n.examsGoingOn : l10n.nextExam,
                  value: '${exam.name}, ${dates.short(_nextDay(exam, now))}',
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// The next paper's day, or the exam's own dates when papers have none.
  static DateTime _nextDay(StudentExam exam, DateTime now) {
    final today = DateUtils.dateOnly(now);
    final days = [for (final s in exam.schedule) ?s.date].where((d) => !DateUtils.dateOnly(d).isBefore(today)).toList()..sort();
    if (days.isNotEmpty) return days.first;
    return exam.startDate.isBefore(today) ? exam.endDate : exam.startDate;
  }
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      (Icons.fact_check_outlined, AppColors.tileGreen, AppColors.success, l10n.attendance, '/attendance'),
      (Icons.edit_outlined, AppColors.tileRed, ChildColors.at(1).text, l10n.homework, '/homework'),
      (Icons.bar_chart_rounded, AppColors.tilePurple, ChildColors.at(2).text, l10n.results, '/results'),
      (Icons.assignment_outlined, AppColors.tileAmber, AppColors.warning, l10n.exams, '/exams'),
      (Icons.schedule_rounded, AppColors.tileBlue, AppColors.info, l10n.timetable, '/timetable'),
      (Icons.account_balance_wallet_outlined, AppColors.tileAmber, AppColors.warning, l10n.fees, '/fees'),
      (Icons.event_busy_outlined, AppColors.tileGray, AppColors.textSecondary, l10n.leave, '/leave'),
      (Icons.directions_bus_outlined, AppColors.tileGreen, AppColors.success, l10n.schoolBus, '/bus'),
    ];
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      child: Column(
        children: [
          for (var row = 0; row < tiles.length; row += 4) ...[
            if (row > 0) const SizedBox(height: 14),
            Row(
              children: [
                for (final (icon, bg, fg, label, route) in tiles.skip(row).take(4))
                  Expanded(child: QuickTile(icon: icon, bg: bg, fg: fg, label: label, onTap: () => context.push(route))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
