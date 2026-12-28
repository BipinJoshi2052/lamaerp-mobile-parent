import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../data/class_list.dart';
import '../staff_widgets.dart';
import 'out_item.dart';
import 'outbox.dart';

/// Two teachers took the same attendance. Only the students they disagree on are shown, and nothing is
/// chosen for the teacher.
class CompareAttendanceScreen extends ConsumerStatefulWidget {
  final String id;
  const CompareAttendanceScreen({super.key, required this.id});

  @override
  ConsumerState<CompareAttendanceScreen> createState() => _CompareAttendanceScreenState();
}

class _CompareAttendanceScreenState extends ConsumerState<CompareAttendanceScreen> {
  /// True for "mine", by user id.
  final _chosen = <String, bool>{};
  bool _saving = false;

  Future<void> _save(OutItem item, List<String> different) async {
    final l10n = context.l10n;
    setState(() => _saving = true);
    final mine = item.marks, theirs = item.theirMarks;
    final left = await ref.read(outboxProvider.notifier).resolve(
      item,
      {...mine, for (final id in different) id: (_chosen[id]! ? mine[id] : theirs[id])!},
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _chosen.clear();
    });
    // Changed yet again: the page now shows the newest differences.
    if (left != null && !left.isWaiting) return;
    say(context, left == null ? l10n.attendanceSaved : l10n.savedOnPhoneMessage);
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final item = ref.watch(outboxProvider).where((i) => i.id == widget.id).firstOrNull;
    if (item == null || item.isWaiting) {
      return PageFrame(title: l10n.whichIsRight, children: [if (_saving) const LoadingBlock() else EmptyNote(l10n.nothingWaiting)]);
    }
    if (item.state == OutState.refused) {
      return PageFrame(title: l10n.whichIsRight, children: [NoteBox(item.problem ?? l10n.errorGeneric, isProblem: true)]);
    }

    final mine = item.marks, theirs = item.theirMarks;
    final different = [for (final id in mine.keys) if (theirs[id] != null && theirs[id] != mine[id]) id];
    final left = different.where((id) => !_chosen.containsKey(id)).length;
    final other = item.theirs?['takenBy'] as String? ?? l10n.anotherTeacher;
    final savedAt = DateTime.tryParse(item.theirs?['savedAtUtc'] as String? ?? '')?.toLocal();
    String clock(DateTime? t) => t == null ? '' : TimeOfDay.fromDateTime(t).format(context);

    return PageFrame(
      title: l10n.whichIsRight,
      subtitle: '${item.roomName}, ${dayName(l10n, dates, DateTime.parse(item.day))}',
      bottom: LoadingButton(
        label: left == 0 ? l10n.saveAndSend : l10n.chooseMore(dates.digits(left)),
        loading: _saving,
        onPressed: left == 0 ? () => _save(item, different) : null,
      ),
      children: [
        Text(
          different.isEmpty ? l10n.bothTookSame(other) : l10n.bothTook(other, dates.digits(mine.length - different.length)),
          style: const TextStyle(height: 1.4),
        ),
        const SizedBox(height: 14),
        if (different.length > 1) ...[
          Row(
            children: [
              for (final isMine in const [true, false]) ...[
                if (!isMine) const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => setState(() => _chosen.addAll({for (final id in different) id: isMine})),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(isMine ? l10n.useAllMine : l10n.useAllTheirs)),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
        ],
        for (final id in different)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(item.names[id] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _side(id, true, l10n.you, clock(item.madeAt), mine[id]!)),
                        const SizedBox(width: 10),
                        Expanded(child: _side(id, false, other, clock(savedAt), theirs[id]!)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _side(String id, bool isMine, String who, String time, Mark mark) {
    final chosen = _chosen[id] == isMine;
    return Semantics(
      button: true,
      selected: chosen,
      child: Material(
        color: chosen ? AppColors.primaryTint : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: chosen ? AppColors.primary : AppColors.fieldBorder, width: chosen ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _saving ? null : () => setState(() => _chosen[id] = isMine),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [who, if (time.isNotEmpty) time].join(', '),
                  style: TextStyle(fontSize: 13, height: 1.3, color: AppColors.textSecondary),
                ),
                Text(markName(context.l10n, mark), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
