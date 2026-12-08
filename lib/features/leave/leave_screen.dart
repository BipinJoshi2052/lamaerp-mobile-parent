import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../home/application/home_providers.dart';

class LeaveNote {
  final String id, leaveType, message, status;
  final DateTime leaveFrom, leaveTo;

  LeaveNote({required this.id, required this.leaveType, required this.message, required this.status, required this.leaveFrom, required this.leaveTo});

  factory LeaveNote.fromJson(Map json) {
    final statusCode = json['Status'] as int? ?? 0;
    return LeaveNote(
      id: json['Id'] as String,
      leaveType: json['LeaveType'] as String? ?? '',
      message: json['Message'] as String? ?? '',
      status: switch (statusCode) { 1 => 'Approved', 2 => 'Rejected', _ => 'Pending' },
      leaveFrom: DateTime.parse(json['LeaveFrom'] as String),
      leaveTo: DateTime.parse(json['LeaveTo'] as String),
    );
  }
}

final _leaveHistoryProvider = FutureProvider.autoDispose.family<List<LeaveNote>, String>((ref, studentUserId) async {
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    '/api/leave-notes/student/$studentUserId',
    fromData: (d) => (d as List).map((e) => LeaveNote.fromJson(e as Map)).toList(),
  );
  return result.data ?? [];
});

const _reasons = ['Sick', 'Family', 'Festival', 'Other'];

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

  Future<void> _submit() async {
    final student = ref.read(selectedChildProvider);
    if (student == null) return;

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
        'LeaveFrom': _from.toUtc().toIso8601String(),
        'LeaveTo': _to.toUtc().toIso8601String(),
        'LeaveType': _reason,
        'AttachmentId': null,
        'StudentUserId': student.studentUserId,
      },
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!result.ok) {
      setState(() => _error = result.error ?? 'Could not send the request.');
      return;
    }
    _messageCtrl.clear();
    ref.invalidate(_leaveHistoryProvider(widget.studentUserId));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Leave request sent.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(_leaveHistoryProvider(widget.studentUserId));
    final fmt = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Request leave')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: _DateField(label: 'From', date: _from, onTap: () => _pickDate(isFrom: true)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateField(label: 'To', date: _to, onTap: () => _pickDate(isFrom: false)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Reason', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _reasons.map((r) => ChoiceChip(
              label: Text(r),
              selected: _reason == r,
              selectedColor: AppColors.navyBase,
              labelStyle: TextStyle(color: _reason == r ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w700),
              onSelected: (_) => setState(() => _reason = r),
            )).toList(),
          ),
          const SizedBox(height: 16),
          const Text('Note', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: _messageCtrl,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'e.g. Going to Pokhara for a family wedding.'),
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
                  : const Text('Send request'),
            ),
          ),
          const SizedBox(height: 28),
          const Text('Earlier requests', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 10),
          historyAsync.when(
            data: (notes) => notes.isEmpty
                ? const Text('No earlier requests.', style: TextStyle(color: AppColors.textSecondary))
                : Column(
                    children: notes.map((n) {
                      final color = switch (n.status) { 'Approved' => AppColors.success, 'Rejected' => AppColors.danger, _ => AppColors.warning };
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            switch (n.status) { 'Approved' => Icons.check_circle, 'Rejected' => Icons.cancel, _ => Icons.hourglass_top },
                            color: color,
                          ),
                          title: Text('${fmt.format(n.leaveFrom)} · ${n.leaveType}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(n.message),
                          trailing: Text(n.status, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
                        ),
                      );
                    }).toList(),
                  ),
            loading: () => const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
            error: (e, st) => const Text('Could not load earlier requests.', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const _DateField({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
                Text(DateFormat.yMMMd().format(date)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
