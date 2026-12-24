import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/dates/app_dates.dart';
import 'package:lamaerp_mobile_parent/core/dates/bs_date.dart';
import 'package:lamaerp_mobile_parent/core/storage/app_prefs.dart';

void main() {
  String bs(DateTime d) {
    final b = BsDate.fromAd(d)!;
    return '${b.year}-${b.month}-${b.day}';
  }

  test('BS new years match the published calendar', () {
    expect(bs(DateTime(2024, 4, 13)), '2081-1-1');
    expect(bs(DateTime(2025, 4, 14)), '2082-1-1');
    expect(bs(DateTime(2026, 4, 14)), '2083-1-1');
    expect(bs(DateTime(2026, 4, 13)), '2082-12-30');
  });

  test('BS month start and length agree with day conversion', () {
    final poush = BsDate.monthInfo(2083, 9)!;
    expect(bs(poush.firstDay), '2083-9-1');
    expect(bs(DateTime(poush.firstDay.year, poush.firstDay.month, poush.firstDay.day + poush.length)), '2083-10-1');
    expect(BsDate.monthInfo(2091, 1), isNull);
  });

  test('dates outside the table fall back to AD', () {
    expect(BsDate.fromAd(DateTime(1940)), isNull);
    expect(BsDate.fromAd(DateTime(2100)), isNull);
    expect(const AppDates(DateFormatPref.bikramSambatWithAd).full(DateTime(2100, 1, 2)), 'Jan 2, 2100');
  });

  test('a picked day is sent to the API as that same day', () {
    // Midnight local time, which is what the date picker returns.
    expect(AppDates.toApiDate(DateTime(2026, 12, 28)), '2026-12-28T00:00:00Z');
    expect(AppDates.toApiDate(DateTime(2026, 1, 5, 23, 59)), '2026-01-05T00:00:00Z');
  });

  test('the date-format setting changes the output', () {
    final day = DateTime(2026, 4, 14);
    expect(const AppDates(DateFormatPref.bikramSambatWithAd).full(day), '1 Baisakh 2083 (Apr 14, 2026)');
    expect(const AppDates(DateFormatPref.adOnly).full(day), 'Apr 14, 2026');
  });

  test('Nepali dates use Nepali months and digits', () {
    final day = DateTime(2026, 4, 14);
    const both = AppDates(DateFormatPref.bikramSambatWithAd, AppLanguage.nepali);
    expect(both.full(day), '१ बैशाख २०८३ (१४ अप्रिल २०२६)');
    expect(both.short(day), '१ बैशाख');
    expect(const AppDates(DateFormatPref.adOnly, AppLanguage.nepali).full(day), '१४ अप्रिल २०२६');
  });
}
