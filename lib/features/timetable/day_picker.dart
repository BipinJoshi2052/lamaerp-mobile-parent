import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import 'timetable_data.dart';

/// The seven days side by side, Sunday first. Today has an outline.
class DayPicker extends ConsumerWidget {
  final int day;
  final ValueChanged<int> onChanged;
  const DayPicker({super.key, required this.day, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final l10n = context.l10n;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == day,
              label: weekdayName(l10n, i),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Material(
                  color: i == day ? AppColors.primary : AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: i == todayIndex() ? const BorderSide(color: AppColors.accent, width: 2) : BorderSide.none,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onChanged(i),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          dates.weekdaysShort[i],
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: i == day ? AppColors.onPrimary : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
