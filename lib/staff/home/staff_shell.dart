import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/providers.dart';
import '../../core/storage/phone_cache.dart';
import '../../core/widgets/app_dock.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/notifications/notification_providers.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../l10n/l10n.dart';
import '../classes/my_classes_tab.dart';
import '../data/class_list.dart';
import '../data/class_room.dart';
import '../data/given_homework.dart';
import '../data/online.dart';
import '../data/permissions.dart';
import '../data/teacher_timetable.dart';
import '../homework/given_homework_tab.dart';
import '../outbox/outbox.dart';
import 'staff_home_tab.dart';
import 'staff_profile_tab.dart';

/// The five main pages. Also keeps an eye on the internet: as soon as it is back, everything saved on
/// the phone is sent and the pages are brought up to date.
class StaffShell extends ConsumerStatefulWidget {
  const StaffShell({super.key});

  @override
  ConsumerState<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends ConsumerState<StaffShell> with WidgetsBindingObserver {
  static const _retryEvery = Duration(seconds: 30);

  int _index = 0;

  /// A page isn't built, and so asks the server for nothing, until it is first opened.
  final _opened = {0};
  Timer? _timer;
  bool _checking = false;
  DateTime _day = today();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(PhoneCache.clearOld());
    _timer = Timer.periodic(_retryEvery, (_) {
      if (!ref.read(onlineProvider) || ref.read(outboxProvider).any((i) => i.isWaiting)) _check();
    });
    ref.listenManual(onlineProvider, (before, now) {
      if (before == false && now) _backOnline();
    });
    // Keeps the lists for offline use on the phone, without drawing anything.
    ref.listenManual(phoneCopiesProvider, (_, _) {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _check();
    if (_day == today()) return;
    // Left open overnight: everything about "today" is out of date.
    setState(() => _day = today());
    _refreshAll();
  }

  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    try {
      final online = ref.read(onlineProvider.notifier);
      if (!online.state) {
        final answer = await ref.read(apiClientProvider).get<Object?>('/api/notifications/unread-count', fromData: (d) => d);
        noteAnswer(online, answer);
        if (answer.isOffline) return;
      }
      if (mounted) await ref.read(outboxProvider.notifier).sendAll();
    } finally {
      _checking = false;
    }
  }

  void _backOnline() {
    unawaited(ref.read(outboxProvider.notifier).sendAll());
    unawaited(ref.read(authControllerProvider.notifier).loadSchoolIfMissing());
    _refreshAll();
  }

  void _refreshAll() {
    ref.invalidate(myRoomsProvider);
    ref.invalidate(myPermissionsProvider);
    ref.invalidate(teacherTimetableProvider);
    ref.invalidate(classListProvider);
    ref.invalidate(phoneCopiesProvider);
    ref.invalidate(givenHomeworkProvider);
    ref.invalidate(notificationsPageProvider);
    ref.invalidate(unreadCountProvider);
  }

  void _open(int index) => setState(() {
        _index = index;
        _opened.add(index);
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadCountProvider).maybeWhen(data: (n) => n, orElse: () => 0);
    final badge = unread == 0 ? null : ref.watch(appDatesProvider).digits(unread > 99 ? '99+' : unread);
    final tabs = [
      StaffHomeTab(key: ValueKey(_day), onOpenNotices: () => _open(3)),
      const MyClassesTab(),
      const GivenHomeworkTab(),
      const NotificationsScreen(),
      const StaffProfileTab(),
    ];
    return PopScope(
      // The phone's back button returns to Home before it leaves the app.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [for (var i = 0; i < tabs.length; i++) _opened.contains(i) ? tabs[i] : const SizedBox.shrink()],
        ),
        bottomNavigationBar: AppDock(
          index: _index,
          onTap: _open,
          items: [
            DockItem(icon: Icons.home_outlined, label: l10n.home),
            DockItem(icon: Icons.groups_2_outlined, label: l10n.classes),
            DockItem(icon: Icons.edit_outlined, label: l10n.homework),
            DockItem(icon: Icons.notifications_none_rounded, label: l10n.notices, badge: badge),
            DockItem(icon: Icons.person_outline_rounded, label: l10n.profile),
          ],
        ),
      ),
    );
  }
}
