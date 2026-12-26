import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/app_dates.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../core/widgets/error_retry.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/l10n.dart';
import '../../attendance/attendance_data.dart';
import '../../auth/application/auth_controller.dart';
import '../../calendar/calendar_event_tile.dart';
import '../../calendar/calendar_providers.dart';
import '../../exams/exam_providers.dart';
import '../../fees/fee_providers.dart';
import '../../homework/homework_data.dart';
import '../../notifications/notification_providers.dart';
import '../../notifications/notification_tile.dart';
import '../../results/results_data.dart';
import '../../timetable/timetable_data.dart';
import '../application/home_providers.dart';
import 'children_page.dart';
import 'home_all_children.dart';
import 'home_one_child.dart';

/// Every child at a glance, or one child's day.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(myChildrenProvider);
    refreshAttendance(ref);
    refreshResults(ref);
    ref.invalidate(homeworkListProvider);
    ref.invalidate(studentFeesProvider);
    ref.invalidate(studentExamsProvider);
    ref.invalidate(timetableProvider);
    ref.invalidate(calendarEventsProvider);
    ref.invalidate(notificationsPageProvider);
    ref.invalidate(unreadCountProvider);
    try {
      await ref.read(myChildrenProvider.future);
    } catch (_) {
      // The page itself shows the error.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final user = ref.watch(authControllerProvider).user;
    final isStudent = ref.watch(isStudentProvider);
    final all = ref.watch(isShowingAllProvider);
    final today = DateTime.now();

    return PageFrame(
      title: l10n.welcomeName((user?.name ?? '').trim().split(RegExp(r'\s+')).first),
      trailing: const BrandLogo(size: 48),
      onRefresh: () => _refresh(ref),
      children: [
        Text(
          '${weekdayName(l10n, todayIndex())}, ${dates.full(today)}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        if (!isStudent) ...[
          const SizedBox(height: 14),
          const Align(alignment: Alignment.centerLeft, child: ChildSwitcher(showName: true)),
        ],
        const SizedBox(height: 16),
        ...ref.watch(viewedChildrenProvider).when(
              data: (children) => [
                if (children.isEmpty)
                  SoftCard(child: Text(isStudent ? l10n.studentRecordMissing : l10n.noChildrenLinkedHelp))
                else if (all)
                  HomeAllChildren(children: children)
                else
                  HomeOneChild(child: children.first),
              ],
              loading: () => const [LoadingBlock()],
              error: (e, st) => [
                ErrorRetry(
                  title: isStudent ? l10n.loadDetailsFailed : l10n.loadChildrenFailed,
                  error: e,
                  onRetry: () => ref.invalidate(myChildrenProvider),
                ),
              ],
            ),
        const _UpcomingEvents(),
        const _LatestNotices(),
      ],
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.notices, action: l10n.seeAll, onAction: () => context.push('/notices')),
        ref.watch(notificationsPageProvider(1)).when(
              data: (page) {
                final notices = page.items.where((n) => n.isNotice).take(3).toList();
                if (notices.isEmpty) return EmptyNote(l10n.noNotices);
                return Column(
                  children: [
                    for (final n in notices) Padding(padding: const EdgeInsets.only(bottom: 12), child: NotificationTile(item: n)),
                  ],
                );
              },
              loading: () => const LoadingBlock(),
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
    final l10n = context.l10n;
    return ref.watch(upcomingEventsProvider).maybeWhen(
          data: (events) => events.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(l10n.upcomingEvents, action: l10n.seeAll, onAction: () => context.push('/calendar')),
                    for (final e in events.take(3))
                      Padding(padding: const EdgeInsets.only(bottom: 12), child: CalendarEventTile(event: e)),
                  ],
                ),
          orElse: () => const SizedBox.shrink(),
        );
  }
}
