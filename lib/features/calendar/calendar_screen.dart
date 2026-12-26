import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/month_switcher.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import 'calendar_event.dart';
import 'calendar_event_tile.dart';
import 'calendar_providers.dart';

/// Month view of the school's events. Pages through BS months when dates are shown in Bikram
/// Sambat, and AD months otherwise.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  /// Any day in the month on screen, so the view stays put if the date format changes.
  DateTime _anchor = DateUtils.dateOnly(DateTime.now());
  DateTime? _selectedDay;

  void _goTo(DateTime day) => setState(() {
        _anchor = DateUtils.dateOnly(day);
        _selectedDay = null;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);

    final month = dates.monthOf(_anchor);
    final range = (from: month.first, to: month.last);
    final eventsAsync = ref.watch(calendarEventsProvider(range));
    final events = eventsAsync.maybeWhen(data: (e) => e, orElse: () => const <CalendarEvent>[]);
    final selected = _selectedDay;

    return PageFrame(
      title: l10n.calendar,
      trailing: TextButton(onPressed: () => _goTo(DateTime.now()), child: Text(l10n.today)),
      top: MonthSwitcher(month: month, onChanged: _goTo),
      onRefresh: () async => ref.invalidate(calendarEventsProvider(range)),
      children: [
        SoftCard(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
          child: _MonthGrid(
            month: month,
            dates: dates,
            events: events,
            selected: selected,
            onTap: (day) => setState(() => _selectedDay = day == _selectedDay ? null : day),
          ),
        ),
        SectionTitle(
          selected == null ? l10n.eventsThisMonth : dates.full(selected),
          action: selected == null ? null : l10n.showWholeMonth,
          onAction: () => setState(() => _selectedDay = null),
        ),
        ...eventsAsync.when(
          data: (all) {
            final shown = selected == null ? all : all.where((e) => e.overlaps(selected, selected)).toList();
            if (shown.isEmpty) return [EmptyNote(selected == null ? l10n.noEventsThisMonth : l10n.noEventsThisDay)];
            return [
              for (final e in shown) Padding(padding: const EdgeInsets.only(bottom: 12), child: CalendarEventTile(event: e)),
            ];
          },
          loading: () => const [LoadingBlock()],
          error: (e, st) => [
            ErrorRetry(
              title: l10n.loadEventsFailed,
              error: e,
              onRetry: () => ref.invalidate(calendarEventsProvider(range)),
            ),
          ],
        ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final CalendarMonth month;
  final AppDates dates;
  final List<CalendarEvent> events;
  final DateTime? selected;
  final ValueChanged<DateTime> onTap;

  const _MonthGrid({
    required this.month,
    required this.dates,
    required this.events,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final leading = month.first.weekday % 7; // Sunday = 0
    final weeks = (leading + month.length + 6) ~/ 7;
    final today = DateUtils.dateOnly(DateTime.now());

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  dates.weekdaysShort[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: i == 6 ? AppColors.danger : AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var w = 0; w < weeks; w++)
          Row(
            children: [
              for (var i = 0; i < 7; i++) Expanded(child: _cell(w * 7 + i - leading, isSaturday: i == 6, today: today)),
            ],
          ),
      ],
    );
  }

  Widget _cell(int index, {required bool isSaturday, required DateTime today}) {
    if (index < 0 || index >= month.length) return const SizedBox(height: 52);
    final day = DateTime(month.first.year, month.first.month, month.first.day + index);
    final isSelected = day == selected;
    final isToday = day == today;
    final hasEvent = events.any((e) => e.overlaps(day, day));
    final color = isSelected ? AppColors.onPrimary : (isSaturday ? AppColors.danger : AppColors.textPrimary);

    return Semantics(
      button: true,
      selected: isSelected,
      label: dates.full(day),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onTap(day),
        child: Container(
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : (isToday ? AppColors.tileAmber : null),
            borderRadius: BorderRadius.circular(12),
          ),
          // Shrinks rather than overflows when the phone uses a large text size.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dates.digits(month.isBs ? index + 1 : day.day),
                  style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 15),
                ),
                if (month.isBs) Text('${day.day}', style: TextStyle(color: color.withValues(alpha: 0.6), fontSize: 11)),
                Container(
                  width: 5, height: 5,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasEvent ? (isSelected ? AppColors.accent : AppColors.success) : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
