import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/app_dates.dart';
import '../../../core/widgets/app_dock.dart';
import '../../../l10n/l10n.dart';
import '../../academics/academics_tab.dart';
import '../../account/account_tab.dart';
import '../../calendar/calendar_screen.dart';
import '../../notifications/notification_providers.dart';
import '../../notifications/notifications_screen.dart';
import '../application/home_providers.dart';
import 'home_tab.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  static const _tabs = [HomeTab(), AcademicsTab(), CalendarScreen(), NotificationsScreen(), AccountTab()];

  int _index = 0;

  /// A page isn't built, and so asks the server for nothing, until it is first opened.
  final _opened = {0};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadCountProvider).maybeWhen(data: (n) => n, orElse: () => 0);
    final badge = unread == 0 ? null : ref.watch(appDatesProvider).digits(unread > 99 ? '99+' : unread);

    return PopScope(
      // The phone's back button returns to Home before it leaves the app.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _tabs.length; i++) _opened.contains(i) ? _tabs[i] : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: AppDock(
          index: _index,
          onTap: (i) {
            // The school may have added a photo since the app was opened.
            if (_tabs[i] is AccountTab && i != _index) ref.invalidate(myPhotoUrlProvider);
            setState(() {
              _index = i;
              _opened.add(i);
            });
          },
          items: [
            DockItem(icon: Icons.home_outlined, label: l10n.home),
            DockItem(icon: Icons.menu_book_rounded, label: l10n.academics),
            DockItem(icon: Icons.calendar_month_outlined, label: l10n.calendar),
            DockItem(icon: Icons.notifications_none_rounded, label: l10n.notifications, badge: badge),
            DockItem(icon: Icons.person_outline_rounded, label: l10n.profile),
          ],
        ),
      ),
    );
  }
}
