import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';

/// One row of GET /api/sis/guardians/me/child-requests (MyGuardianLinkRequestDto).
class ChildRequest {
  final String id, username, status; // Pending, Approved, Rejected
  final String? reason;
  final DateTime sentAt;

  ChildRequest.fromJson(Map json)
      : id = json['id'] as String,
        username = json['username'] as String? ?? '',
        status = json['status'] as String? ?? '',
        reason = json['reason'] as String?,
        sentAt = DateTime.parse(json['createdAtUtc'] as String).toLocal();
}

final childRequestsProvider = FutureProvider.autoDispose<List<ChildRequest>>((ref) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get(
        '/api/sis/guardians/me/child-requests',
        fromData: (d) => (d as List).map((e) => ChildRequest.fromJson(e as Map)).toList(),
      );
  return result.dataOrThrow;
});

/// A parent asks the school to add a child, by the username the child signs in with. The school
/// decides; the server never says here whether the username belongs to anyone.
class AddChildScreen extends ConsumerStatefulWidget {
  const AddChildScreen({super.key});

  @override
  ConsumerState<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends ConsumerState<AddChildScreen> {
  /// Sent as is, in the words the portal uses; only the label on screen is translated.
  static const _relations = ['Father', 'Mother', 'Guardian', 'Other'];

  final _usernameCtrl = TextEditingController();
  String _relation = _relations.first;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    super.dispose();
  }

  String _relationLabel(AppLocalizations l10n, String relation) => switch (relation) {
        'Father' => l10n.relationFather,
        'Mother' => l10n.relationMother,
        'Guardian' => l10n.relationGuardian,
        _ => l10n.reasonOther,
      };

  Future<void> _send() async {
    final l10n = context.l10n;
    final username = _usernameCtrl.text.trim();
    if (username.length < 2) {
      setState(() => _error = l10n.enterChildUsername);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final result = await ref.read(apiClientProvider).post<Object?>(
      '/api/sis/guardians/me/child-requests',
      body: {'Username': username, 'Relation': _relation},
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = result.ok ? null : result.error;
    });
    if (!result.ok) return;
    _usernameCtrl.clear();
    FocusScope.of(context).unfocus();
    ref.invalidate(childRequestsProvider);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.childRequestSent)));
  }

  Future<void> _cancel(ChildRequest request) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(apiClientProvider).delete<Object?>('/api/sis/guardians/me/child-requests/${request.id}');
    if (!result.ok) messenger.showSnackBar(SnackBar(content: Text(result.error ?? '')));
    if (mounted) ref.invalidate(childRequestsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;
    return PageFrame(
      title: l10n.addChild,
      onRefresh: () async {
        ref.invalidate(childRequestsProvider);
        // The school may have just said yes.
        ref.invalidate(myChildrenProvider);
      },
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.addChildBody, style: const TextStyle(height: 1.45)),
              const SizedBox(height: 16),
              TextField(
                controller: _usernameCtrl,
                enabled: !_sending,
                autocorrect: false,
                enableSuggestions: false,
                maxLength: 100,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(labelText: l10n.childUsername, counterText: ''),
              ),
              const SizedBox(height: 16),
              Text(l10n.yourRelation, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final relation in _relations)
                    ChoiceChip(
                      label: Text(_relationLabel(l10n, relation)),
                      selected: relation == _relation,
                      showCheckmark: false,
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: relation == _relation ? AppColors.onPrimary : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: _sending ? null : (_) => setState(() => _relation = relation),
                    ),
                ],
              ),
              if (error != null) ...[
                const SizedBox(height: 10),
                Semantics(
                  liveRegion: true,
                  child: Text(error, style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
                ),
              ],
              const SizedBox(height: 16),
              LoadingButton(label: l10n.sendToSchool, loading: _sending, onPressed: _send),
            ],
          ),
        ),
        ...ref.watch(childRequestsProvider).when(
              data: (requests) => [
                if (requests.isNotEmpty) SectionTitle(l10n.earlierRequests),
                for (final request in requests)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: _RequestCard(request: request, onCancel: () => _cancel(request))),
              ],
              loading: () => const [LoadingBlock()],
              error: (e, st) => [
                ErrorRetry(title: l10n.loadEarlierRequestsFailed, error: e, onRetry: () => ref.invalidate(childRequestsProvider)),
              ],
            ),
      ],
    );
  }
}

class _RequestCard extends ConsumerWidget {
  final ChildRequest request;
  final VoidCallback onCancel;
  const _RequestCard({required this.request, required this.onCancel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reason = request.reason;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(request.username, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              const SizedBox(width: 8),
              switch (request.status) {
                'Approved' => Tag(l10n.statusApproved, background: AppColors.successBg, foreground: AppColors.success),
                'Rejected' => Tag(l10n.statusRejected, background: AppColors.dangerBg, foreground: AppColors.danger),
                _ => Tag(l10n.statusPending, background: AppColors.warningBg, foreground: AppColors.warning),
              },
            ],
          ),
          Text(ref.watch(appDatesProvider).full(request.sentAt), style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          if (reason != null) ...[const SizedBox(height: 6), Text(reason)],
          if (request.status == 'Pending')
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: onCancel, child: Text(l10n.cancelRequest)),
            ),
        ],
      ),
    );
  }
}
