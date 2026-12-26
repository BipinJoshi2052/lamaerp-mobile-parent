import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import '../home/presentation/children_page.dart';

/// Everything about a child's studies in one place, for the chosen child or all of them.
class AcademicsTab extends ConsumerWidget {
  const AcademicsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canCompare = ref.watch(myChildrenProvider).maybeWhen(data: (c) => c.length > 1, orElse: () => false);
    return ChildrenPage(
      title: l10n.academics,
      onRefresh: () => ref.invalidate(myChildrenProvider),
      builder: (_) => [
        _Row(
          icon: Icons.fact_check_outlined, bg: AppColors.tileGreen, fg: AppColors.success,
          title: l10n.attendance, body: l10n.academicsAttendance, route: '/attendance',
        ),
        _Row(
          icon: Icons.edit_outlined, bg: AppColors.tileRed, fg: ChildColors.at(1).text,
          title: l10n.homework, body: l10n.academicsHomework, route: '/homework',
        ),
        _Row(
          icon: Icons.bar_chart_rounded, bg: AppColors.tilePurple, fg: ChildColors.at(2).text,
          title: l10n.results, body: l10n.academicsResults, route: '/results',
        ),
        _Row(
          icon: Icons.assignment_outlined, bg: AppColors.tileAmber, fg: AppColors.warning,
          title: l10n.exams, body: l10n.academicsExams, route: '/exams',
        ),
        _Row(
          icon: Icons.schedule_rounded, bg: AppColors.tileBlue, fg: AppColors.info,
          title: l10n.timetable, body: l10n.academicsTimetable, route: '/timetable',
        ),
        _Row(
          icon: Icons.event_busy_outlined, bg: AppColors.tileGray, fg: AppColors.textSecondary,
          title: l10n.leave, body: l10n.academicsLeave, route: '/leave',
        ),
        _Row(
          icon: Icons.directions_bus_outlined, bg: AppColors.tileGreen, fg: AppColors.success,
          title: l10n.schoolBus, body: l10n.schoolBusBody, route: '/bus',
        ),
        if (canCompare)
          _Row(
            icon: Icons.groups_rounded, bg: AppColors.primaryTint, fg: AppColors.primary,
            title: l10n.compareChildren, body: l10n.compareChildrenBody, route: '/compare',
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final Color bg, fg;
  final String title, body, route;
  const _Row({required this.icon, required this.bg, required this.fg, required this.title, required this.body, required this.route});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SoftCard(
        onTap: () => context.push(route),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: fg),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  Text(body, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
