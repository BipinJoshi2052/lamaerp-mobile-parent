import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/files/attachments.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import 'app_notification.dart';
import 'notification_providers.dart';
import 'notification_target.dart';

/// One notification. Tapping it opens the full text and marks it read.
class NotificationTile extends ConsumerWidget {
  final AppNotification item;
  const NotificationTile({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final (icon, bg, fg) = _look(item);
    final picture = item.files.where((f) => f.isImage).firstOrNull;
    return SoftCard(
      onTap: () {
        if (!item.isRead) unawaited(markNotificationRead(ref, item.id));
        _open(context, dates);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (picture != null)
            FileThumb(file: picture, size: 56)
          else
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
                    style: TextStyle(fontSize: 14.5, height: 1.35, color: AppColors.textSecondary),
                  ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(dates.short(item.createdAt), style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                    if (item.files.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      Icon(Icons.attach_file_rounded, size: 15, color: AppColors.textMuted),
                      Text(dates.digits(item.files.length), style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                    ],
                  ],
                ),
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
    final picture = item.files.where((f) => f.isImage).firstOrNull;
    final target = NotificationTarget.of(item);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (picture != null) ...[BigPicture(file: picture), const SizedBox(height: 16)],
                if (item.isNotice)
                  Text(context.l10n.notices, style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700, fontSize: 14)),
                Text(item.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  '${dates.full(item.createdAt)}, ${TimeOfDay.fromDateTime(item.createdAt).format(context)}',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 14),
                if (item.body.isNotEmpty) SelectableText(item.body, style: const TextStyle(height: 1.5)),
                for (final file in item.files)
                  if (!identical(file, picture)) FileTile(file: file),
                if (target != null) ...[
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => _goTo(context, target),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(context.l10n.goToPage(target.name(context.l10n))),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Closes the notification and opens the page it is about.
  static void _goTo(BuildContext sheet, NotificationTarget target) {
    final container = ProviderScope.containerOf(sheet, listen: false);
    final router = GoRouter.of(sheet);
    final children = container.read(myChildrenProvider).valueOrNull ?? const <GuardianStudent>[];
    target.refresh(container);
    Navigator.of(sheet).pop();
    router.push(target.route(children));
  }

  static (IconData, Color, Color) _look(AppNotification n) {
    if (n.isNotice) return (Icons.campaign_outlined, AppColors.tileRed, AppColors.danger);
    return switch (n.category) {
      'CalendarEvent' => (Icons.event_outlined, AppColors.tileGreen, AppColors.success),
      'FeeReminder' => (Icons.credit_card_outlined, AppColors.tileAmber, AppColors.warning),
      'ExamResult' => (Icons.emoji_events_outlined, AppColors.tilePurple, ChildColors.at(2).text),
      'AttendanceAlert' => (Icons.fact_check_outlined, AppColors.tileGreen, AppColors.success),
      'Announcement' => (Icons.campaign_outlined, AppColors.tileRed, AppColors.danger),
      'Assignment' => (Icons.menu_book_outlined, AppColors.tileBlue, AppColors.info),
      _ => (Icons.notifications_none, AppColors.tileGray, AppColors.textSecondary),
    };
  }
}
