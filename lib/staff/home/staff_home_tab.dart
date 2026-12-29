import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/dates/clock.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/notifications/notification_providers.dart';
import '../../features/notifications/notification_tile.dart';
import '../../features/timetable/timetable_data.dart';
import '../../l10n/l10n.dart';
import '../data/class_list.dart';
import '../data/class_room.dart';
import '../data/online.dart';
import '../data/permissions.dart';
import '../data/teacher_timetable.dart';
import '../outbox/outbox.dart';
import '../staff_widgets.dart';

/// The teacher's day: the next class, what still has to be done, and today's classes.
class StaffHomeTab extends ConsumerWidget {
  final VoidCallback onOpenNotices;
  const StaffHomeTab({super.key, required this.onOpenNotices});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(classListProvider);
    ref.invalidate(teacherTimetableProvider);
    ref.invalidate(notificationsPageProvider);
    ref.invalidate(unreadCountProvider);
    ref.invalidate(myRoomsProvider);
    try {
      await ref.read(myRoomsProvider.future);
    } catch (_) {
      // The page itself shows the error.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final auth = ref.watch(authControllerProvider);
    final online = ref.watch(onlineProvider);
    final rooms = ref.watch(myRoomsProvider);
    return PageFrame(
      title: l10n.welcomeName((auth.user?.name ?? '').trim().split(RegExp(r'\s+')).first),
      subtitle: '${weekdayName(l10n, todayIndex())}, ${dates.full(today())}',
      trailing: SchoolLogo(url: auth.tenant?.logoUrl, size: 46),
      onRefresh: () => _refresh(ref),
      children: [
        const SizedBox(height: 4),
        if (!online) const _NoInternetCard(),
        const WaitingCard(),
        ...rooms.when(
          skipLoadingOnReload: true,
          data: (loaded) => loaded.data.isEmpty
              ? [SoftCard(child: Text(l10n.noClassesGiven))]
              : [const _NextClass(), const _ToDo(), const _TodaysClasses()],
          loading: () => const [LoadingBlock()],
          error: (e, _) => [
            ErrorRetry(title: l10n.loadClassesFailed, error: e, onRetry: () => ref.invalidate(myRoomsProvider)),
          ],
        ),
        if (ref.watch(maySeeFleetProvider)) ...[
          const SizedBox(height: 14),
          CardList(
            rows: [
              CardRow(
                leading: IconTile.at(1, Icons.directions_bus_outlined),
                title: l10n.fleet,
                subtitle: l10n.fleetBody,
                onTap: () => context.push('/fleet'),
              ),
            ],
          ),
        ],
        _LatestNotice(onSeeAll: onOpenNotices),
      ],
    );
  }
}

class _NoInternetCard extends StatelessWidget {
  const _NoInternetCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.warningBg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const IconTile(Icons.cloud_off_outlined, background: AppColors.accent, foreground: AppColors.onAccent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.noInternet, style: const TextStyle(fontSize: 19, height: 1.25, fontWeight: FontWeight.w600)),
                Text(l10n.noInternetBody, style: const TextStyle(fontSize: 15, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether today's attendance of a class is on the server, on the phone, or not taken. Null while that
/// isn't known.
enum _Taken { yes, onPhone, no }

_Taken? _takenToday(WidgetRef ref, String room) {
  final day = (room: room, day: dayKey(today()));
  if (ref.watch(waitingAttendanceProvider(day)) != null) return _Taken.onPhone;
  return ref.watch(classListProvider(day)).maybeWhen(
        data: (list) => !list.knowsDay ? null : (list.isTaken ? _Taken.yes : _Taken.no),
        orElse: () => null,
      );
}

class _NextClass extends ConsumerWidget {
  const _NextClass();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final next = ref.watch(teacherTimetableProvider).maybeWhen(data: (t) => t.data.nextClass(DateTime.now()), orElse: () => null);
    if (next == null) return const SizedBox.shrink();
    final (:period, :minutes) = next;
    // A period taken for someone else can be in a class the teacher has no access to.
    final isMine = ref.watch(roomProvider(period.room)) != null;
    final taken = isMine ? _takenToday(ref, period.room) : null;
    String time(String? t) => t == null ? '' : formatClock(context, dates, t);
    return HeroCard(
      children: [
        Text(
          minutes == 0
              ? l10n.classNow
              : minutes > 60
                  ? l10n.nextClass
                  : l10n.nextClassIn(dates.digits(minutes)),
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.onHeroLabel),
        ),
        const SizedBox(height: 4),
        Text(
          [period.roomName, ?period.subjectName].join(', '),
          style: const TextStyle(fontSize: 22, height: 1.25, fontWeight: FontWeight.w600),
        ),
        Text(l10n.timeRange(time(period.startTime), time(period.endTime))),
        if (isMine) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: AppColors.onAccent),
              onPressed: () => context.push('/take-attendance/${period.room}'),
              child: Text(taken == _Taken.yes || taken == _Taken.onPhone ? l10n.seeAttendance : l10n.takeAttendance),
            ),
          ),
        ],
      ],
    );
  }
}

/// For now only the attendance of the teacher's own class. Work to check, leave requests and marks join
/// it when those pages are built.
class _ToDo extends ConsumerWidget {
  const _ToDo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final own = ref.watch(roomsProvider).where((r) => r.isClassTeacher).toList();
    // Saturday is the weekly holiday.
    if (own.isEmpty || todayIndex() == 6) return const SizedBox.shrink();
    final states = [for (final r in own) (r, _takenToday(ref, r.key))];
    final toDo = [for (final (room, taken) in states) if (taken == _Taken.no) room];
    if (toDo.isEmpty && states.any((s) => s.$2 == null)) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.toDo),
        CardList(
          rows: [
            if (toDo.isEmpty)
              CardRow(
                leading: IconTile(Icons.check_rounded, background: AppColors.successBg, foreground: AppColors.success),
                title: l10n.allDoneForNow,
              ),
            for (final room in toDo)
              CardRow(
                leading: IconTile.at(0, Icons.check_rounded),
                title: l10n.takeAttendance,
                subtitle: l10n.yourClass(room.name),
                onTap: () => context.push('/take-attendance/${room.key}'),
              ),
          ],
        ),
      ],
    );
  }
}

class _TodaysClasses extends ConsumerWidget {
  const _TodaysClasses();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.todaysClasses, action: l10n.fullTimetable, onAction: () => context.push('/my-timetable')),
        ref.watch(teacherTimetableProvider).when(
              skipLoadingOnReload: true,
              data: (loaded) {
                final periods = loaded.data.on(today());
                if (loaded.data.isEmpty) return EmptyNote(l10n.noTeacherTimetable);
                if (periods.isEmpty) return EmptyNote(l10n.noClassesToday);
                return CardList(rows: [for (final p in periods) _row(context, ref, dates, p)]);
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

  Widget _row(BuildContext context, WidgetRef ref, AppDates dates, PeriodOnDay p) {
    final l10n = context.l10n;
    final start = p.period.startTime;
    final isMine = ref.watch(roomProvider(p.period.room)) != null;
    final taken = isMine && p.takenBy == null ? _takenToday(ref, p.period.room) : null;
    return CardRow(
      leading: SizedBox(
        width: 58,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            start == null ? '' : formatClock(context, dates, start),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      title: p.period.roomName,
      subtitle: [
        ?p.period.subjectName,
        if (p.takenBy != null) l10n.takenBy(p.takenBy!),
        if (p.isExtra) l10n.extraClass,
      ].join(', '),
      trailing: switch (taken) {
        _Taken.yes => Tag(l10n.attendanceTaken, background: AppColors.successBg, foreground: AppColors.success),
        _Taken.onPhone => Tag(l10n.onThisPhone, background: AppColors.warningBg, foreground: AppColors.warning),
        _ => null,
      },
      onTap: isMine ? () => context.push('/class/${p.period.room}') : null,
    );
  }
}

class _LatestNotice extends ConsumerWidget {
  final VoidCallback onSeeAll;
  const _LatestNotice({required this.onSeeAll});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref
        .watch(notificationsPageProvider(1))
        .maybeWhen(data: (page) => page.items.where((n) => n.isNotice).firstOrNull, orElse: () => null);
    if (notice == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.l10n.latestNotice, action: context.l10n.seeAll, onAction: onSeeAll),
        NotificationTile(item: notice),
      ],
    );
  }
}
