import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/dates/bs_date.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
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

    final bs = dates.showsBs ? BsDate.fromAd(_anchor) : null;
    final bsInfo = bs == null ? null : BsDate.monthInfo(bs.year, bs.month);
    final first = bsInfo?.firstDay ?? DateTime(_anchor.year, _anchor.month);
    final length = bsInfo?.length ?? DateUtils.getDaysInMonth(_anchor.year, _anchor.month);
    final last = DateTime(first.year, first.month, first.day + length - 1);

    final range = (from: first, to: last);
    final eventsAsync = ref.watch(calendarEventsProvider(range));
    final events = eventsAsync.maybeWhen(data: (e) => e, orElse: () => const <CalendarEvent>[]);
    final selected = _selectedDay;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendar),
        actions: [TextButton(onPressed: () => _goTo(DateTime.now()), child: Text(l10n.today))],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(calendarEventsProvider(range)),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => _goTo(DateTime(first.year, first.month, first.day - 1)),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                bs == null ? dates.adMonth(first) : dates.bsMonth(bs),
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                              if (bs != null)
                                Text(
                                  '${dates.adMonth(first)} - ${dates.adMonth(last)}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _goTo(DateTime(last.year, last.month, last.day + 1)),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _MonthGrid(
                      first: first,
                      length: length,
                      showsBs: bs != null,
                      dates: dates,
                      events: events,
                      selected: selected,
                      onTap: (day) => setState(() => _selectedDay = day == _selectedDay ? null : day),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (selected != null)
              Row(
                children: [
                  Expanded(child: Text(dates.full(selected), style: const TextStyle(fontWeight: FontWeight.w800))),
                  TextButton(onPressed: () => setState(() => _selectedDay = null), child: Text(l10n.showWholeMonth)),
                ],
              ),
            eventsAsync.when(
              data: (all) {
                final shown = selected == null ? all : all.where((e) => e.overlaps(selected, selected)).toList();
                if (shown.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      selected == null ? l10n.noEventsThisMonth : l10n.noEventsThisDay,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final e in shown) Padding(padding: const EdgeInsets.only(bottom: 10), child: CalendarEventTile(event: e)),
                  ],
                );
              },
              loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
              error: (e, st) => ErrorRetry(
                title: l10n.loadEventsFailed,
                error: e,
                onRetry: () => ref.invalidate(calendarEventsProvider(range)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime first;
  final int length;
  final bool showsBs;
  final AppDates dates;
  final List<CalendarEvent> events;
  final DateTime? selected;
  final ValueChanged<DateTime> onTap;

  const _MonthGrid({
    required this.first,
    required this.length,
    required this.showsBs,
    required this.dates,
    required this.events,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final leading = first.weekday % 7; // Sunday = 0
    final weeks = (leading + length + 6) ~/ 7;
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
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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
    if (index < 0 || index >= length) return const SizedBox(height: 52);
    final day = DateTime(first.year, first.month, first.day + index);
    final isSelected = day == selected;
    final isToday = day == today;
    final hasEvent = events.any((e) => e.overlaps(day, day));
    final color = isSelected ? Colors.white : (isSaturday ? AppColors.danger : AppColors.textPrimary);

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
            color: isSelected ? AppColors.navyBase : (isToday ? AppColors.tileAmber : null),
            borderRadius: BorderRadius.circular(12),
          ),
          // Shrinks rather than overflows when the phone uses a large text size.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dates.digits(showsBs ? index + 1 : day.day),
                  style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15),
                ),
                if (showsBs) Text('${day.day}', style: TextStyle(color: color.withValues(alpha: 0.6), fontSize: 10)),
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
