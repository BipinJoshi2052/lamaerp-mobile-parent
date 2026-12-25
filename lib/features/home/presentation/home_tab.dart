import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/app_dates.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_retry.dart';
import '../../../l10n/l10n.dart';
import '../../auth/application/auth_controller.dart';
import '../../calendar/calendar_event_tile.dart';
import '../../calendar/calendar_providers.dart';
import '../../notifications/notification_providers.dart';
import '../../notifications/notification_tile.dart';
import '../application/home_providers.dart';
import '../data/guardian_student.dart';
import 'person_avatar.dart';
import 'quick_tile.dart';
import 'switch_child_sheet.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final schoolName = ref.watch(authControllerProvider).tenant?.name;
    final childrenAsync = ref.watch(myChildrenProvider);
    final selected = ref.watch(currentChildProvider);
    final showAll = ref.watch(showAllChildrenProvider);
    final isStudent = ref.watch(isStudentProvider);
    final l10n = context.l10n;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(myChildrenProvider);
        ref.invalidate(calendarEventsProvider);
        ref.invalidate(notificationsPageProvider);
        ref.invalidate(unreadCountProvider);
        try {
          await ref.read(myChildrenProvider.future);
        } catch (_) {
          // The header below shows the error.
        }
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            // White clock and battery icons on the navy header.
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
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
                              Text(l10n.namaste(user?.name.split(' ').first ?? ''),
                                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(schoolName ?? user?.tenantIdentifier ?? '', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.push('/notifications'),
                          tooltip: l10n.notifications,
                          icon: const _BellIcon(),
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
                            child: Text(
                              isStudent
                                  ? l10n.studentRecordMissing
                                  : l10n.noChildrenLinkedHelp,
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          );
                        }
                        final current = selected ?? children.first;
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: children.length > 1 ? () => showSwitchChildSheet(context, ref) : null,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              children: [
                                if (showAll)
                                  const CircleAvatar(
                                    backgroundColor: AppColors.accent,
                                    child: Icon(Icons.groups, color: AppColors.navyDeep),
                                  )
                                else
                                  PersonAvatar(
                                    name: current.studentName,
                                    photoUrl: current.photoUrl,
                                    backgroundColor: AppColors.accent,
                                    textColor: AppColors.navyDeep,
                                  ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: showAll
                                        ? [
                                            Text(l10n.allChildren, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                                            Text(l10n.childrenCount(ref.watch(appDatesProvider).digits(children.length)), style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                                          ]
                                        : [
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
                      error: (e, st) => Text(
                        '${isStudent ? l10n.loadDetailsFailed : l10n.loadChildrenFailed} $e ${l10n.pullToRetry}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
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
                    return _QuickTilesGrid(student: current, showAll: showAll && children.length > 1);
                  },
                  orElse: () => const SizedBox.shrink(),
                ),
                const _UpcomingEvents(),
                const SizedBox(height: 24),
                const _LatestNotices(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _BellIcon extends ConsumerWidget {
  const _BellIcon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider).maybeWhen(data: (n) => n, orElse: () => 0);
    return Badge(
      isLabelVisible: unread > 0,
      label: Text(ref.watch(appDatesProvider).digits(unread > 99 ? '99+' : unread)),
      child: const Icon(Icons.notifications_none, color: Colors.white),
    );
  }
}

/// The three most recent school notices.
class _LatestNotices extends ConsumerWidget {
  const _LatestNotices();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.notices, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
            TextButton(onPressed: () => context.push('/notices'), child: Text(l10n.seeAll)),
          ],
        ),
        ref.watch(notificationsPageProvider(1)).when(
              data: (page) {
                final notices = page.items.where((n) => n.isNotice).take(3).toList();
                if (notices.isEmpty) return Text(l10n.noNotices, style: const TextStyle(color: AppColors.textSecondary));
                return Column(
                  children: [
                    for (final n in notices) Padding(padding: const EdgeInsets.only(top: 8), child: NotificationTile(item: n)),
                  ],
                );
              },
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (e, st) => ErrorRetry(
                title: l10n.loadNotificationsFailed,
                error: e,
                onRetry: () => ref.invalidate(notificationsPageProvider(1)),
              ),
            ),
      ],
    );
  }
}

/// The next few school events. Shows nothing when there are none, or when they can't be loaded:
/// the calendar itself reports that.
class _UpcomingEvents extends ConsumerWidget {
  const _UpcomingEvents();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(upcomingEventsProvider).maybeWhen(
          data: (events) => events.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Text(context.l10n.upcomingEvents, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        ),
                        TextButton(onPressed: () => context.push('/calendar'), child: Text(context.l10n.seeAll)),
                      ],
                    ),
                    for (final e in events.take(3))
                      Padding(padding: const EdgeInsets.only(top: 8), child: CalendarEventTile(event: e)),
                  ],
                ),
          orElse: () => const SizedBox.shrink(),
        );
  }
}

class _QuickTilesGrid extends StatelessWidget {
  final GuardianStudent? student;
  final bool showAll;
  const _QuickTilesGrid({required this.student, this.showAll = false});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = showAll ? allChildrenRouteSegment : student?.studentUserId;
    final examId = showAll ? allChildrenRouteSegment : student?.studentId;

    return GridView.count(
      // A grid without its own padding adds the status bar's height above itself.
      padding: EdgeInsets.zero,
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 8,
      childAspectRatio: 0.85,
      children: [
        QuickTile(
          icon: Icons.fact_check_outlined, bg: AppColors.tileGreen, fg: AppColors.success, label: l10n.attendance,
          onTap: () => id == null ? null : context.push('/attendance/$id'),
        ),
        QuickTile(
          icon: Icons.menu_book_outlined, bg: AppColors.tileBlue, fg: AppColors.info, label: l10n.homework,
          onTap: () => id == null ? null : context.push('/homework/$id'),
        ),
        QuickTile(
          icon: Icons.emoji_events_outlined, bg: AppColors.tilePurple, fg: const Color(0xFF7C3AED), label: l10n.results,
          onTap: () => examId == null ? null : context.push('/results/$examId'),
        ),
        QuickTile(
          icon: Icons.edit_note_outlined, bg: AppColors.tileAmber, fg: AppColors.accentDark, label: l10n.exams,
          onTap: () => id == null ? null : context.push('/exams/$id'),
        ),
        QuickTile(
          icon: Icons.schedule_outlined, bg: AppColors.tileGray, fg: AppColors.textSecondary, label: l10n.timetable,
          onTap: () => id == null ? null : context.push('/timetable/$id'),
        ),
        QuickTile(
          icon: Icons.campaign_outlined, bg: AppColors.tileRed, fg: AppColors.danger, label: l10n.notices,
          onTap: () => context.push('/notices'),
        ),
        QuickTile(
          icon: Icons.event_busy_outlined, bg: AppColors.tileGreen, fg: AppColors.success, label: l10n.leave,
          onTap: () => id == null ? null : context.push('/leave/$id'),
        ),
        QuickTile(
          icon: Icons.apps, bg: AppColors.tileGray, fg: AppColors.textSecondary, label: l10n.more,
          onTap: () => context.push('/menu'),
        ),
      ],
    );
  }
}
