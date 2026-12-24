import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../l10n/l10n.dart';
import 'app_notification.dart';
import 'notification_providers.dart';
import 'notification_tile.dart';

/// The inbox. [noticesOnly] is the view it opens on; the person can switch.
class NotificationsScreen extends ConsumerStatefulWidget {
  final bool noticesOnly;
  const NotificationsScreen({super.key, this.noticesOnly = false});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late bool _noticesOnly = widget.noticesOnly;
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
    // The API has no notices filter, so it's done here on what has been loaded.
    final shown = _noticesOnly ? items.where((n) => n.isNotice).toList() : items;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        actions: [
          if (items.any((n) => !n.isRead))
            IconButton(onPressed: _markAllRead, tooltip: l10n.markAllRead, icon: const Icon(Icons.done_all)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.filterAll)),
                  ButtonSegment(value: true, label: Text(l10n.notices)),
                ],
                selected: {_noticesOnly},
                onSelectionChanged: (s) => setState(() => _noticesOnly = s.first),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() => _pages = 1);
                ref.invalidate(notificationsPageProvider);
                ref.invalidate(unreadCountProvider);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  for (final n in shown)
                    Padding(
                      key: ValueKey(n.id),
                      padding: const EdgeInsets.only(bottom: 10),
                      child: NotificationTile(item: n),
                    ),
                  pages.last.when(
                    data: (page) => Column(
                      children: [
                        if (shown.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _noticesOnly ? l10n.noNotices : l10n.noNotifications,
                              style: const TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        if (page.hasMore) TextButton(onPressed: () => setState(() => _pages++), child: Text(l10n.loadOlder)),
                      ],
                    ),
                    loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                    error: (e, st) => ErrorRetry(
                      title: l10n.loadNotificationsFailed,
                      error: e,
                      onRetry: () => ref.invalidate(notificationsPageProvider(_pages)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
