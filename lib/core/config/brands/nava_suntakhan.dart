import 'dart:ui';

/// Nava Suntakhan Academy.
class Brand {
  Brand._();

  static const String appName = 'Nava Suntakhan Academy';
  static const String schoolName = 'Nava Suntakhan Academy';
  static const String schoolNote = 'Estd. 2054, Suntakhan, Kathmandu';
  static const String logo = 'assets/brand/nava_suntakhan_logo.png';

  /// The two brand colours. Every lighter and darker shade is worked out from them (AppColors).
  static const Color primary = Color(0xFF076B38);
  static const Color accent = Color(0xFFEBA13A);

  /// Text and icons on top of [accent].
  static const Color onAccent = Color(0xFF3A2100);

  /// The school this app always signs in to. FIT is the test school: change it to the real school's
  /// code before release. Null brings back a school code box on the sign-in screen, for an app that
  /// serves many schools.
  static const String? schoolCode = 'FIT';

  /// false hides Nepali everywhere, along with the first screen, which exists to choose a language.
  static const bool nepaliLanguage = true;
}
