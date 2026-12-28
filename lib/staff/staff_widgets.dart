import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/dates/app_dates.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/brand_widgets.dart';
import '../l10n/l10n.dart';
import 'data/class_list.dart';
import 'data/class_room.dart';
import 'data/online.dart';
import 'outbox/outbox.dart';

/// A class keeps one colour on every page, from its place in the teacher's list.
ChildColors roomColors(WidgetRef ref, String room) =>
    ChildColors.at(ref.watch(roomsProvider).indexWhere((r) => r.key == room));

/// "8A" in the class's colour.
class RoomBadge extends ConsumerWidget {
  final ClassRoom room;
  final double size;
  const RoomBadge({super.key, required this.room, this.size = 46});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = roomColors(ref, room.key);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(5),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: colors.tint, borderRadius: BorderRadius.circular(14)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(room.shortName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: colors.text)),
        ),
      ),
    );
  }
}

/// An icon on a coloured square.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color background, foreground;
  const IconTile(this.icon, {super.key, required this.background, required this.foreground});

  /// In the colour of the [index]th class.
  IconTile.at(int index, this.icon, {super.key})
      : background = ChildColors.at(index).tint,
        foreground = ChildColors.at(index).text;

  @override
  Widget build(BuildContext context) => Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: foreground),
      );
}

/// One line in a [CardList]: a picture, two lines of text, and something at the end.
class CardRow extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;

  /// An arrow when left out and the row can be tapped.
  final Widget? trailing;
  final VoidCallback? onTap;
  const CardRow({super.key, this.leading, required this.title, this.subtitle, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final leading = this.leading, subtitle = this.subtitle;
    final trailing = this.trailing ?? (onTap == null ? null : Icon(Icons.chevron_right_rounded, color: AppColors.textMuted));
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w600)),
                  if (subtitle != null && subtitle.isNotEmpty)
                    Text(subtitle, style: TextStyle(fontSize: 14, height: 1.35, color: AppColors.textSecondary)),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing],
          ],
        ),
      ),
    );
  }
}

/// Rows in one white box, with lines between them.
class CardList extends StatelessWidget {
  final List<Widget> rows;
  const CardList({super.key, required this.rows});

  @override
  Widget build(BuildContext context) => SoftCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.border),
              row,
            ],
          ],
        ),
      );
}

/// A coloured box with a short explanation.
class NoteBox extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool isProblem;
  const NoteBox(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.isProblem = false});

  @override
  Widget build(BuildContext context) {
    final color = isProblem ? AppColors.danger : AppColors.warning;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isProblem ? AppColors.dangerBg : AppColors.warningBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: TextStyle(fontSize: 15, height: 1.4, color: color, fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}

/// At the top of a page while there is no internet. Nothing otherwise.
class OfflineNote extends ConsumerWidget {
  const OfflineNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(onlineProvider) ? const SizedBox.shrink() : NoteBox(context.l10n.offlineShort, icon: Icons.cloud_off_outlined);
}

/// How many things are still on the phone. Nothing when there are none.
class WaitingCard extends ConsumerWidget {
  const WaitingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(outboxProvider);
    if (items.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final needsTeacher = items.any((i) => !i.isWaiting);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CardList(
        rows: [
          CardRow(
            leading: IconTile(
              Icons.cloud_upload_outlined,
              background: needsTeacher ? AppColors.dangerBg : AppColors.infoBg,
              foreground: needsTeacher ? AppColors.danger : AppColors.info,
            ),
            title: l10n.waitingCount(ref.watch(appDatesProvider).digits(items.length)),
            subtitle: needsTeacher ? l10n.waitingNeedsYou : l10n.waitingByItself,
            onTap: () => context.push('/outbox'),
          ),
        ],
      ),
    );
  }
}

String markName(AppLocalizations l10n, Mark mark) => switch (mark) {
      Mark.present => l10n.present,
      Mark.cameLate => l10n.lateLabel,
      Mark.absent => l10n.absent,
    };

/// "21 present, 1 late, 2 absent".
String countsText(AppLocalizations l10n, AppDates dates, Iterable<Mark> marks) {
  String n(Mark mark) => dates.digits(marks.where((m) => m == mark).length);
  return l10n.markCounts(n(Mark.present), n(Mark.cameLate), n(Mark.absent));
}

/// "Today", or the date.
String dayName(AppLocalizations l10n, AppDates dates, DateTime day) => day == today() ? l10n.today : dates.short(day);

void say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));
