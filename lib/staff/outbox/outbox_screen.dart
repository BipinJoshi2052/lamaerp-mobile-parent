import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/dates/date_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../data/class_list.dart';
import '../data/online.dart';
import '../staff_widgets.dart';
import 'out_item.dart';
import 'outbox.dart';

/// Everything saved on the phone that the school doesn't have yet.
class OutboxScreen extends ConsumerStatefulWidget {
  const OutboxScreen({super.key});

  @override
  ConsumerState<OutboxScreen> createState() => _OutboxScreenState();
}

class _OutboxScreenState extends ConsumerState<OutboxScreen> {
  bool _sending = false;

  Future<void> _sendNow() async {
    setState(() => _sending = true);
    await ref.read(outboxProvider.notifier).sendAll();
    if (!mounted) return;
    setState(() => _sending = false);
    final left = ref.read(outboxProvider);
    if (left.any((i) => i.isWaiting)) say(context, context.l10n.stillNoInternet);
    if (left.isEmpty) say(context, context.l10n.everythingSent);
  }

  Future<void> _delete(OutItem item) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteUnsentTitle),
        content: Text(l10n.deleteUnsentBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (sure == true && mounted) await ref.read(outboxProvider.notifier).remove(item.id);
  }

  Future<void> _newDate(OutItem item) async {
    final picked = await pickDate(
      context,
      ref,
      initial: today().add(const Duration(days: 1)),
      first: today(),
      last: today().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    final left = await ref.read(outboxProvider.notifier).setDueDate(item, AppDates.toApiDate(picked));
    if (mounted && left == null) say(context, context.l10n.homeworkGiven);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [...ref.watch(outboxProvider)];
    // What needs the teacher comes first.
    items.sort((a, b) => (a.isWaiting ? 1 : 0).compareTo(b.isWaiting ? 1 : 0));
    final waits = items.any((i) => i.isWaiting);
    return PageFrame(
      title: l10n.waitingToSend,
      subtitle: ref.watch(onlineProvider) ? l10n.internetIsOn : l10n.savedOnPhoneTitle,
      bottom: waits ? LoadingButton(label: l10n.sendNow, loading: _sending, onPressed: _sendNow) : null,
      children: [
        if (items.isEmpty)
          CardList(
            rows: [
              CardRow(
                leading: IconTile(Icons.check_rounded, background: AppColors.successBg, foreground: AppColors.success),
                title: l10n.nothingWaiting,
              ),
            ],
          ),
        for (final item in items) Padding(padding: const EdgeInsets.only(bottom: 12), child: _card(l10n, item)),
        if (waits) Text(l10n.keepAppInstalled, style: TextStyle(height: 1.4, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _card(AppLocalizations l10n, OutItem item) {
    final dates = ref.watch(appDatesProvider);
    final isAttendance = item.kind == OutKind.attendance;
    final colors = roomColors(ref, item.room);
    final madeAt = DateUtils.dateOnly(item.madeAt);
    final deleteButton = OutlinedButton(
      style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: BorderSide(color: AppColors.danger)),
      onPressed: item.state == OutState.sending ? null : () => _delete(item),
      child: Text(l10n.delete),
    );
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(isAttendance ? Icons.check_rounded : Icons.edit_outlined, background: colors.tint, foreground: colors.text),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${isAttendance ? l10n.attendance : l10n.homework}, ${item.roomName}',
                      style: const TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      isAttendance
                          ? '${dayName(l10n, dates, DateTime.parse(item.day))}: ${countsText(l10n, dates, item.marks.values)}'
                          : item.body['title'] as String,
                      style: TextStyle(fontSize: 14, height: 1.35, color: AppColors.textSecondary),
                    ),
                    Text(
                      l10n.savedAt('${dayName(l10n, dates, madeAt)}, ${TimeOfDay.fromDateTime(item.madeAt).format(context)}'),
                      style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 6),
                    switch (item.state) {
                      OutState.waiting => Tag(l10n.statusWaiting, background: AppColors.tileGray, foreground: AppColors.textSecondary),
                      OutState.sending => Tag(l10n.statusSending, background: AppColors.infoBg, foreground: AppColors.info),
                      OutState.changed => Tag(l10n.statusChoose, background: AppColors.warningBg, foreground: AppColors.warning),
                      OutState.refused => Tag(l10n.statusNotSent, background: AppColors.dangerBg, foreground: AppColors.danger),
                    },
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (item.state == OutState.changed) ...[
            Text(l10n.changedByOther(item.theirs?['takenBy'] as String? ?? l10n.anotherTeacher), style: const TextStyle(height: 1.4)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: () => context.push('/compare/${item.id}'), child: Text(l10n.compareAndChoose)),
          ] else ...[
            if (item.state == OutState.refused) ...[
              Text(
                item.problemCode == 'due_date_passed' ? l10n.dueDatePassed : (item.problem ?? l10n.errorGeneric),
                style: const TextStyle(height: 1.4),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(child: deleteButton),
                if (item.problemCode == 'due_date_passed') ...[
                  const SizedBox(width: 10),
                  Expanded(child: ElevatedButton(onPressed: () => _newDate(item), child: Text(l10n.newDate))),
                ] else if (isAttendance && item.state != OutState.refused) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.push('/take-attendance/${item.room}?day=${item.day}'),
                      child: Text(l10n.correct),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
