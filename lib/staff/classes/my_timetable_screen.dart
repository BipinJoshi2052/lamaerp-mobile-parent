import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/dates/clock.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../features/timetable/day_picker.dart';
import '../../features/timetable/timetable_data.dart';
import '../../l10n/l10n.dart';
import '../data/class_list.dart';
import '../data/class_room.dart';
import '../data/teacher_timetable.dart';
import '../staff_widgets.dart';

/// The teacher's own periods for one day of the coming week.
class MyTimetableScreen extends ConsumerStatefulWidget {
  const MyTimetableScreen({super.key});

  @override
  ConsumerState<MyTimetableScreen> createState() => _MyTimetableScreenState();
}

class _MyTimetableScreenState extends ConsumerState<MyTimetableScreen> {
  int _day = todayIndex();

  /// The next time that day comes, today included, so that a period another teacher takes shows as such.
  DateTime get _date {
    final now = today();
    return DateTime(now.year, now.month, now.day + (_day - todayIndex()) % 7);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    return PageFrame(
      title: l10n.myTimetable,
      subtitle: '${weekdayName(l10n, _day)}, ${dates.full(_date)}',
      top: DayPicker(day: _day, onChanged: (day) => setState(() => _day = day)),
      onRefresh: () async => ref.invalidate(teacherTimetableProvider),
      children: [
        const OfflineNote(),
        ref.watch(teacherTimetableProvider).when(
              skipLoadingOnReload: true,
              data: (loaded) {
                final periods = loaded.data.on(_date);
                if (loaded.data.isEmpty) return EmptyNote(l10n.noTeacherTimetable);
                if (periods.isEmpty) return EmptyNote(l10n.noClassesOn(weekdayName(l10n, _day)));
                return Column(children: [for (final p in periods) _row(l10n, dates, p)]);
              },
              loading: () => const LoadingBlock(),
              error: (e, _) => ErrorRetry(
                title: l10n.loadTimetableFailed,
                error: e,
                onRetry: () => ref.invalidate(teacherTimetableProvider),
              ),
            ),
      ],
    );
  }

  Widget _row(AppLocalizations l10n, AppDates dates, PeriodOnDay p) {
    final period = p.period;
    final colors = roomColors(ref, period.room);
    final isMine = ref.watch(roomProvider(period.room)) != null;
    String time(String? t) => t == null ? '' : formatClock(context, dates, t);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: p.takenBy == null ? colors.tint : AppColors.tileGray,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isMine ? () => context.push('/class/${period.room}') : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                        Text(time(period.startTime), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.text)),
                        if (period.endTime != null) Text(time(period.endTime), style: TextStyle(fontSize: 13, color: colors.text)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(period.roomName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      if (period.subjectName != null)
                        Text(period.subjectName!, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                      if (p.takenBy != null || p.isExtra)
                        Text(
                          p.isExtra ? l10n.extraClass : l10n.takenBy(p.takenBy!),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.warning),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
