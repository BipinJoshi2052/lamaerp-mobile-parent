import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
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
    return SoftCard(
      onTap: () {
        if (!item.isRead) unawaited(markNotificationRead(ref, item.id));
        _open(context, dates);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, height: 1.3, fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w700),
                ),
                if (item.body.isNotEmpty)
                  Text(
                    item.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14.5, height: 1.35, color: AppColors.textSecondary),
                  ),
                const SizedBox(height: 2),
                Text(dates.short(item.createdAt), style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ],
            ),
          ),
          if (!item.isRead)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(left: 10, top: 6),
              decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            ),
        ],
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
                  Text(context.l10n.notices, style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700, fontSize: 14)),
                Text(item.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  '${dates.full(item.createdAt)}, ${TimeOfDay.fromDateTime(item.createdAt).format(context)}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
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
      'ExamResult' => (Icons.emoji_events_outlined, AppColors.tilePurple, const Color(0xFF6A38AE)),
      'AttendanceAlert' => (Icons.fact_check_outlined, AppColors.tileGreen, AppColors.success),
      'Announcement' => (Icons.campaign_outlined, AppColors.tileRed, AppColors.danger),
      'Assignment' => (Icons.menu_book_outlined, AppColors.tileBlue, AppColors.info),
      _ => (Icons.notifications_none, AppColors.tileGray, AppColors.textSecondary),
    };
  }
}
