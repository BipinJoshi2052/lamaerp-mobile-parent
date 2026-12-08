import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/application/auth_controller.dart';
import '../application/home_providers.dart';
import '../data/guardian_student.dart';
import '../../placeholder/coming_soon_screen.dart';
import 'quick_tile.dart';
import 'switch_child_sheet.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final childrenAsync = ref.watch(myChildrenProvider);
    final selected = ref.watch(selectedChildProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(myChildrenProvider);
        await ref.read(myChildrenProvider.future);
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: AppColors.navyGradient),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Namaste, ${user?.name.split(' ').first ?? ''}',
                                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(user?.tenantIdentifier ?? '', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.push('/coming-soon/${Uri.encodeComponent('Notifications')}'),
                          icon: const Icon(Icons.notifications_none, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    childrenAsync.when(
                      data: (children) {
                        if (children.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)),
                            child: const Text(
                              "No children linked to your account yet. Ask your school's admin office to link you as a guardian.",
                              style: TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          );
                        }
                        final current = selected ?? children.first;
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => showSwitchChildSheet(context, ref),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.accent,
                                  child: Text(_initials(current.studentName), style: const TextStyle(color: AppColors.navyDeep, fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(current.studentName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                                      if (current.classSection.isNotEmpty)
                                        Text(current.classSection, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                                    ],
                                  ),
                                ),
                                if (children.length > 1) const Icon(Icons.unfold_more, color: Colors.white70),
                              ],
                            ),
                          ),
                        );
                      },
                      loading: () => const SizedBox(height: 62, child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.white)))),
                      error: (e, st) => const Text("Couldn't load your children. Pull to refresh.", style: TextStyle(color: Colors.white70)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                childrenAsync.maybeWhen(
                  data: (children) {
                    final current = selected ?? (children.isNotEmpty ? children.first : null);
                    return _QuickTilesGrid(student: current);
                  },
                  orElse: () => const SizedBox.shrink(),
                ),
                const SizedBox(height: 24),
                const Text('Latest', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                const Card(
                  child: Padding(padding: EdgeInsets.all(20), child: ComingSoonBody(
                    title: 'Notices and events',
                    subtitle: "School notices, events and photo albums aren't wired up yet.",
                    icon: Icons.campaign_outlined,
                  )),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }
}

class _QuickTilesGrid extends StatelessWidget {
  final GuardianStudent? student;
  const _QuickTilesGrid({required this.student});

  @override
  Widget build(BuildContext context) {
    final id = student?.studentUserId;
    final examId = student?.studentId;

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      children: [
        QuickTile(
          icon: Icons.fact_check_outlined, bg: AppColors.tileGreen, fg: AppColors.success, label: 'Attendance',
          onTap: () => id == null ? null : context.push('/attendance/$id'),
        ),
        QuickTile(
          icon: Icons.menu_book_outlined, bg: AppColors.tileBlue, fg: AppColors.info, label: 'Homework',
          onTap: () => id == null ? null : context.push('/homework/$id'),
        ),
        QuickTile(
          icon: Icons.emoji_events_outlined, bg: AppColors.tilePurple, fg: const Color(0xFF7C3AED), label: 'Results',
          onTap: () => examId == null ? null : context.push('/results/$examId'),
        ),
        QuickTile(
          icon: Icons.directions_bus_outlined, bg: AppColors.tileAmber, fg: AppColors.accentDark, label: 'Bus',
          onTap: () => context.push('/coming-soon/${Uri.encodeComponent('School bus')}'),
        ),
        QuickTile(
          icon: Icons.schedule_outlined, bg: AppColors.tileGray, fg: AppColors.textSecondary, label: 'Timetable',
          onTap: () => id == null ? null : context.push('/timetable/$id'),
        ),
        QuickTile(
          icon: Icons.campaign_outlined, bg: AppColors.tileRed, fg: AppColors.danger, label: 'Notices',
          onTap: () => context.push('/coming-soon/${Uri.encodeComponent('Notices')}'),
        ),
        QuickTile(
          icon: Icons.event_busy_outlined, bg: AppColors.tileGreen, fg: AppColors.success, label: 'Leave',
          onTap: () => id == null ? null : context.push('/leave/$id'),
        ),
        QuickTile(
          icon: Icons.apps, bg: AppColors.tileGray, fg: AppColors.textSecondary, label: 'More',
          onTap: () => context.push('/menu'),
        ),
      ],
    );
  }
}
