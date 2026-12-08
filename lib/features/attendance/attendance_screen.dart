import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';

class AttendanceDay {
  final DateTime date;
  final int status; // 0 Absent, 1 Present, 2 Late
  final String? remarks;
  AttendanceDay({required this.date, required this.status, required this.remarks});
  factory AttendanceDay.fromJson(Map json) => AttendanceDay(
        date: DateTime.parse(json['Date'] as String),
        status: json['Status'] as int,
        remarks: json['Remarks'] as String?,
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
        records: (json['Records'] as List).map((e) => AttendanceDay.fromJson(e as Map)).toList(),
        presentDays: json['PresentDays'] as int? ?? 0,
        absentDays: json['AbsentDays'] as int? ?? 0,
        lateDays: json['LateDays'] as int? ?? 0,
        totalDays: json['TotalDays'] as int? ?? 0,
        presentPercentage: (json['PresentPercentage'] as num?)?.toDouble() ?? 0,
      );
}

final _monthProvider = StateProvider<DateTime>((ref) => DateTime(DateTime.now().year, DateTime.now().month));

final _attendanceProvider = FutureProvider.autoDispose.family<MonthlyAttendance?, ({String studentUserId, DateTime month})>((ref, args) async {
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    '/api/attendance/student/${args.studentUserId}',
    query: {'year': args.month.year, 'month': args.month.month},
    fromData: (d) => MonthlyAttendance.fromJson(d as Map),
  );
  return result.data;
});

class AttendanceScreen extends ConsumerWidget {
  final String studentUserId;
  const AttendanceScreen({super.key, required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(_monthProvider);
    final async = ref.watch(_attendanceProvider((studentUserId: studentUserId, month: month)));

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: async.when(
        data: (data) {
          if (data == null) return const Center(child: Text('Could not load attendance.'));
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_attendanceProvider((studentUserId: studentUserId, month: month))),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        color: AppColors.successBg, fg: AppColors.success,
                        title: 'Present', value: '${data.presentPercentage.toStringAsFixed(0)}%',
                        subtitle: '${data.presentDays} of ${data.totalDays} days',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        color: AppColors.dangerBg, fg: AppColors.danger,
                        title: 'Absent', value: '${data.absentDays}',
                        subtitle: '${data.lateDays} late',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(onPressed: () => ref.read(_monthProvider.notifier).state = DateTime(month.year, month.month - 1),
                        icon: const Icon(Icons.chevron_left)),
                    Text(DateFormat.yMMMM().format(month), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    IconButton(onPressed: () => ref.read(_monthProvider.notifier).state = DateTime(month.year, month.month + 1),
                        icon: const Icon(Icons.chevron_right)),
                  ],
                ),
                const SizedBox(height: 8),
                if (data.records.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No attendance recorded this month.', style: TextStyle(color: AppColors.textSecondary))))
                else
                  Card(
                    child: Column(
                      children: data.records.map((r) {
                        final (label, color, icon) = switch (r.status) {
                          1 => ('Present', AppColors.success, Icons.check_circle),
                          2 => ('Late', AppColors.warning, Icons.schedule),
                          _ => ('Absent', AppColors.danger, Icons.cancel),
                        };
                        return ListTile(
                          leading: Icon(icon, color: color),
                          title: Text(DateFormat.yMMMd().format(r.date)),
                          subtitle: r.remarks != null && r.remarks!.isNotEmpty ? Text(r.remarks!) : null,
                          trailing: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => const Center(child: Text('Could not load attendance.', style: TextStyle(color: AppColors.danger))),
      ),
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
