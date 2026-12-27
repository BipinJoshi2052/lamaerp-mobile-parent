import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../dates/app_dates.dart';
import '../theme/app_colors.dart';
import 'page_frame.dart';

/// "< Poush 2083 >", with the AD months underneath.
class MonthSwitcher extends StatelessWidget {
  final CalendarMonth month;
  final ValueChanged<DateTime> onChanged;
  final bool canGoBack, canGoForward;
  const MonthSwitcher({super.key, required this.month, required this.onChanged, this.canGoBack = true, this.canGoForward = true});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = month.first, last = month.last, subtitle = month.subtitle;
    return Row(
      children: [
        Opacity(
          opacity: canGoBack ? 1 : 0.4,
          child: CircleButton(
            icon: Icons.chevron_left_rounded,
            tooltip: l10n.previousMonth,
            onPressed: canGoBack ? () => onChanged(DateTime(first.year, first.month, first.day - 1)) : null,
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(month.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              if (subtitle != null)
                Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
        ),
        Opacity(
          opacity: canGoForward ? 1 : 0.4,
          child: CircleButton(
            icon: Icons.chevron_right_rounded,
            tooltip: l10n.nextMonth,
            onPressed: canGoForward ? () => onChanged(DateTime(last.year, last.month, last.day + 1)) : null,
          ),
        ),
      ],
    );
  }
}
