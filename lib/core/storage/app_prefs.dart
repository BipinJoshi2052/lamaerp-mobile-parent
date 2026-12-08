import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { english, nepali }

enum DateFormatPref { bikramSambatWithAd, adOnly }

/// Small per-device, non-secret settings. These are local-only in v1 (not yet synced to the
/// backend's UserPreference store) — language/date-format are read by the UI, not sent with
/// requests, until that sync exists.
class AppPrefs {
  AppPrefs._();

  static const _kLastSchoolCode = 'last_school_code';
  static const _kLanguage = 'language';
  static const _kDateFormat = 'date_format';
  static const _kOnboardingSeen = 'onboarding_seen';

  static Future<String?> get lastSchoolCode async =>
      (await SharedPreferences.getInstance()).getString(_kLastSchoolCode);

  static Future<void> setLastSchoolCode(String code) async =>
      (await SharedPreferences.getInstance()).setString(_kLastSchoolCode, code);

  static Future<AppLanguage> get language async {
    final raw = (await SharedPreferences.getInstance()).getString(_kLanguage);
    return raw == 'ne' ? AppLanguage.nepali : AppLanguage.english;
  }

  static Future<void> setLanguage(AppLanguage lang) async =>
      (await SharedPreferences.getInstance()).setString(_kLanguage, lang == AppLanguage.nepali ? 'ne' : 'en');

  static Future<DateFormatPref> get dateFormat async {
    final raw = (await SharedPreferences.getInstance()).getString(_kDateFormat);
    return raw == 'ad' ? DateFormatPref.adOnly : DateFormatPref.bikramSambatWithAd;
  }

  static Future<void> setDateFormat(DateFormatPref pref) async => (await SharedPreferences.getInstance())
      .setString(_kDateFormat, pref == DateFormatPref.adOnly ? 'ad' : 'bs');

  static Future<bool> get onboardingSeen async =>
      (await SharedPreferences.getInstance()).getBool(_kOnboardingSeen) ?? false;

  static Future<void> setOnboardingSeen() async =>
      (await SharedPreferences.getInstance()).setBool(_kOnboardingSeen, true);
}
