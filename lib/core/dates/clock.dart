import 'package:flutter/material.dart';

import 'app_dates.dart';

/// Minutes after midnight for times the school typed: "10:15", "10:15:00", "2:10 PM". Null when it
/// isn't a time.
int? clockMinutes(String? text) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([AaPp][Mm])?$').firstMatch(text?.trim() ?? '');
  if (m == null) return null;
  var hour = int.parse(m[1]!);
  final minute = int.parse(m[2]!);
  final half = m[3]?.toLowerCase();
  if (half != null) {
    if (hour < 1 || hour > 12) return null;
    hour = hour % 12 + (half == 'pm' ? 12 : 0);
  }
  return hour > 23 || minute > 59 ? null : hour * 60 + minute;
}

/// The time the way the phone shows times, or the school's own words when it isn't a plain time.
String formatClock(BuildContext context, AppDates dates, String text) {
  final minutes = clockMinutes(text);
  if (minutes == null) return dates.digits(text);
  return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
}
