import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import 'calendar_event.dart';

class CalendarEventTile extends ConsumerWidget {
  final CalendarEvent event;
  const CalendarEventTile({super.key, required this.event});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final days = event.firstDay == event.lastDay
        ? dates.short(event.firstDay)
        : '${dates.short(event.firstDay)} - ${dates.short(event.lastDay)}';
    return Card(
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: AppColors.tileGreen, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.event_outlined, color: AppColors.success, size: 20),
        ),
        title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('$days · ${_time(context, event)}'),
        onTap: () => _showDetails(context, dates),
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
              Text(event.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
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
