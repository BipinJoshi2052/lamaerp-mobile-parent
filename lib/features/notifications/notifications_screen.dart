import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import 'app_notification.dart';
import 'notification_providers.dart';
import 'notification_tile.dart';

enum _Filter { all, personal, notices }

/// The inbox. [noticesOnly] is the view it opens on; the person can switch.
class NotificationsScreen extends ConsumerStatefulWidget {
  final bool noticesOnly;
  const NotificationsScreen({super.key, this.noticesOnly = false});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late _Filter _filter = widget.noticesOnly ? _Filter.notices : _Filter.all;
  int _pages = 1;

  Future<void> _markAllRead() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.couldNotMarkRead;
    final ok = await markAllNotificationsRead(ref);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = [for (var p = 1; p <= _pages; p++) ref.watch(notificationsPageProvider(p))];
    final items = <AppNotification>[
      for (final p in pages) ...p.maybeWhen(data: (d) => d.items, orElse: () => const <AppNotification>[]),
    ];
    // The API can't filter, so it's done here on what has been loaded.
    final shown = switch (_filter) {
      _Filter.all => items,
      _Filter.personal => items.where((n) => n.isPersonal && !n.isNotice).toList(),
      _Filter.notices => items.where((n) => n.isNotice).toList(),
    };

    return PageFrame(
      title: l10n.notifications,
      trailing: items.any((n) => !n.isRead)
          ? CircleButton(icon: Icons.done_all_rounded, tooltip: l10n.markAllRead, onPressed: _markAllRead)
          : null,
      top: ChoiceBar<_Filter>(
        options: [
          (_Filter.all, l10n.filterAll),
          (_Filter.personal, l10n.filterPersonal),
          (_Filter.notices, l10n.notices),
        ],
        value: _filter,
        onChanged: (f) => setState(() => _filter = f),
      ),
      onRefresh: () async {
        setState(() => _pages = 1);
        ref.invalidate(notificationsPageProvider);
        ref.invalidate(unreadCountProvider);
      },
      children: [
        for (final n in shown)
          Padding(key: ValueKey(n.id), padding: const EdgeInsets.only(bottom: 12), child: NotificationTile(item: n)),
        ...pages.last.when(
          data: (page) => [
            if (shown.isEmpty)
              EmptyNote(switch (_filter) {
                _Filter.all => l10n.noNotifications,
                _Filter.personal => l10n.noPersonal,
                _Filter.notices => l10n.noNotices,
              }),
            if (page.hasMore) TextButton(onPressed: () => setState(() => _pages++), child: Text(l10n.loadOlder)),
          ],
          loading: () => const [LoadingBlock()],
          error: (e, st) => [
            ErrorRetry(
              title: l10n.loadNotificationsFailed,
              error: e,
              onRetry: () => ref.invalidate(notificationsPageProvider(_pages)),
            ),
          ],
        ),
      ],
    );
  }
}
