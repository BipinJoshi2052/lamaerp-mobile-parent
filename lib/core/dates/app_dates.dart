import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import '../storage/app_prefs.dart';
import 'bs_date.dart';

/// The user's date-format choice (Account > Settings), loaded from AppPrefs on first use.
final dateFormatProvider = StateNotifierProvider<DateFormatNotifier, DateFormatPref>((ref) => DateFormatNotifier());

class DateFormatNotifier extends StateNotifier<DateFormatPref> {
  DateFormatNotifier() : super(DateFormatPref.bikramSambatWithAd) {
    AppPrefs.dateFormat.then((v) {
      if (mounted) state = v;
    });
  }

  Future<void> set(DateFormatPref pref) async {
    state = pref;
    await AppPrefs.setDateFormat(pref);
  }
}

/// Every date the app shows goes through here so the date-format and language settings apply
/// everywhere.
final appDatesProvider = Provider<AppDates>(
  (ref) => AppDates(ref.watch(dateFormatProvider), ref.watch(appLanguageProvider)),
);

/// One month of whichever calendar the person uses.
class CalendarMonth {
  final DateTime first;
  final int length;
  final bool isBs;
  final String title;

  /// The AD months a Nepali month covers. Null for an AD month.
  final String? subtitle;
  const CalendarMonth({required this.first, required this.length, required this.isBs, required this.title, this.subtitle});

  DateTime get last => DateTime(first.year, first.month, first.day + length - 1);
}

const _adMonthsNe = [
  'जनवरी', 'फेब्रुअरी', 'मार्च', 'अप्रिल', 'मे', 'जुन',
  'जुलाई', 'अगस्ट', 'सेप्टेम्बर', 'अक्टोबर', 'नोभेम्बर', 'डिसेम्बर',
];

const _weekdaysShort = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const _weekdaysShortNe = ['आइत', 'सोम', 'मङ्गल', 'बुध', 'बिही', 'शुक्र', 'शनि'];

class AppDates {
  final DateFormatPref pref;
  final AppLanguage language;
  const AppDates(this.pref, [this.language = AppLanguage.english]);

  bool get showsBs => _showBs;

  /// Sunday first.
  List<String> get weekdaysShort => _nepali ? _weekdaysShortNe : _weekdaysShort;

  /// "Poush 2083".
  String bsMonth(BsDate d) => '${_bsMonth(d)} ${digits(d.year)}';

  bool get _showBs => pref == DateFormatPref.bikramSambatWithAd;
  bool get _nepali => language == AppLanguage.nepali;

  String _bsMonth(BsDate d) => (_nepali ? bsMonthNamesNe : bsMonthNames)[d.month - 1];

  /// Any number for display: Devanagari digits in Nepali, unchanged in English.
  String digits(Object value) {
    final s = '$value';
    return _nepali ? s.replaceAllMapped(RegExp('[0-9]'), (m) => '०१२३४५६७८९'[int.parse(m[0]!)]) : s;
  }

  /// "Rs. 12,500.00", grouped and rounded the way the portal shows money.
  String money(double amount, {String symbol = 'Rs.'}) {
    final value = digits(NumberFormat('#,##0.00', 'en_US').format(amount.abs()));
    return '${amount < 0 ? '-' : ''}$symbol $value';
  }

  /// The same without ".00" on whole amounts, for tight spaces.
  String moneyShort(double amount, {String symbol = 'Rs.'}) =>
      money(amount, symbol: symbol).replaceFirst(RegExp(r'\.(00|००)$'), '');

  /// The month [day] is in: a BS month when dates are shown in Bikram Sambat, else an AD one.
  CalendarMonth monthOf(DateTime day) {
    final bs = _showBs ? BsDate.fromAd(day) : null;
    final info = bs == null ? null : BsDate.monthInfo(bs.year, bs.month);
    if (bs == null || info == null) {
      final first = DateTime(day.year, day.month);
      return CalendarMonth(first: first, length: DateTime(day.year, day.month + 1, 0).day, isBs: false, title: adMonth(first));
    }
    final first = info.firstDay;
    final last = DateTime(first.year, first.month, first.day + info.length - 1);
    return CalendarMonth(
      first: first,
      length: info.length,
      isBs: true,
      title: bsMonth(bs),
      subtitle: '${adMonth(first)} - ${adMonth(last)}',
    );
  }

  /// "10 Poush 2083 (Dec 25, 2026)", or "Dec 25, 2026".
  String full(DateTime d) {
    final ad = _nepali ? digits('${d.day} ${_adMonthsNe[d.month - 1]} ${d.year}') : DateFormat.yMMMd('en_US').format(d);
    final bs = _showBs ? BsDate.fromAd(d) : null;
    return bs == null ? ad : '${digits(bs.day)} ${_bsMonth(bs)} ${digits(bs.year)} ($ad)';
  }

  /// "10 Poush 2083, 7:07 PM", or "Dec 25, 2026, 7:07 PM". Only the calendar the person chose, as a time
  /// has to fit on the same line.
  String withTime(DateTime d) {
    final bs = _showBs ? BsDate.fromAd(d) : null;
    final day = bs != null
        ? '${digits(bs.day)} ${_bsMonth(bs)} ${digits(bs.year)}'
        : _nepali
            ? digits('${d.day} ${_adMonthsNe[d.month - 1]} ${d.year}')
            : DateFormat.yMMMd('en_US').format(d);
    return '$day, ${digits(DateFormat('h:mm a', 'en_US').format(d))}';
  }

  /// "10 Poush", or "Dec 25". For tight spaces.
  String short(DateTime d) {
    final bs = _showBs ? BsDate.fromAd(d) : null;
    if (bs != null) return '${digits(bs.day)} ${_bsMonth(bs)}';
    return _nepali ? '${digits(d.day)} ${_adMonthsNe[d.month - 1]}' : DateFormat.MMMd('en_US').format(d);
  }

  /// ("10", "Poush"), or ("25", "Dec").
  (String, String) dayAndMonth(DateTime d) {
    final bs = _showBs ? BsDate.fromAd(d) : null;
    if (bs != null) return (digits(bs.day), _bsMonth(bs));
    return (digits(d.day), _nepali ? _adMonthsNe[d.month - 1] : DateFormat.MMM('en_US').format(d));
  }

  /// "December 2026".
  String adMonth(DateTime d) =>
      _nepali ? '${_adMonthsNe[d.month - 1]} ${digits(d.year)}' : DateFormat.yMMMM('en_US').format(d);

  /// The BS months an AD month covers, e.g. "Mangsir - Poush 2083". Null when showing AD only.
  String? bsMonthsIn(DateTime month) {
    if (!_showBs) return null;
    final first = BsDate.fromAd(DateTime(month.year, month.month, 1));
    final last = BsDate.fromAd(DateTime(month.year, month.month + 1, 0));
    if (first == null || last == null) return null;
    return first.year == last.year
        ? '${_bsMonth(first)} - ${_bsMonth(last)} ${digits(last.year)}'
        : '${_bsMonth(first)} ${digits(first.year)} - ${_bsMonth(last)} ${digits(last.year)}';
  }

  /// A calendar day for the API. Never convert a picked day with toUtc(): midnight in Nepal is
  /// 18:15 UTC on the day before, so the backend would store the previous date.
  static String toApiDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}T00:00:00Z';
  }
}
