import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import 'app_notification.dart';
import 'notification_providers.dart';

/// One notification. Tapping it opens the full text and marks it read.
class NotificationTile extends ConsumerWidget {
  final AppNotification item;
  const NotificationTile({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final (icon, bg, fg) = _look(item);
    return Card(
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: fg, size: 20),
        ),
        title: Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800),
        ),
        subtitle: Text(
          item.body.isEmpty ? dates.short(item.createdAt) : '${dates.short(item.createdAt)} · ${item.body}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: item.isRead
            ? null
            : Container(
                width: 9, height: 9,
                decoration: const BoxDecoration(color: AppColors.info, shape: BoxShape.circle),
              ),
        onTap: () {
          if (!item.isRead) unawaited(markNotificationRead(ref, item.id));
          _open(context, dates);
        },
      ),
    );
  }

  void _open(BuildContext context, AppDates dates) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (item.isNotice)
                  Text(context.l10n.notices, style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700, fontSize: 12)),
                Text(item.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  '${dates.full(item.createdAt)} · ${TimeOfDay.fromDateTime(item.createdAt).format(context)}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 14),
                SelectableText(item.body, style: const TextStyle(height: 1.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static (IconData, Color, Color) _look(AppNotification n) {
    if (n.isNotice) return (Icons.campaign_outlined, AppColors.tileRed, AppColors.danger);
    return switch (n.category) {
      'CalendarEvent' => (Icons.event_outlined, AppColors.tileGreen, AppColors.success),
      'FeeReminder' => (Icons.credit_card_outlined, AppColors.tileAmber, AppColors.accentDark),
      'ExamResult' => (Icons.emoji_events_outlined, AppColors.tilePurple, const Color(0xFF7C3AED)),
      'AttendanceAlert' => (Icons.fact_check_outlined, AppColors.tileGreen, AppColors.success),
      'Announcement' => (Icons.campaign_outlined, AppColors.tileRed, AppColors.danger),
      'Assignment' => (Icons.menu_book_outlined, AppColors.tileBlue, AppColors.info),
      _ => (Icons.notifications_none, AppColors.tileGray, AppColors.textSecondary),
    };
  }
}
