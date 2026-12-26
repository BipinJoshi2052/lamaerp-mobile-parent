import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/app_dates.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/l10n.dart';
import '../../attendance/attendance_data.dart';
import '../../fees/fee_providers.dart';
import '../../homework/homework_data.dart';
import '../../results/results_data.dart';
import '../../results/results_screen.dart';
import '../application/home_providers.dart';
import '../data/guardian_student.dart';
import 'person_avatar.dart';

/// Home for a parent looking at every child: what needs doing, then a card for each.
class HomeAllChildren extends StatelessWidget {
  final List<GuardianStudent> children;
  const HomeAllChildren({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeedsAttention(children: children),
        SectionTitle(l10n.yourChildren, action: l10n.compare, onAction: () => context.push('/compare')),
        for (final child in children) Padding(padding: const EdgeInsets.only(bottom: 14), child: _ChildCard(child: child)),
      ],
    );
  }
}

/// Fees owed, homework that is late or due by tomorrow, and a child marked absent today. It only
/// says that all is well once every figure has arrived.
class NeedsAttention extends ConsumerWidget {
  final List<GuardianStudent> children;
  const NeedsAttention({super.key, required this.children});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final now = DateTime.now();
    final rows = <Widget>[];
    var loading = false, failed = false;

    // The figure, or null while noting why there isn't one.
    T? take<T>(AsyncValue<T> value) => value.when(
          data: (d) => d,
          loading: () {
            loading = true;
            return null;
          },
          error: (_, _) {
            failed = true;
            return null;
          },
        );

    for (final child in children) {
      void add(IconData icon, String text, String route) =>
          rows.add(_AttentionRow(child: child, showName: children.length > 1, icon: icon, text: text, route: route));

      final attendance = take(ref.watch(attendanceProvider(thisMonthOf(child.studentUserId, dates))));
      if (attendance?.statusOn(DateUtils.dateOnly(now)) == AttendanceStatus.absent) {
        add(Icons.event_busy_outlined, l10n.absentToday, '/attendance');
      }
      final toDo = take(ref.watch(homeworkListProvider(child.studentUserId)))?.where((h) => h.isToDo).toList() ?? const [];
      final overdue = toDo.where((h) => h.daysLeft(now) < 0).length;
      final soon = toDo.where((h) => h.daysLeft(now) == 0 || h.daysLeft(now) == 1).length;
      if (overdue > 0) add(Icons.edit_outlined, l10n.homeworkLate(dates.digits(overdue)), '/homework');
      if (soon > 0) add(Icons.edit_outlined, l10n.homeworkSoon(dates.digits(soon)), '/homework');

      final fees = take(ref.watch(studentFeesProvider(child.studentUserId)));
      if (fees != null && fees.totalDue > 0) {
        add(
          Icons.account_balance_wallet_outlined,
          l10n.feesDueAmount(dates.moneyShort(fees.totalDue, symbol: fees.currency)),
          '/fees',
        );
      }
    }

    if (rows.isEmpty && loading) return const LoadingBlock();
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.needsAttention, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 4),
          ...rows,
          if (rows.isEmpty && !failed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.success),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.nothingNeedsAttention)),
                ],
              ),
            ),
          if (failed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.someNotLoaded, style: const TextStyle(fontSize: 14, color: AppColors.danger)),
            ),
        ],
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  final GuardianStudent child;
  final bool showName;
  final IconData icon;
  final String text, route;
  const _AttentionRow({required this.child, required this.showName, required this.icon, required this.text, required this.route});

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              if (showName)
                ChildAvatar(child: child)
              else
                CircleAvatar(backgroundColor: AppColors.warningBg, child: Icon(icon, color: AppColors.warning, size: 21)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: const TextStyle(fontSize: 16, height: 1.25, fontWeight: FontWeight.w600)),
                    if (showName) Text(child.firstName, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      );
}

/// Four figures for one child. Tapping it shows only that child, on every page.
class _ChildCard extends ConsumerWidget {
  final GuardianStudent child;
  const _ChildCard({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(childColorsProvider(child.studentUserId));
    return SoftCard(
      onTap: () => selectChild(ref, child),
      child: Column(
        children: [
          Row(
            children: [
              ChildAvatar(child: child, radius: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(child.studentName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    if (child.classSection.isNotEmpty)
                      Text(child.classSection, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 14),
          ChildFigures(child: child, background: colors.tint, foreground: colors.text),
        ],
      ),
    );
  }
}

/// Attendance this month, the newest result, homework to do and fees due, two to a line.
class ChildFigures extends ConsumerWidget {
  final GuardianStudent child;
  final Color background, foreground;
  const ChildFigures({super.key, required this.child, required this.background, required this.foreground});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    // "..." while it loads, "-" when there is no figure or it couldn't be loaded.
    String figure<T>(AsyncValue<T> value, String? Function(T) text) =>
        value.when(data: (d) => text(d) ?? '-', loading: () => '...', error: (_, _) => '-');

    final latest = ref.watch(latestResultProvider(studentKey(child)));
    final result = latest.maybeWhen(data: (d) => d == null ? null : headlineFor(d.exam, d.card), orElse: () => null);
    final figures = [
      (
        l10n.attendance,
        figure(ref.watch(attendanceProvider(thisMonthOf(child.studentUserId, dates))), (a) {
          final rate = a.rate;
          return rate == null ? null : '${(rate * 100).round()}%';
        }),
      ),
      (result == null ? l10n.results : headlineLabel(l10n, result.kind), figure(latest, (_) => result?.value)),
      (
        l10n.homeworkToDo,
        figure(ref.watch(homeworkListProvider(child.studentUserId)), (h) => '${h.where((i) => i.isToDo).length}'),
      ),
      (
        l10n.feesDue,
        figure(
          ref.watch(studentFeesProvider(child.studentUserId)),
          (f) => dates.moneyShort(f.totalDue, symbol: f.currency),
        ),
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < figures.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _figure(dates, figures[i])),
                const SizedBox(width: 10),
                Expanded(child: _figure(dates, figures[i + 1])),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _figure(AppDates dates, (String, String) figure) => MergeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  dates.digits(figure.$2),
                  maxLines: 1,
                  style: TextStyle(fontSize: 21, height: 1.2, fontWeight: FontWeight.w600, color: foreground),
                ),
              ),
              Text(figure.$1, style: const TextStyle(fontSize: 14, height: 1.25)),
            ],
          ),
        ),
      );
}
