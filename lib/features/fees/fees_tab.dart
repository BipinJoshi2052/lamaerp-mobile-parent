import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/children_page.dart';
import '../home/presentation/person_avatar.dart';
import 'fee_models.dart';
import 'fee_providers.dart';
import 'fee_status_chip.dart';

/// Bills and payments for the child being viewed, or what is owed for each of them.
class FeesTab extends ConsumerWidget {
  const FeesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(isShowingAllProvider);
    return ChildrenPage(
      title: context.l10n.fees,
      onRefresh: () => ref.invalidate(studentFeesProvider),
      builder: (children) => all
          ? [
              _FamilyTotal(children: children),
              SectionTitle(context.l10n.perChild),
              for (final child in children)
                Padding(padding: const EdgeInsets.only(bottom: 12), child: _ChildLine(child: child)),
            ]
          : [for (final child in children) _StudentFeesBody(studentUserId: child.studentUserId)],
    );
  }
}

/// What the family owes altogether. A total is only shown once every child's fees are in, because
/// one that leaves a child out would look like good news.
class _FamilyTotal extends ConsumerWidget {
  final List<GuardianStudent> children;
  const _FamilyTotal({required this.children});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final loaded = [
      for (final c in children)
        ?ref.watch(studentFeesProvider(c.studentUserId)).maybeWhen(data: (f) => f, orElse: () => null),
    ];
    if (loaded.length < children.length) return const SizedBox.shrink();
    return _TotalHero(
      due: loaded.fold(0.0, (sum, f) => sum + f.totalDue),
      invoiced: loaded.fold(0.0, (sum, f) => sum + f.totalInvoiced),
      paid: loaded.fold(0.0, (sum, f) => sum + f.totalPaid),
      advance: 0,
      currency: loaded.first.currency,
      isIncomplete: loaded.any((f) => f.isIncomplete),
      note: loaded.any((f) => f.invoices.isNotEmpty) ? l10n.nothingDue : null,
    );
  }
}

class _ChildLine extends ConsumerWidget {
  final GuardianStudent child;
  const _ChildLine({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    return SoftCard(
      onTap: () => selectChild(ref, child),
      child: Row(
        children: [
          ChildAvatar(child: child, radius: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(child.studentName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ref.watch(studentFeesProvider(child.studentUserId)).when(
                      data: (fees) => Text(
                        fees.totalDue > 0 ? l10n.amountDue(dates.money(fees.totalDue, symbol: fees.currency)) : l10n.noFeesDue,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: fees.totalDue > 0 ? AppColors.danger : AppColors.success,
                        ),
                      ),
                      loading: () => const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
                      error: (e, st) => ErrorRetry(
                        title: l10n.loadFeesFailed,
                        error: e,
                        onRetry: () => ref.invalidate(studentFeesProvider(child.studentUserId)),
                      ),
                    ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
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
              _TotalHero(
                due: fees.totalDue,
                invoiced: fees.totalInvoiced,
                paid: fees.totalPaid,
                advance: fees.advance,
                currency: fees.currency,
                isIncomplete: fees.isIncomplete,
                note: fees.invoices.isNotEmpty ? l10n.nothingDue : null,
              ),
              if (fees.previousDue > 0) ...[
                const SizedBox(height: 14),
                SoftCard(
                  child: Row(
                    children: [
                      const Icon(Icons.history_rounded, color: AppColors.warning),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.previousDue, style: const TextStyle(fontWeight: FontWeight.w600))),
                      const SizedBox(width: 12),
                      Text(
                        dates.money(fees.previousDue, symbol: fees.currency),
                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.danger),
                      ),
                    ],
                  ),
                ),
              ],
              SectionTitle(l10n.invoices),
              if (fees.invoices.isEmpty)
                EmptyNote(l10n.noInvoices)
              else
                for (final invoice in fees.invoices)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: _InvoiceCard(invoice: invoice)),
            ],
          ),
          loading: () => const LoadingBlock(),
          error: (e, st) => ErrorRetry(
            title: l10n.loadFeesFailed,
            error: e,
            onRetry: () => ref.invalidate(studentFeesProvider(studentUserId)),
          ),
        );
  }
}

class _TotalHero extends ConsumerWidget {
  final double due, invoiced, paid, advance;
  final String currency;
  final bool isIncomplete;

  /// Said when nothing is due.
  final String? note;
  const _TotalHero({
    required this.due,
    required this.invoiced,
    required this.paid,
    required this.advance,
    required this.currency,
    required this.isIncomplete,
    required this.note,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final note = this.note;
    String money(double v) => dates.money(v, symbol: currency);
    return HeroCard(
      children: [
        Text(l10n.totalDue, style: const TextStyle(color: AppColors.onHeroLabel)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(money(due), style: const TextStyle(fontSize: 34, height: 1.15, fontWeight: FontWeight.w600)),
        ),
        if (isIncomplete)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l10n.duesIncomplete, style: const TextStyle(color: AppColors.onHeroLabel, fontSize: 14)),
          )
        else if (due <= 0 && note != null)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(note)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 28,
          runSpacing: 10,
          children: [
            HeroFigure(label: l10n.totalInvoiced, value: money(invoiced)),
            HeroFigure(label: l10n.totalPaid, value: money(paid)),
            if (advance > 0) HeroFigure(label: l10n.advanceBalance, value: money(advance)),
          ],
        ),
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

    return SoftCard(
      onTap: () => context.push('/fee-invoice', extra: invoice),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  invoice.period.isEmpty ? invoice.number : invoice.period,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              const SizedBox(width: 8),
              FeeStatusChip(status: invoice.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [if (invoice.period.isNotEmpty) invoice.number, if (date.isNotEmpty) date].join(', '),
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                dates.money(invoice.amount, symbol: invoice.currency),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: invoice.isCancelled ? TextDecoration.lineThrough : null,
                ),
              ),
              if (owes)
                Text(
                  l10n.amountDue(dates.money(invoice.due, symbol: invoice.currency)),
                  style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
