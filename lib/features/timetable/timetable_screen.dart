import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/dates/clock.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import '../home/presentation/children_page.dart';
import 'timetable_data.dart';

/// One day's classes at a time, starting on today.
class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key});

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  int _day = todayIndex();

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(isShowingAllProvider);
    final dates = ref.watch(appDatesProvider);
    final l10n = context.l10n;
    return ChildrenPage(
      title: l10n.timetable,
      onRefresh: () => ref.invalidate(timetableProvider),
      top: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == _day,
                label: weekdayName(l10n, i),
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Material(
                    color: i == _day ? AppColors.primary : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: i == todayIndex() ? const BorderSide(color: AppColors.accent, width: 2) : BorderSide.none,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _day = i),
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            dates.weekdaysShort[i],
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: i == _day ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      builder: (children) => [
        for (final child in children) ...[
          if (all) ChildHeading(child: child),
          ref.watch(timetableProvider(child.studentUserId)).when(
                data: (timetable) {
                  final classes = timetable.on(_day);
                  if (timetable.entries.isEmpty) return EmptyNote(l10n.noTimetable);
                  if (classes.isEmpty) return EmptyNote(l10n.noClassesOn(weekdayName(l10n, _day)));
                  return ClassList(entries: classes);
                },
                loading: () => const LoadingBlock(),
                error: (e, st) => ErrorRetry(
                  title: l10n.loadTimetableFailed,
                  error: e,
                  onRetry: () => ref.invalidate(timetableProvider(child.studentUserId)),
                ),
              ),
        ],
      ],
    );
  }
}

/// A day's classes and breaks, each class in a colour of its own.
class ClassList extends ConsumerWidget {
  final List<TimetableEntry> entries;
  const ClassList({super.key, required this.entries});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    // The same subject keeps its colour when it comes twice in a day.
    final subjects = {for (final e in entries) if (!e.isBreak) e.subjectName ?? ''}.toList();
    String time(String? t) => t == null ? '' : formatClock(context, dates, t);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in entries)
          if (e.isBreak)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 12),
              child: Text(
                e.startTime == null ? l10n.breakLabel : l10n.breakTime(time(e.startTime), time(e.endTime)),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            )
          else
            Padding(padding: const EdgeInsets.only(bottom: 10), child: _row(l10n, e, subjects, time)),
      ],
    );
  }

  Widget _row(AppLocalizations l10n, TimetableEntry e, List<String> subjects, String Function(String?) time) {
    final colors = ChildColors.at(subjects.indexOf(e.subjectName ?? ''));
    final substitute = e.substituteTeacherName;
    final teacher = substitute != null ? l10n.substitute(substitute) : (e.teacherName ?? '');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: colors.tint, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          SizedBox(
            width: 74,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(time(e.startTime), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.text)),
                  if (e.endTime != null) Text(time(e.endTime), style: TextStyle(fontSize: 13, color: colors.text)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.subjectName ?? '-', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                if (teacher.isNotEmpty) Text(teacher, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
