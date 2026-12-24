import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../l10n/l10n.dart';
import 'fee_models.dart';
import 'fee_providers.dart';
import 'fee_status_chip.dart';

/// One bill: what it's for, and the payments made towards it. A summary for the family, not the
/// printable tax invoice, which stays in the portal.
class FeeInvoiceScreen extends ConsumerWidget {
  final FeeInvoice? invoice;
  const FeeInvoiceScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final inv = invoice;
    if (inv == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.invoice)),
        body: Center(child: Text(l10n.openFromFees, style: const TextStyle(color: AppColors.textSecondary))),
      );
    }
    String money(double v) => dates.money(v, symbol: inv.currency);
    final issued = inv.issued, dueDate = inv.dueDate;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.invoice)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(invoicePaymentsProvider(inv.id)),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(child: Text(inv.number, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                const SizedBox(width: 8),
                FeeStatusChip(status: inv.status),
              ],
            ),
            if (inv.period.isNotEmpty) Text(inv.period, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            if (issued != null)
              Text(l10n.issuedOn(dates.full(issued)), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            if (dueDate != null)
              Text(l10n.payBy(dates.full(dueDate)), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (final item in inv.items)
                      _AmountRow(
                        label: item.quantity > 1 ? '${item.description} x ${dates.digits(item.quantity)}' : item.description,
                        value: money(item.amount),
                      ),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Divider()),
                    _AmountRow(label: l10n.invoiceTotal, value: money(inv.amount), bold: true),
                    if (inv.discount > 0) _AmountRow(label: l10n.discount, value: money(-inv.discount)),
                    _AmountRow(label: l10n.totalPaid, value: money(inv.paid), color: AppColors.success),
                    if (!inv.isCancelled)
                      _AmountRow(
                        label: l10n.balanceDue,
                        value: money(inv.due),
                        bold: true,
                        color: inv.due > 0 ? AppColors.danger : null,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.payments, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            ref.watch(invoicePaymentsProvider(inv.id)).when(
                  data: (payments) => payments.isEmpty
                      ? Text(l10n.noPayments, style: const TextStyle(color: AppColors.textSecondary))
                      : Column(
                          children: [
                            for (final p in payments)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  child: ListTile(
                                    leading: const Icon(Icons.receipt_long_outlined, color: AppColors.success),
                                    title: Text(l10n.receiptNumber(p.number), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text(
                                      [if (p.date != null) dates.full(p.date!), if (p.method.isNotEmpty) p.method].join(' · '),
                                    ),
                                    trailing: Text(
                                      money(p.appliedAmount),
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                  loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
                  error: (e, st) => ErrorRetry(
                    title: l10n.loadPaymentsFailed,
                    error: e,
                    onRetry: () => ref.invalidate(invoicePaymentsProvider(inv.id)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  final Color? color;
  const _AmountRow({required this.label, required this.value, this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(value, style: style),
        ],
      ),
    );
  }
}
