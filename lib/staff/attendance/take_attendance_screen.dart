import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/dates/date_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../classes/class_screen.dart';
import '../data/class_list.dart';
import '../data/class_room.dart';
import '../outbox/out_item.dart';
import '../outbox/outbox.dart';
import '../staff_widgets.dart';

/// Attendance of one class. Everyone starts as present, so only the others have to be tapped.
class TakeAttendanceScreen extends ConsumerStatefulWidget {
  final String room;
  final DateTime day;
  const TakeAttendanceScreen({super.key, required this.room, required this.day});

  @override
  ConsumerState<TakeAttendanceScreen> createState() => _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends ConsumerState<TakeAttendanceScreen> {
  late DateTime _day = widget.day;

  /// Only what was tapped here, by user id. The rest comes from what is already saved.
  final _tapped = <String, Mark>{};
  bool _saving = false;
  String? _error;

  ClassDay get _classDay => (room: widget.room, day: dayKey(_day));

  Mark _markOf(ClassStudent s, OutItem? waiting) =>
      _tapped[s.userId] ?? waiting?.marks[s.userId] ?? s.mark ?? (s.onLeave ? Mark.absent : Mark.present);

  Future<bool> _mayLeave() async {
    if (_tapped.isEmpty) return true;
    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveUnsavedTitle),
        content: Text(l10n.leaveUnsavedBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.stay)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.leaveWithoutSaving),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  Future<void> _changeDay() async {
    if (!await _mayLeave() || !mounted) return;
    final picked = await pickDate(
      context,
      ref,
      initial: _day,
      first: today().subtract(const Duration(days: 60)),
      last: today(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _day = DateUtils.dateOnly(picked);
      _tapped.clear();
      _error = null;
    });
  }

  Future<void> _save(ClassList list, OutItem? waiting) async {
    final l10n = context.l10n;
    final marks = [for (final s in list.students) (student: s, mark: _markOf(s, waiting))];
    final roomName = ref.read(roomProvider(widget.room))?.name ?? waiting?.roomName ?? '';
    final sure = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _SaveSheet(roomName: roomName, marks: marks),
    );
    if (sure != true || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final outbox = ref.read(outboxProvider.notifier);
    final item = await outbox.save(OutItem.attendance(
      id: newId(),
      room: widget.room,
      roomName: roomName,
      day: _day,
      marks: marks,
      // Unsent attendance was based on what the teacher saw then, unless the server has been asked since.
      lastSeenAtUtc: list.fromPhone && waiting != null ? waiting.body['lastSeenAtUtc'] as String? : list.savedAtUtc,
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    switch (item?.state) {
      case OutState.changed:
        _tapped.clear();
        context.pushReplacement('/compare/${item!.id}');
      case OutState.refused:
        // The teacher is still here to read why, so there is no need to keep it.
        await outbox.remove(item!.id);
        if (mounted) setState(() => _error = item.problem);
      case OutState.waiting || OutState.sending:
        _leave(l10n.savedOnPhoneMessage);
      case null:
        _leave(l10n.attendanceSaved);
    }
  }

  void _leave(String message) {
    setState(_tapped.clear);
    say(context, message);
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final info = ref.watch(roomProvider(widget.room));
    final loaded = ref.watch(classListProvider(_classDay));
    final waiting = ref.watch(waitingAttendanceProvider(_classDay));
    final list = loaded.maybeWhen(skipLoadingOnReload: true, data: (d) => d, orElse: () => null);
    final undecided = waiting?.state == OutState.changed;
    final error = _error;
    return PopScope(
      canPop: _tapped.isEmpty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || !await _mayLeave() || !context.mounted) return;
        setState(_tapped.clear);
        Navigator.of(context).pop();
      },
      child: PageFrame(
        title: l10n.attendance,
        subtitle: [?info?.name, dayName(l10n, dates, _day)].join(', '),
        trailing: CircleButton(icon: Icons.calendar_month_outlined, tooltip: l10n.chooseDay, onPressed: _saving ? null : _changeDay),
        bottom: list == null || list.students.isEmpty || undecided
            ? null
            : LoadingButton(
                label: list.isTaken || waiting != null ? l10n.saveChanges : l10n.saveAttendance,
                loading: _saving,
                onPressed: () => _save(list, waiting),
              ),
        onRefresh: () async => ref.invalidate(classListProvider(_classDay)),
        children: [
          const OfflineNote(),
          if (error != null) NoteBox(error, isProblem: true),
          if (undecided) ...[
            NoteBox(l10n.changedByOther(waiting!.theirs?['takenBy'] as String? ?? l10n.anotherTeacher)),
            ElevatedButton(onPressed: () => context.push('/compare/${waiting.id}'), child: Text(l10n.compareAndChoose)),
          ] else
            ...loaded.when(
              skipLoadingOnReload: true,
              data: (list) => _list(l10n, dates, list, waiting),
              loading: () => const [LoadingBlock()],
              error: (e, _) => [
                ErrorRetry(
                  title: l10n.loadStudentsFailed,
                  error: e,
                  onRetry: () => ref.invalidate(classListProvider(_classDay)),
                ),
              ],
            ),
        ],
      ),
    );
  }

  List<Widget> _list(AppLocalizations l10n, AppDates dates, ClassList list, OutItem? waiting) {
    if (list.students.isEmpty) return [EmptyNote(l10n.noStudentsInClass)];
    final marks = {for (final s in list.students) s.userId: _markOf(s, waiting)};
    return [
      if (!list.knowsDay) NoteBox(l10n.listFromAnotherDay),
      Text(
        waiting != null
            ? l10n.savedNotSentLong
            : list.isTaken
                ? l10n.alreadyTaken
                : l10n.everyoneStartsPresent,
        style: TextStyle(fontSize: 15, height: 1.4, color: AppColors.textSecondary),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          for (final (i, mark) in const [Mark.present, Mark.cameLate, Mark.absent].indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: _Count(mark: mark, count: dates.digits(marks.values.where((m) => m == mark).length))),
          ],
        ],
      ),
      const SizedBox(height: 12),
      CardList(
        rows: [
          for (final s in list.students)
            _StudentRow(
              student: s,
              mark: marks[s.userId]!,
              roll: s.roll == null ? null : l10n.rollNumber(dates.digits(s.roll!)),
              onMark: _saving ? null : (mark) => setState(() => _tapped[s.userId] = mark),
            ),
        ],
      ),
    ];
  }
}

({Color background, Color foreground}) _strong(Mark mark) => switch (mark) {
      Mark.present => (background: AppColors.success, foreground: AppColors.onPrimary),
      Mark.cameLate => (background: AppColors.accent, foreground: AppColors.onAccent),
      Mark.absent => (background: AppColors.danger, foreground: AppColors.onDanger),
    };

class _Count extends StatelessWidget {
  final Mark mark;
  final String count;
  const _Count({required this.mark, required this.count});

  @override
  Widget build(BuildContext context) {
    final (background, color) = switch (mark) {
      Mark.present => (AppColors.successBg, AppColors.success),
      Mark.cameLate => (AppColors.warningBg, AppColors.warning),
      Mark.absent => (AppColors.dangerBg, AppColors.danger),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(count, style: TextStyle(fontSize: 24, height: 1.1, fontWeight: FontWeight.w700, color: color)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(markName(context.l10n, mark), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  final ClassStudent student;
  final Mark mark;
  final String? roll;
  final ValueChanged<Mark>? onMark;
  const _StudentRow({required this.student, required this.mark, required this.roll, required this.onMark});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = [?roll, if (student.onLeave) l10n.onLeave].join(', ');
    final who = Row(
      children: [
        StudentPicture(student: student),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(student.name, style: const TextStyle(fontSize: 15.5, height: 1.2, fontWeight: FontWeight.w600)),
              if (note.isNotEmpty) Text(note, style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (m, letter) in [
          (Mark.present, l10n.markP),
          (Mark.cameLate, l10n.markL),
          (Mark.absent, l10n.markA),
        ])
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: _MarkButton(mark: m, letter: letter, chosen: m == mark, onTap: onMark == null ? null : () => onMark!(m)),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: LayoutBuilder(
        // On a narrow phone the buttons would leave no room for the name.
        builder: (context, space) => space.maxWidth < 290
            ? Column(crossAxisAlignment: CrossAxisAlignment.end, children: [who, const SizedBox(height: 8), buttons])
            : Row(children: [Expanded(child: who), const SizedBox(width: 6), buttons]),
      ),
    );
  }
}

class _MarkButton extends StatelessWidget {
  final Mark mark;
  final String letter;
  final bool chosen;
  final VoidCallback? onTap;
  const _MarkButton({required this.mark, required this.letter, required this.chosen, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final strong = _strong(mark);
    return Semantics(
      button: true,
      selected: chosen,
      label: markName(context.l10n, mark),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: chosen ? strong.background : AppColors.page,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: chosen ? strong.foreground : AppColors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The last look before saving: how many, and who isn't there.
class _SaveSheet extends ConsumerWidget {
  final String roomName;
  final List<({ClassStudent student, Mark mark})> marks;
  const _SaveSheet({required this.roomName, required this.marks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    String names(Mark mark) => [for (final m in marks) if (m.mark == mark) m.student.name].join(', ');
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.saveAttendanceFor(roomName), style: const TextStyle(fontSize: 21, height: 1.25, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              countsText(l10n, ref.watch(appDatesProvider), marks.map((m) => m.mark)),
              style: TextStyle(color: AppColors.textSecondary),
            ),
            for (final mark in const [Mark.absent, Mark.cameLate])
              if (names(mark).isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${markName(l10n, mark)}: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: names(mark)),
                      ],
                    ),
                    style: const TextStyle(height: 1.4),
                  ),
                ),
            const SizedBox(height: 14),
            Text(l10n.familiesAreTold, style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.save)),
          ],
        ),
      ),
    );
  }
}
