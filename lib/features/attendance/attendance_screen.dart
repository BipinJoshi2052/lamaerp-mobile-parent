import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/month_switcher.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/children_page.dart';
import '../home/presentation/person_avatar.dart';
import 'attendance_data.dart';

/// One child: a month with every day marked. All children: a line each, to compare.
class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  /// Any day in the month on screen.
  DateTime _anchor = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final month = dates.monthOf(_anchor);
    final all = ref.watch(isShowingAllProvider);

    return ChildrenPage(
      title: l10n.attendance,
      onRefresh: () => refreshAttendance(ref),
      top: MonthSwitcher(
        month: month,
        onChanged: (day) => setState(() => _anchor = day),
        // Nothing has been recorded in the future.
        canGoForward: month.last.isBefore(DateUtils.dateOnly(DateTime.now())),
      ),
      builder: (children) => [
        for (final child in children)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: all ? _ChildLine(child: child, month: month) : _ChildMonth(child: child, month: month),
          ),
      ],
    );
  }
}

class _ChildLine extends ConsumerWidget {
  final GuardianStudent child;
  final CalendarMonth month;
  const _ChildLine({required this.child, required this.month});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final period = (studentUserId: child.studentUserId, from: month.first, to: month.last);
    final colors = ref.watch(childColorsProvider(child.studentUserId));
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
                const SizedBox(height: 6),
                ref.watch(attendanceProvider(period)).when(
                      data: (data) {
                        final rate = data.rate;
                        if (rate == null) return Text(l10n.noAttendance, style: const TextStyle(color: AppColors.textSecondary));
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            StatBar(value: rate, color: colors.bar),
                            const SizedBox(height: 6),
                            Text(
                              [
                                l10n.presentOfDays(dates.digits(data.attended), dates.digits(data.total)),
                                if (data.absent > 0) l10n.absentCount(dates.digits(data.absent)),
                                if (data.lateDays > 0) l10n.lateCount(dates.digits(data.lateDays)),
                              ].join(', '),
                              style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                            ),
                          ],
                        );
                      },
                      loading: () => const LinearProgressIndicator(),
                      error: (e, st) => ErrorRetry(
                        title: l10n.loadAttendanceFailed,
                        error: e,
                        onRetry: () => refreshAttendance(ref),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

class _ChildMonth extends ConsumerWidget {
  final GuardianStudent child;
  final CalendarMonth month;
  const _ChildMonth({required this.child, required this.month});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final period = (studentUserId: child.studentUserId, from: month.first, to: month.last);
    return ref.watch(attendanceProvider(period)).when(
          data: (data) {
            final rate = data.rate;
            final withRemarks = data.records.where((r) => (r.remarks ?? '').trim().isNotEmpty).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
                  child: Column(
                    children: [
                      _MonthGrid(month: month, data: data, dates: dates),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          _Legend(AttendanceStatus.present, '${dates.digits(data.present)} ${l10n.present}'),
                          _Legend(AttendanceStatus.tardy, '${dates.digits(data.lateDays)} ${l10n.lateLabel}'),
                          _Legend(AttendanceStatus.absent, '${dates.digits(data.absent)} ${l10n.absent}'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SoftCard(
                  child: rate == null
                      ? Text(l10n.noAttendance, style: const TextStyle(color: AppColors.textSecondary))
                      : Row(
                          children: [
                            Text(
                              dates.digits('${(rate * 100).round()}%'),
                              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.presentOfDays(dates.digits(data.attended), dates.digits(data.total)),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                  if (data.lateDays > 0)
                                    Text(l10n.lateCounts, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
                if (withRemarks.isNotEmpty) ...[
                  SectionTitle(l10n.remarks),
                  for (final r in withRemarks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(dates.full(r.date), style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                            const SizedBox(height: 2),
                            Text(r.remarks!.trim()),
                          ],
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 18),
                ElevatedButton(onPressed: () => context.push('/leave'), child: Text(l10n.requestLeave)),
              ],
            );
          },
          loading: () => const LoadingBlock(),
          error: (e, st) => ErrorRetry(title: l10n.loadAttendanceFailed, error: e, onRetry: () => refreshAttendance(ref)),
        );
  }
}

/// Colour alone isn't enough for someone who can't tell red from green, so each has its own sign.
({Color background, Color foreground, IconData icon}) _look(AttendanceStatus status) => switch (status) {
      AttendanceStatus.present => (background: AppColors.successBg, foreground: AppColors.success, icon: Icons.check_rounded),
      AttendanceStatus.tardy => (background: AppColors.warningBg, foreground: AppColors.warning, icon: Icons.schedule_rounded),
      AttendanceStatus.absent => (background: AppColors.danger, foreground: Colors.white, icon: Icons.close_rounded),
    };

class _Legend extends StatelessWidget {
  final AttendanceStatus status;
  final String text;
  const _Legend(this.status, this.text);

  @override
  Widget build(BuildContext context) {
    final look = _look(status);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(color: look.background, borderRadius: BorderRadius.circular(6)),
          child: Icon(look.icon, size: 14, color: look.foreground),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final CalendarMonth month;
  final AttendanceSummary data;
  final AppDates dates;
  const _MonthGrid({required this.month, required this.data, required this.dates});

  @override
  Widget build(BuildContext context) {
    final leading = month.first.weekday % 7; // Sunday = 0
    final weeks = (leading + month.length + 6) ~/ 7;
    return Column(
      children: [
        Row(
          children: [
            for (final name in dates.weekdaysShort)
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var w = 0; w < weeks; w++)
          Row(children: [for (var i = 0; i < 7; i++) Expanded(child: _day(context, w * 7 + i - leading))]),
      ],
    );
  }

  Widget _day(BuildContext context, int index) {
    if (index < 0 || index >= month.length) return const SizedBox(height: 50);
    final l10n = context.l10n;
    final day = DateTime(month.first.year, month.first.month, month.first.day + index);
    final status = data.statusOn(day);
    final look = status == null ? null : _look(status);
    final isToday = day == DateUtils.dateOnly(DateTime.now());
    final label = switch (status) {
      AttendanceStatus.present => l10n.present,
      AttendanceStatus.tardy => l10n.lateLabel,
      AttendanceStatus.absent => l10n.absent,
      null => '',
    };
    return Semantics(
      label: '${dates.full(day)} $label',
      excludeSemantics: true,
      child: Container(
        height: 46,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: look?.background,
          borderRadius: BorderRadius.circular(12),
          border: isToday ? Border.all(color: AppColors.accent, width: 2) : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                dates.digits(month.isBs ? index + 1 : day.day),
                style: TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: look?.foreground ?? AppColors.textSecondary,
                ),
              ),
              if (look != null) Icon(look.icon, size: 13, color: look.foreground) else const SizedBox(height: 13),
            ],
          ),
        ),
      ),
    );
  }
}
