import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/person_avatar.dart';
import '../home/presentation/switch_child_sheet.dart';
import 'fee_models.dart';
import 'fee_providers.dart';
import 'fee_status_chip.dart';

/// Bills and payments for the selected child (or all of them), or for the signed-in student.
class FeesTab extends ConsumerWidget {
  const FeesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final childrenAsync = ref.watch(myChildrenProvider);
    final current = ref.watch(currentChildProvider);
    final isStudent = ref.watch(isStudentProvider);
    final showAll = ref.watch(showAllChildrenProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.fees)),
      body: RefreshIndicator(
        onRefresh: () async {
          if (childrenAsync.hasError) ref.invalidate(myChildrenProvider);
          ref.invalidate(studentFeesProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: childrenAsync.when(
            data: (children) {
              if (children.isEmpty) {
                return [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      isStudent ? l10n.studentRecordMissing : l10n.noChildrenLinked,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ];
              }
              final all = showAll && children.length > 1;
              final shown = all ? children : [current ?? children.first];
              return [
                for (final child in shown) ...[
                  if (!isStudent) _ChildHeader(child: child, canSwitch: children.length > 1),
                  _StudentFeesBody(studentUserId: child.studentUserId),
                  const SizedBox(height: 28),
                ],
              ];
            },
            loading: () => [const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))],
            error: (e, st) => [
              ErrorRetry(
                title: isStudent ? l10n.loadDetailsFailed : l10n.loadChildrenFailed,
                error: e,
                onRetry: () => ref.invalidate(myChildrenProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildHeader extends ConsumerWidget {
  final GuardianStudent child;
  final bool canSwitch;
  const _ChildHeader({required this.child, required this.canSwitch});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: PersonAvatar(name: child.studentName, photoUrl: child.photoUrl),
      title: Text(child.studentName, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: child.classSection.isEmpty ? null : Text(child.classSection),
      trailing: canSwitch ? const Icon(Icons.unfold_more) : null,
      onTap: canSwitch ? () => showSwitchChildSheet(context, ref) : null,
    );
  }
}

class _StudentFeesBody extends ConsumerWidget {
  final String studentUserId;
  const _StudentFeesBody({required this.studentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    return ref.watch(studentFeesProvider(studentUserId)).when(
          data: (fees) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Summary(fees: fees),
              if (fees.previousDue > 0) ...[
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.history, color: AppColors.warning),
                    title: Text(l10n.previousDue, style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: Text(
                      dates.money(fees.previousDue, symbol: fees.currency),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.danger),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(l10n.invoices, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (fees.invoices.isEmpty)
                Text(l10n.noInvoices, style: const TextStyle(color: AppColors.textSecondary))
              else
                for (final invoice in fees.invoices)
                  Padding(padding: const EdgeInsets.only(bottom: 10), child: _InvoiceCard(invoice: invoice)),
            ],
          ),
          loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
          error: (e, st) => ErrorRetry(
            title: l10n.loadFeesFailed,
            error: e,
            onRetry: () => ref.invalidate(studentFeesProvider(studentUserId)),
          ),
        );
  }
}

class _Summary extends ConsumerWidget {
  final StudentFees fees;
  const _Summary({required this.fees});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    String money(double v) => dates.money(v, symbol: fees.currency);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: AppColors.navyGradient, borderRadius: BorderRadius.circular(20)),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.totalDue, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(money(fees.totalDue), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            ),
            if (fees.isIncomplete)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.duesIncomplete, style: const TextStyle(color: AppColors.accent, fontSize: 12)),
              )
            else if (fees.totalDue <= 0 && fees.invoices.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.nothingDue, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _Figure(label: l10n.totalInvoiced, value: money(fees.totalInvoiced))),
                const SizedBox(width: 12),
                Expanded(child: _Figure(label: l10n.totalPaid, value: money(fees.totalPaid))),
              ],
            ),
            if (fees.advance > 0) ...[
              const SizedBox(height: 12),
              _Figure(label: l10n.advanceBalance, value: money(fees.advance)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final String label, value;
  const _Figure({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800))),
      ],
    );
  }
}

class _InvoiceCard extends ConsumerWidget {
  final FeeInvoice invoice;
  const _InvoiceCard({required this.invoice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final owes = !invoice.isCancelled && invoice.due > 0;
    final date = owes && invoice.dueDate != null
        ? l10n.payBy(dates.short(invoice.dueDate!))
        : invoice.issued != null
            ? l10n.issuedOn(dates.short(invoice.issued!))
            : '';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/fee-invoice', extra: invoice),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      invoice.period.isEmpty ? invoice.number : invoice.period,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FeeStatusChip(status: invoice.status),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                [if (invoice.period.isNotEmpty) invoice.number, if (date.isNotEmpty) date].join(' · '),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(
                    dates.money(invoice.amount, symbol: invoice.currency),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: invoice.isCancelled ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (owes)
                    Text(
                      l10n.amountDue(dates.money(invoice.due, symbol: invoice.currency)),
                      style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w800),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
