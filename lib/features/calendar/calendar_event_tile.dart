import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../l10n/l10n.dart';
import 'calendar_event.dart';

class CalendarEventTile extends ConsumerWidget {
  final CalendarEvent event;
  const CalendarEventTile({super.key, required this.event});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final first = event.firstDay;
    final (day, monthName) = dates.dayAndMonth(first);
    final time = _time(context, event);
    return SoftCard(
      onTap: () => _showDetails(context, dates),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(16)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text(day, style: const TextStyle(fontSize: 20, height: 1.15, fontWeight: FontWeight.w600, color: AppColors.primary)),
                    Text(monthName, style: const TextStyle(fontSize: 14, height: 1.2, color: AppColors.primary)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: const TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w600)),
                Text(
                  first == event.lastDay
                      ? '${dates.weekdaysShort[first.weekday % 7]}, $time'
                      : '${dates.short(first)} - ${dates.short(event.lastDay)}',
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDetails(BuildContext context, AppDates dates) {
    final location = event.location?.trim() ?? '';
    final notes = event.notes?.trim() ?? '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(event.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 14),
              _DetailRow(
                icon: Icons.calendar_today_outlined,
                text: event.firstDay == event.lastDay
                    ? dates.full(event.firstDay)
                    : '${dates.full(event.firstDay)} - ${dates.full(event.lastDay)}',
              ),
              _DetailRow(icon: Icons.schedule_outlined, text: _time(context, event)),
              if (location.isNotEmpty) _DetailRow(icon: Icons.place_outlined, text: location),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(notes, style: const TextStyle(height: 1.5)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _time(BuildContext context, CalendarEvent event) {
    if (event.allDay) return context.l10n.allDay;
    final from = TimeOfDay.fromDateTime(event.start).format(context);
    final end = event.end;
    if (end == null || !end.isAfter(event.start)) return from;
    return '$from - ${TimeOfDay.fromDateTime(end).format(context)}';
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _DetailRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
