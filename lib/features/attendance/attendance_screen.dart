import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/error_retry.dart';
import '../home/application/home_providers.dart';

class AttendanceDay {
  final DateTime date;
  final int status; // 0 Absent, 1 Present, 2 Late
  final String? remarks;
  AttendanceDay({required this.date, required this.status, required this.remarks});
  factory AttendanceDay.fromJson(Map json) => AttendanceDay(
        date: DateTime.parse(json['date'] as String),
        status: json['status'] as int,
        remarks: json['remarks'] as String?,
      );
}

class MonthlyAttendance {
  final List<AttendanceDay> records;
  final int presentDays, absentDays, lateDays, totalDays;
  final double presentPercentage;
  MonthlyAttendance({
    required this.records,
    required this.presentDays,
    required this.absentDays,
    required this.lateDays,
    required this.totalDays,
    required this.presentPercentage,
  });
  factory MonthlyAttendance.fromJson(Map json) => MonthlyAttendance(
        records: (json['records'] as List).map((e) => AttendanceDay.fromJson(e as Map)).toList(),
        presentDays: json['presentDays'] as int? ?? 0,
        absentDays: json['absentDays'] as int? ?? 0,
        lateDays: json['lateDays'] as int? ?? 0,
        totalDays: json['totalDays'] as int? ?? 0,
        presentPercentage: (json['presentPercentage'] as num?)?.toDouble() ?? 0,
      );
}

final _monthProvider = StateProvider<DateTime>((ref) => DateTime(DateTime.now().year, DateTime.now().month));

final _attendanceProvider = FutureProvider.autoDispose.family<MonthlyAttendance, ({String studentUserId, DateTime month})>((ref, args) async {
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    ref.watch(isStudentProvider) ? '/api/attendance/me' : '/api/attendance/student/${args.studentUserId}',
    query: {'year': args.month.year, 'month': args.month.month},
    fromData: (d) => MonthlyAttendance.fromJson(d as Map),
  );
  return result.dataOrThrow;
});

class AttendanceScreen extends ConsumerWidget {
  final String studentUserId;
  const AttendanceScreen({super.key, required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(_monthProvider);

    if (studentUserId == allChildrenRouteSegment) {
      final childrenAsync = ref.watch(myChildrenProvider);
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.attendance)),
        body: childrenAsync.when(
          data: (children) {
            if (children.isEmpty) {
              return Center(child: Text(context.l10n.noChildrenLinked, style: const TextStyle(color: AppColors.textSecondary)));
            }
            return RefreshIndicator(
              onRefresh: () async {
                for (final c in children) {
                  ref.invalidate(_attendanceProvider((studentUserId: c.studentUserId, month: month)));
                }
              },
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _MonthSelector(month: month),
                  const SizedBox(height: 20),
                  for (final c in children) ...[
                    Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 10),
                    _ChildAttendanceBody(studentUserId: c.studentUserId, month: month),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => ErrorRetry(title: context.l10n.loadChildrenFailed, error: e, onRetry: () => ref.invalidate(myChildrenProvider)),
        ),
      );
    }

    final async = ref.watch(_attendanceProvider((studentUserId: studentUserId, month: month)));

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.attendance)),
      body: async.when(
        data: (data) {
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_attendanceProvider((studentUserId: studentUserId, month: month))),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _MonthSelector(month: month),
                const SizedBox(height: 20),
                _AttendanceContent(data: data),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => ErrorRetry(
          title: context.l10n.loadAttendanceFailed,
          error: e,
          onRetry: () => ref.invalidate(_attendanceProvider((studentUserId: studentUserId, month: month))),
        ),
      ),
    );
  }
}

/// One child's attendance for the shared month selected in "All children" mode — no month
/// selector of its own, no RefreshIndicator of its own (the parent list handles both).
class _ChildAttendanceBody extends ConsumerWidget {
  final String studentUserId;
  final DateTime month;
  const _ChildAttendanceBody({required this.studentUserId, required this.month});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_attendanceProvider((studentUserId: studentUserId, month: month)));
    return async.when(
      data: (data) => _AttendanceContent(data: data),
      loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: CircularProgressIndicator())),
      error: (e, st) => ErrorRetry(
        title: context.l10n.loadAttendanceFailed,
        error: e,
        onRetry: () => ref.invalidate(_attendanceProvider((studentUserId: studentUserId, month: month))),
      ),
    );
  }
}

class _MonthSelector extends ConsumerWidget {
  final DateTime month;
  const _MonthSelector({required this.month});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final bsMonths = dates.bsMonthsIn(month);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(onPressed: () => ref.read(_monthProvider.notifier).state = DateTime(month.year, month.month - 1),
            icon: const Icon(Icons.chevron_left)),
        Column(
          children: [
            Text(dates.adMonth(month), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            if (bsMonths != null) Text(bsMonths, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
        IconButton(onPressed: () => ref.read(_monthProvider.notifier).state = DateTime(month.year, month.month + 1),
            icon: const Icon(Icons.chevron_right)),
      ],
    );
  }
}

class _AttendanceContent extends ConsumerWidget {
  final MonthlyAttendance data;
  const _AttendanceContent({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final l10n = context.l10n;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                color: AppColors.successBg, fg: AppColors.success,
                title: l10n.present, value: dates.digits('${data.presentPercentage.toStringAsFixed(0)}%'),
                subtitle: l10n.presentOfDays(dates.digits(data.presentDays), dates.digits(data.totalDays)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                color: AppColors.dangerBg, fg: AppColors.danger,
                title: l10n.absent, value: dates.digits(data.absentDays),
                subtitle: l10n.lateCount(dates.digits(data.lateDays)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (data.records.isEmpty)
          Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.noAttendance, style: const TextStyle(color: AppColors.textSecondary))))
        else
          Card(
            child: Column(
              children: data.records.map((r) {
                final (label, color, icon) = switch (r.status) {
                  1 => (l10n.present, AppColors.success, Icons.check_circle),
                  2 => (l10n.lateLabel, AppColors.warning, Icons.schedule),
                  _ => (l10n.absent, AppColors.danger, Icons.cancel),
                };
                return ListTile(
                  leading: Icon(icon, color: color),
                  title: Text(dates.full(r.date)),
                  subtitle: r.remarks != null && r.remarks!.isNotEmpty ? Text(r.remarks!) : null,
                  trailing: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final Color color, fg;
  final String title, value, subtitle;
  const _StatCard({required this.color, required this.fg, required this.title, required this.value, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: fg, fontWeight: FontWeight.w900, fontSize: 24)),
          Text(subtitle, style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 11)),
        ],
      ),
    );
  }
}
