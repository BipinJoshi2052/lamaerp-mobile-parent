import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { english, nepali }

/// Whether the app looks light or dark.
enum LookPref { sameAsPhone, light, dark }

enum DateFormatPref { bikramSambatWithAd, adOnly }

/// Small per-device, non-secret settings. These are local-only in v1 (not yet synced to the
/// backend's UserPreference store) — language/date-format are read by the UI, not sent with
/// requests, until that sync exists.
class AppPrefs {
  AppPrefs._();

  static const _kLastSchoolCode = 'last_school_code';
  static const _kLastLogin = 'last_login_';
  static const _kLanguage = 'language';
  static const _kDateFormat = 'date_format';
  static const _kWelcomeSeen = 'welcome_seen';
  static const _kSignInRole = 'sign_in_role';
  static const _kLook = 'look';
  static const _kAppLock = 'app_lock';
  static const _kSetupDone = 'setup_done_';

  static Future<String?> get lastSchoolCode async =>
      (await SharedPreferences.getInstance()).getString(_kLastSchoolCode);

  static Future<void> setLastSchoolCode(String code) async =>
      (await SharedPreferences.getInstance()).setString(_kLastSchoolCode, code);

  /// The email or username last used on this phone. Kept apart for "parent" and "student", because a
  /// family may share one phone. The password is never kept here: the phone's own password manager does that.
  static Future<String?> lastLogin(String role) async =>
      (await SharedPreferences.getInstance()).getString('$_kLastLogin$role');

  static Future<void> setLastLogin(String role, String login) async =>
      (await SharedPreferences.getInstance()).setString('$_kLastLogin$role', login);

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

  static Future<bool> get welcomeSeen async => (await SharedPreferences.getInstance()).getBool(_kWelcomeSeen) ?? false;

  static Future<void> setWelcomeSeen() async => (await SharedPreferences.getInstance()).setBool(_kWelcomeSeen, true);

  static Future<String?> get signInRole async => (await SharedPreferences.getInstance()).getString(_kSignInRole);

  static Future<void> setSignInRole(String role) async =>
      (await SharedPreferences.getInstance()).setString(_kSignInRole, role);

  static Future<void> clearSignInRole() async => (await SharedPreferences.getInstance()).remove(_kSignInRole);

  static Future<LookPref> get look async {
    final raw = (await SharedPreferences.getInstance()).getString(_kLook);
    return LookPref.values.firstWhere((l) => l.name == raw, orElse: () => LookPref.sameAsPhone);
  }

  static Future<void> setLook(LookPref look) async => (await SharedPreferences.getInstance()).setString(_kLook, look.name);

  static Future<bool> get appLock async => (await SharedPreferences.getInstance()).getBool(_kAppLock) ?? false;

  static Future<void> setAppLock(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(_kAppLock, value);

  /// Whether this account has been through the pages shown after its first sign-in on this phone.
  static Future<bool> isSetupDone(String userId) async =>
      (await SharedPreferences.getInstance()).getBool('$_kSetupDone$userId') ?? false;

  static Future<void> setSetupDone(String userId) async =>
      (await SharedPreferences.getInstance()).setBool('$_kSetupDone$userId', true);
}
