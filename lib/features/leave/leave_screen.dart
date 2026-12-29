import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/dates/date_picker.dart';
import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/page_frame.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/children_page.dart';

class LeaveNote {
  final String id, leaveType, message, status;
  final DateTime leaveFrom, leaveTo;

  LeaveNote({required this.id, required this.leaveType, required this.message, required this.status, required this.leaveFrom, required this.leaveTo});

  factory LeaveNote.fromJson(Map json) {
    final statusCode = json['status'] as int? ?? 0;
    return LeaveNote(
      id: json['id'] as String,
      leaveType: json['leaveType'] as String? ?? '',
      message: json['message'] as String? ?? '',
      status: switch (statusCode) { 1 => 'Approved', 2 => 'Rejected', _ => 'Pending' },
      leaveFrom: DateTime.parse(json['leaveFrom'] as String),
      leaveTo: DateTime.parse(json['leaveTo'] as String),
    );
  }
}

final _leaveHistoryProvider = FutureProvider.autoDispose.family<List<LeaveNote>, String>((ref, studentUserId) async {
  ref.watch(sessionUserIdProvider);
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    ref.watch(isStudentProvider) ? '/api/leave-notes/my' : '/api/leave-notes/student/$studentUserId',
    fromData: (d) => (d as List).map((e) => LeaveNote.fromJson(e as Map)).toList(),
  );
  return result.dataOrThrow;
});

/// Sent to the API as is; only the label on screen is translated.
const _reasons = ['Sick', 'Family', 'Festival', 'Other'];

String _reasonLabel(AppLocalizations l10n, String reason) => switch (reason) {
      'Sick' => l10n.reasonSick,
      'Family' => l10n.reasonFamily,
      'Festival' => l10n.reasonFestival,
      'Other' => l10n.reasonOther,
      _ => reason, // entered by staff in the portal
    };

/// A leave request, and the replies to earlier ones.
class LeaveScreen extends ConsumerStatefulWidget {
  const LeaveScreen({super.key});

  @override
  ConsumerState<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends ConsumerState<LeaveScreen> {
  DateTime _from = DateUtils.dateOnly(DateTime.now());
  DateTime _to = DateUtils.dateOnly(DateTime.now());
  String _reason = 'Sick';
  final _messageCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  /// Only asked for while every child is on screen: a request always belongs to one of them.
  String? _forStudentUserId;

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await pickDate(
      context,
      ref,
      initial: isFrom ? _from : _to,
      first: isFrom ? today.subtract(const Duration(days: 365)) : _from,
      last: today.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        if (_to.isBefore(_from)) _to = _from;
      } else {
        _to = picked;
      }
    });
  }

  /// Shows the whole request once more. Teachers see it as soon as it is sent.
  Future<bool> _confirm(GuardianStudent student, String note) async {
    final l10n = context.l10n;
    final dates = ref.read(appDatesProvider);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sendLeaveQuestion),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(student.studentName, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(_from == _to ? dates.full(_from) : l10n.timeRange(dates.full(_from), dates.full(_to))),
            const SizedBox(height: 4),
            Text('${_reasonLabel(l10n, _reason)}: $note'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.sendIt)),
        ],
      ),
    );
    return sure ?? false;
  }

  Future<void> _submit(GuardianStudent? student) async {
    final note = _messageCtrl.text.trim();
    if (student == null || note.isEmpty) {
      setState(() => _error = student == null ? context.l10n.chooseChildForLeave : context.l10n.leaveNoteRequired);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!await _confirm(student, note) || !mounted) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref.read(apiClientProvider).post<Object?>(
      '/api/leave-notes',
      body: {
        'ClassId': student.classId,
        'Message': note,
        'LeaveFrom': AppDates.toApiDate(_from),
        'LeaveTo': AppDates.toApiDate(_to),
        'LeaveType': _reason,
        'AttachmentId': null,
        'StudentUserId': student.studentUserId,
      },
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _error = result.ok ? null : (result.error ?? context.l10n.leaveSendFailed);
    });
    if (!result.ok) return;
    _messageCtrl.clear();
    ref.invalidate(_leaveHistoryProvider(student.studentUserId));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.leaveSent)));
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(isShowingAllProvider);
    return ChildrenPage(
      title: context.l10n.leave,
      onRefresh: () => ref.invalidate(_leaveHistoryProvider),
      builder: (children) {
        final student = all ? children.where((c) => c.studentUserId == _forStudentUserId).firstOrNull : children.first;
        return [
          _form(children, student, all: all),
          SectionTitle(context.l10n.earlierRequests),
          for (final child in children) ...[
            if (all) ChildHeading(child: child),
            _ChildLeaveHistory(studentUserId: child.studentUserId),
          ],
        ];
      },
    );
  }

  Widget _form(List<GuardianStudent> children, GuardianStudent? student, {required bool all}) {
    final l10n = context.l10n;
    final error = _error;
    const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (all) ...[
            Text(l10n.forWhichChild, style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final c in children)
                  _Choice(
                    label: c.firstName,
                    selected: c.studentUserId == student?.studentUserId,
                    onTap: () => setState(() => _forStudentUserId = c.studentUserId),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          _DateField(label: l10n.from, date: _from, onTap: () => _pickDate(isFrom: true)),
          const SizedBox(height: 12),
          _DateField(label: l10n.to, date: _to, onTap: () => _pickDate(isFrom: false)),
          const SizedBox(height: 16),
          Text(l10n.reason, style: label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final r in _reasons)
                _Choice(label: _reasonLabel(l10n, r), selected: _reason == r, onTap: () => setState(() => _reason = r)),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.note, style: label),
          const SizedBox(height: 8),
          TextField(
            controller: _messageCtrl,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.leaveNoteHint, hintMaxLines: 3),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(error, style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
            ),
          ],
          const SizedBox(height: 16),
          LoadingButton(label: l10n.sendRequest, loading: _submitting, onPressed: () => _submit(student)),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Choice({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(color: selected ? AppColors.onPrimary : AppColors.textPrimary, fontWeight: FontWeight.w600),
        onSelected: (_) => onTap(),
      );
}

class _ChildLeaveHistory extends ConsumerWidget {
  final String studentUserId;
  const _ChildLeaveHistory({required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final l10n = context.l10n;
    return ref.watch(_leaveHistoryProvider(studentUserId)).when(
          data: (notes) => notes.isEmpty
              ? EmptyNote(l10n.noEarlierRequests)
              : Column(
                  children: [
                    for (final n in notes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SoftCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _reasonLabel(l10n, n.leaveType),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  switch (n.status) {
                                    'Approved' => Tag(l10n.statusApproved, background: AppColors.successBg, foreground: AppColors.success),
                                    'Rejected' => Tag(l10n.statusRejected, background: AppColors.dangerBg, foreground: AppColors.danger),
                                    _ => Tag(l10n.statusPending, background: AppColors.warningBg, foreground: AppColors.warning),
                                  },
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                n.leaveFrom == n.leaveTo
                                    ? dates.full(n.leaveFrom)
                                    : '${dates.short(n.leaveFrom)} - ${dates.full(n.leaveTo)}',
                                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                              ),
                              if (n.message.isNotEmpty) ...[const SizedBox(height: 6), Text(n.message)],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
          loading: () => const LoadingBlock(),
          error: (e, st) => ErrorRetry(
            title: l10n.loadEarlierRequestsFailed,
            error: e,
            onRetry: () => ref.invalidate(_leaveHistoryProvider(studentUserId)),
          ),
        );
  }
}

class _DateField extends ConsumerWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const _DateField({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(border: Border.all(color: AppColors.fieldBorder), borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(ref.watch(appDatesProvider).full(date))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
