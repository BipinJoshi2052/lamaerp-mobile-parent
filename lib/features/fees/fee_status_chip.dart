import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';

class FeeStatusChip extends StatelessWidget {
  final String status;
  const FeeStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, bg, fg) = switch (status) {
      'Paid' => (l10n.statusPaid, AppColors.successBg, AppColors.success),
      'Partial' => (l10n.statusPartial, AppColors.infoBg, AppColors.info),
      'Unpaid' => (l10n.statusUnpaid, AppColors.warningBg, AppColors.warning),
      'Overdue' => (l10n.statusOverdue, AppColors.dangerBg, AppColors.danger),
      'Cancelled' => (l10n.statusCancelled, AppColors.tileGray, AppColors.textSecondary),
      _ => ('', AppColors.tileGray, AppColors.textSecondary),
    };
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
