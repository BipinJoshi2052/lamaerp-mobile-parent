import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/dates/date_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../data/class_list.dart';
import '../data/class_room.dart';
import '../outbox/out_item.dart';
import '../outbox/outbox.dart';
import '../staff_widgets.dart';

/// New homework for one class. Works without internet too.
class GiveHomeworkScreen extends ConsumerStatefulWidget {
  /// The class to start with, when it was opened from that class.
  final String? room;
  const GiveHomeworkScreen({super.key, this.room});

  @override
  ConsumerState<GiveHomeworkScreen> createState() => _GiveHomeworkScreenState();
}

class _GiveHomeworkScreenState extends ConsumerState<GiveHomeworkScreen> {
  /// Kept for as long as the page is open, so pressing Save again can't give it twice.
  final _id = newId();
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  late String? _room = widget.room;
  String? _subjectId;
  DateTime _due = today().add(const Duration(days: 1));
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final picked = await pickDate(
      context,
      ref,
      initial: _due,
      first: today(),
      last: today().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _due = DateUtils.dateOnly(picked));
  }

  Future<void> _save(ClassRoom? room, String? subjectId) async {
    if (_saving) return;
    final l10n = context.l10n;
    final title = _titleCtrl.text.trim();
    final problem = room == null
        ? l10n.chooseClass
        : subjectId == null
            ? l10n.chooseSubject
            : title.isEmpty
                ? l10n.enterHomeworkTitle
                : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final outbox = ref.read(outboxProvider.notifier);
    final item = await outbox.save(OutItem.homework(
      id: _id,
      room: room!.key,
      roomName: room.name,
      subjectId: subjectId!,
      title: title,
      description: _bodyCtrl.text.trim(),
      dueDate: _due,
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    if (item != null && !item.isWaiting) {
      // The teacher is still here to put it right, so it isn't kept in the waiting list.
      await outbox.remove(item.id);
      if (mounted) setState(() => _error = item.problemCode == 'due_date_passed' ? l10n.dueDatePassed : item.problem);
      return;
    }
    say(context, item == null ? l10n.homeworkGiven : l10n.savedOnPhoneMessage);
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rooms = ref.watch(roomsProvider).where((r) => r.subjects.isNotEmpty).toList();
    final room = rooms.where((r) => r.key == _room).firstOrNull ?? (rooms.length == 1 ? rooms.first : null);
    final subjects = room?.subjects ?? const [];
    final subjectId = subjects.length == 1 ? subjects.first.id : subjects.where((s) => s.id == _subjectId).firstOrNull?.id;
    final error = _error;
    return PageFrame(
      title: l10n.giveHomework,
      bottom: LoadingButton(label: l10n.giveHomework, loading: _saving, onPressed: () => _save(room, subjectId)),
      children: [
        const OfflineNote(),
        _Label(l10n.classLabel),
        _Choices(
          options: [for (final r in rooms) (r.key, r.name)],
          value: room?.key,
          onChanged: (key) => setState(() => _room = key),
        ),
        if (subjects.length > 1) ...[
          _Label(l10n.subject),
          _Choices(
            options: [for (final s in subjects) (s.id, s.name)],
            value: subjectId,
            onChanged: (id) => setState(() => _subjectId = id),
          ),
        ],
        _Label(l10n.homeworkTitle),
        TextField(
          controller: _titleCtrl,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(hintText: l10n.homeworkTitleHint, counterText: ''),
        ),
        _Label(l10n.whatToDo),
        TextField(controller: _bodyCtrl, minLines: 3, maxLines: 8, textCapitalization: TextCapitalization.sentences),
        _Label(l10n.handInBy),
        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppColors.fieldBorder)),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _saving ? null : _pickDue,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(child: Text(ref.watch(appDatesProvider).full(_due))),
                ],
              ),
            ),
          ),
        ),
        if (error != null) ...[const SizedBox(height: 14), NoteBox(error, isProblem: true)],
      ],
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      );
}

class _Choices extends StatelessWidget {
  final List<(String, String)> options;
  final String? value;
  final ValueChanged<String> onChanged;
  const _Choices({required this.options, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final (id, label) in options)
            ChoiceChip(
              label: Text(label),
              selected: id == value,
              showCheckmark: false,
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(color: id == value ? AppColors.onPrimary : AppColors.textPrimary, fontWeight: FontWeight.w600),
              onSelected: (_) => onChanged(id),
            ),
        ],
      );
}
