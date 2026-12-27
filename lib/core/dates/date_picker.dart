import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../config/feature_flags.dart';
import '../storage/app_prefs.dart';
import '../theme/app_colors.dart';
import '../widgets/month_switcher.dart';
import '../widgets/page_frame.dart';
import 'app_dates.dart';
import 'bs_date.dart';

/// Asks for a day. Use this for every date input. An app that offers Nepali gets a calendar that
/// can be switched between Bikram Sambat and AD; other apps get the phone's usual AD one. The
/// answer is always an AD day, which is what the server stores.
Future<DateTime?> pickDate(
  BuildContext context,
  WidgetRef ref, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  if (!ref.read(nepaliLanguageEnabledProvider)) {
    return showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);
  }
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _BsAdPicker(
      initial: DateUtils.dateOnly(initial),
      first: DateUtils.dateOnly(first),
      last: DateUtils.dateOnly(last),
    ),
  );
}

class _BsAdPicker extends ConsumerStatefulWidget {
  final DateTime initial, first, last;
  const _BsAdPicker({required this.initial, required this.first, required this.last});

  @override
  ConsumerState<_BsAdPicker> createState() => _BsAdPickerState();
}

class _BsAdPickerState extends ConsumerState<_BsAdPicker> {
  /// Opens on the calendar chosen in Profile. Switching here doesn't change that setting.
  late DateFormatPref _calendar = ref.read(dateFormatProvider);
  late DateTime _chosen = widget.initial;

  /// Any day in the month on screen.
  late DateTime _shown = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final dates = AppDates(_calendar, ref.watch(appLanguageProvider));
    final month = dates.monthOf(_shown);
    // Always with both calendars, whichever one is on screen.
    final chosen = AppDates(DateFormatPref.bikramSambatWithAd, dates.language).full(_chosen);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: AppColors.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(chosen, style: const TextStyle(fontSize: 18, height: 1.3, fontWeight: FontWeight.w600)),
              const SizedBox(height: 14),
              ChoiceBar<DateFormatPref>(
                options: [
                  (DateFormatPref.bikramSambatWithAd, l10n.calendarBs),
                  (DateFormatPref.adOnly, l10n.calendarAd),
                ],
                value: _calendar,
                onChanged: (c) => setState(() {
                  _calendar = c;
                  _shown = _chosen;
                }),
              ),
              const SizedBox(height: 12),
              MonthSwitcher(
                month: month,
                canGoBack: month.first.isAfter(widget.first),
                canGoForward: month.last.isBefore(widget.last),
                onChanged: (day) => setState(() => _shown = day),
              ),
              const SizedBox(height: 10),
              // The days have a fixed place each, so very large text stops growing here.
              MediaQuery.withClampedTextScaling(maxScaleFactor: 1.2, child: _days(dates, month)),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(material.cancelButtonLabel)),
                  TextButton(onPressed: () => Navigator.of(context).pop(_chosen), child: Text(material.okButtonLabel)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _days(AppDates dates, CalendarMonth month) {
    final blanks = month.first.weekday % 7; // Sunday first
    final weeks = ((blanks + month.length) / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            for (final name in dates.weekdaysShort)
              Expanded(
                child: Text(name, textAlign: TextAlign.center, maxLines: 1, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var i = week * 7 - blanks; i < week * 7 - blanks + 7; i++)
                Expanded(
                  child: i < 0 || i >= month.length
                      ? const SizedBox(height: 44)
                      : _day(dates, month, DateTime(month.first.year, month.first.month, month.first.day + i), i + 1),
                ),
            ],
          ),
      ],
    );
  }

  Widget _day(AppDates dates, CalendarMonth month, DateTime day, int number) {
    final allowed = !day.isBefore(widget.first) && !day.isAfter(widget.last);
    final chosen = DateUtils.isSameDay(day, _chosen);
    final today = DateUtils.isSameDay(day, DateTime.now());
    final other = month.isBs ? day.day : BsDate.fromAd(day)?.day;
    final color = chosen ? AppColors.onPrimary : (allowed ? AppColors.textPrimary : AppColors.textMuted.withValues(alpha: 0.5));
    return Semantics(
      button: true,
      enabled: allowed,
      selected: chosen,
      label: dates.full(day),
      excludeSemantics: true,
      onTap: allowed ? () => setState(() => _chosen = day) : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: allowed ? () => setState(() => _chosen = day) : null,
        child: Container(
          height: 44,
          margin: const EdgeInsets.all(1),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: chosen ? AppColors.primary : null,
            borderRadius: BorderRadius.circular(12),
            border: today && !chosen ? Border.all(color: AppColors.accent, width: 1.5) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(dates.digits(number), style: TextStyle(fontSize: 15, height: 1.2, fontWeight: FontWeight.w600, color: color)),
              if (other != null)
                Text(dates.digits(other), style: TextStyle(fontSize: 10, height: 1.2, color: chosen || !allowed ? color : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
