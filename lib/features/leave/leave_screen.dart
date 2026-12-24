import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/error_retry.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';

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

String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
      'Approved' => l10n.statusApproved,
      'Rejected' => l10n.statusRejected,
      _ => l10n.statusPending,
    };

class LeaveScreen extends ConsumerStatefulWidget {
  final String studentUserId;
  const LeaveScreen({super.key, required this.studentUserId});
  @override
  ConsumerState<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends ConsumerState<LeaveScreen> {
  DateTime _from = DateTime.now();
  DateTime _to = DateTime.now();
  String _reason = 'Sick';
  final _messageCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;
  // Only used in "All children" mode — a leave note always belongs to exactly one student, so
  // the shared switch-child selection isn't enough; the form asks explicitly.
  GuardianStudent? _leaveForStudent;

  bool get _isAllChildren => widget.studentUserId == allChildrenRouteSegment;

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _from : _to,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        if (_to.isBefore(_from)) _to = _from;
      } else {
        _to = picked;
      }
    });
  }

  GuardianStudent? _findStudent(String studentUserId) {
    final children = ref.read(myChildrenProvider).maybeWhen(data: (c) => c, orElse: () => const <GuardianStudent>[]);
    for (final c in children) {
      if (c.studentUserId == studentUserId) return c;
    }
    return null;
  }

  Future<void> _submit() async {
    // This screen's own student, so the request always matches the history shown below it.
    final student = _isAllChildren ? _leaveForStudent : _findStudent(widget.studentUserId);
    if (student == null) {
      setState(() => _error = _isAllChildren ? context.l10n.chooseChildForLeave : context.l10n.loadStudentFailed);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    final api = ref.read(apiClientProvider);
    final result = await api.post(
      '/api/leave-notes',
      body: {
        'ClassId': student.classId,
        'Message': _messageCtrl.text.trim(),
        'LeaveFrom': AppDates.toApiDate(_from),
        'LeaveTo': AppDates.toApiDate(_to),
        'LeaveType': _reason,
        'AttachmentId': null,
        'StudentUserId': student.studentUserId,
      },
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!result.ok) {
      setState(() => _error = result.error ?? context.l10n.leaveSendFailed);
      return;
    }
    _messageCtrl.clear();
    ref.invalidate(_leaveHistoryProvider(student.studentUserId));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.leaveSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final childrenAsync = _isAllChildren ? ref.watch(myChildrenProvider) : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestLeave)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_isAllChildren) ...[
            Text(l10n.forWhichChild, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            childrenAsync!.when(
              data: (children) => Wrap(
                spacing: 8,
                children: children.map((c) => ChoiceChip(
                  label: Text(c.studentName),
                  selected: _leaveForStudent?.studentUserId == c.studentUserId,
                  selectedColor: AppColors.navyBase,
                  labelStyle: TextStyle(
                    color: _leaveForStudent?.studentUserId == c.studentUserId ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _leaveForStudent = c),
                )).toList(),
              ),
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator())),
              error: (e, st) => Text(l10n.loadChildrenFailed, style: const TextStyle(color: AppColors.danger)),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: _DateField(label: l10n.from, date: _from, onTap: () => _pickDate(isFrom: true)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateField(label: l10n.to, date: _to, onTap: () => _pickDate(isFrom: false)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.reason, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _reasons.map((r) => ChoiceChip(
              label: Text(_reasonLabel(l10n, r)),
              selected: _reason == r,
              selectedColor: AppColors.navyBase,
              labelStyle: TextStyle(color: _reason == r ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w700),
              onSelected: (_) => setState(() => _reason = r),
            )).toList(),
          ),
          const SizedBox(height: 16),
          Text(l10n.note, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: _messageCtrl,
            maxLines: 3,
            decoration: InputDecoration(hintText: l10n.leaveNoteHint),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(Colors.white)))
                  : Text(l10n.sendRequest),
            ),
          ),
          const SizedBox(height: 28),
          Text(l10n.earlierRequests, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 10),
          if (_isAllChildren)
            childrenAsync!.when(
              data: (children) {
                if (children.isEmpty) {
                  return Text(l10n.noChildrenLinked, style: const TextStyle(color: AppColors.textSecondary));
                }
                return Column(
                  children: [
                    for (final c in children) ...[
                      Align(alignment: Alignment.centerLeft, child: Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
                      const SizedBox(height: 6),
                      _ChildLeaveHistory(studentUserId: c.studentUserId),
                      const SizedBox(height: 16),
                    ],
                  ],
                );
              },
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
              error: (e, st) => Text(l10n.loadChildrenFailed, style: const TextStyle(color: AppColors.danger)),
            )
          else
            _ChildLeaveHistory(studentUserId: widget.studentUserId),
        ],
      ),
    );
  }
}

class _ChildLeaveHistory extends ConsumerWidget {
  final String studentUserId;
  const _ChildLeaveHistory({required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final l10n = context.l10n;
    final historyAsync = ref.watch(_leaveHistoryProvider(studentUserId));
    return historyAsync.when(
      data: (notes) => notes.isEmpty
          ? Text(l10n.noEarlierRequests, style: const TextStyle(color: AppColors.textSecondary))
          : Column(
              children: notes.map((n) {
                final color = switch (n.status) { 'Approved' => AppColors.success, 'Rejected' => AppColors.danger, _ => AppColors.warning };
                return Card(
                  child: ListTile(
                    leading: Icon(
                      switch (n.status) { 'Approved' => Icons.check_circle, 'Rejected' => Icons.cancel, _ => Icons.hourglass_top },
                      color: color,
                    ),
                    title: Text('${dates.full(n.leaveFrom)} · ${_reasonLabel(l10n, n.leaveType)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(n.message),
                    trailing: Text(_statusLabel(l10n, n.status), style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                );
              }).toList(),
            ),
      loading: () => const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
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
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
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
