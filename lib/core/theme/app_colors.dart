import 'package:flutter/material.dart';

import '../config/brand.dart';

/// Every colour in the app, for the light and the dark look. The brand ones follow [Brand], so a
/// new school only sets two colours.
///
/// These are getters because they change with [isDark]. That is why nothing that uses one can be
/// `const`.
class AppColors {
  AppColors._();

  /// Set by the app itself when the look changes (main.dart), which then redraws everything.
  static bool isDark = false;

  static Color _pick(Color light, Color dark) => isDark ? dark : light;

  static final _hue = HSLColor.fromColor(Brand.primary).hue;
  static Color _tone(double saturation, double lightness) => HSLColor.fromAHSL(1, _hue, saturation, lightness).toColor();

  // Brand

  /// For words, icons and filled buttons. A dark green can't be read on a dark page, so the dark
  /// look uses a light one, with [onPrimary] dark to match.
  static Color get primary => _pick(Brand.primary, _primaryOnDark);
  static final _primaryOnDark = _tone(0.42, 0.66);
  static Color get onPrimary => _pick(Colors.white, const Color(0xFF0C1712));

  static const accent = Brand.accent;
  static const onAccent = Brand.onAccent;

  // Pages

  /// Cards, sheets, fields and the bottom bar.
  static Color get surface => _pick(Colors.white, _surfaceDark);
  static final _surfaceDark = _tone(0.16, 0.13);

  static Color get pageTop => _pick(_pageTopLight, _pageTopDark);
  static final _pageTopLight = _tone(0.42, 0.79), _pageTopDark = _tone(0.32, 0.15);
  static Color get primaryTint => _pick(_tintLight, _tintDark);
  static final _tintLight = _tone(0.44, 0.90), _tintDark = _tone(0.26, 0.20);
  static Color get page => _pick(_pageLight, _pageDark);
  static final _pageLight = _tone(0.20, 0.96), _pageDark = _tone(0.18, 0.075);
  static Color get segment => _pick(_segmentLight, _segmentDark);
  static final _segmentLight = _tone(0.26, 0.86), _segmentDark = _tone(0.16, 0.17);

  /// The chosen part of a [segment] bar.
  static Color get segmentOn => _pick(Colors.white, _segmentOnDark);
  static final _segmentOnDark = _tone(0.16, 0.28);

  /// Behind white words, in both looks.
  static final brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color.lerp(Brand.primary, Colors.white, 0.06)!, Brand.primary, _deepBrand],
    stops: const [0.0, 0.55, 1.0],
  );
  static final _deepBrand = Color.lerp(Brand.primary, Colors.black, 0.4)!;

  /// Labels on [brandGradient].
  static const onHeroLabel = Color(0xFFFFE3AE);

  /// Behind the sign-in screens and page headers: brand colour at the top, fading into the page.
  static LinearGradient get pageGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark ? [pageTop, page, page] : [pageTop, primaryTint, page],
        stops: const [0.0, 0.18, 0.4],
      );

  static Color get shadow => _pick(_deepBrand.withValues(alpha: 0.10), Colors.black.withValues(alpha: 0.25));
  static Color get dockShadow => _pick(_deepBrand.withValues(alpha: 0.24), Colors.black.withValues(alpha: 0.5));

  // Words

  static Color get textPrimary => _pick(const Color(0xFF13211A), const Color(0xFFEAF2ED));
  static Color get textSecondary => _pick(const Color(0xFF4B5D53), const Color(0xFFB4C4BB));
  static Color get textMuted => _pick(const Color(0xFF63756B), const Color(0xFF94A69B));
  static Color get border => _pick(const Color(0xFFE3EBE6), const Color(0xFF2E3D35));
  static Color get fieldBorder => _pick(const Color(0xFF76877D), const Color(0xFF7C8F84));

  // Meaning

  static Color get success => _pick(const Color(0xFF1F7A4D), const Color(0xFF7FD6A6));
  static Color get successBg => _pick(const Color(0xFFE3F4EA), const Color(0xFF1C3A2A));
  static Color get danger => _pick(const Color(0xFFC81D23), const Color(0xFFFF9A98));
  static Color get dangerBg => _pick(const Color(0xFFFEE2E2), const Color(0xFF4A2022));
  static Color get warning => _pick(const Color(0xFF8A4704), const Color(0xFFF6BE6A));
  static Color get warningBg => _pick(const Color(0xFFFFE9C7), const Color(0xFF44300F));
  static Color get info => _pick(const Color(0xFF1A5BA6), const Color(0xFF9CC8FA));
  static Color get infoBg => _pick(const Color(0xFFDCEBFC), const Color(0xFF1B3350));

  /// Words and signs on a solid [danger] background.
  static Color get onDanger => _pick(Colors.white, const Color(0xFF3A0A0B));

  /// Soft backgrounds behind small icons.
  static Color get tileGreen => _pick(const Color(0xFFDDF3E6), const Color(0xFF1C3A2A));
  static Color get tileBlue => _pick(const Color(0xFFDCEBFC), const Color(0xFF1B3350));
  static Color get tilePurple => _pick(const Color(0xFFEEE4FB), const Color(0xFF35264D));
  static Color get tileAmber => _pick(const Color(0xFFFFEBCB), const Color(0xFF44300F));
  static Color get tileRed => _pick(const Color(0xFFFDE1EB), const Color(0xFF4B2233));
  static Color get tileGray => _pick(const Color(0xFFE6ECE8), const Color(0xFF2A3630));
}

/// One child's colour, the same on every page, so a parent can tell their children apart at a
/// glance. These don't follow the brand.
class ChildColors {
  /// [main] for clothes and strong marks, [text] for words, [tint] for backgrounds, [bar] for charts.
  final Color main, text, tint, bar;
  const ChildColors._(this.main, this.text, this.tint, this.bar);

  static const _light = [
    ChildColors._(Color(0xFF2374CE), Color(0xFF1A5BA6), Color(0xFFDCEBFC), Color(0xFF86B7EE)),
    ChildColors._(Color(0xFFE0588A), Color(0xFFB02C60), Color(0xFFFDE1EB), Color(0xFFF79ABA)),
    ChildColors._(Color(0xFF8A55D0), Color(0xFF6A38AE), Color(0xFFEEE4FB), Color(0xFFBD9CEB)),
    ChildColors._(Color(0xFF14908F), Color(0xFF0B6766), Color(0xFFD9F2F1), Color(0xFF7CCFCD)),
    ChildColors._(Color(0xFFCB6A12), Color(0xFF8F4608), Color(0xFFFFE8CF), Color(0xFFF0AE6C)),
  ];

  static const _dark = [
    ChildColors._(Color(0xFF2374CE), Color(0xFF9CC8FA), Color(0xFF1B3350), Color(0xFF6EA6E6)),
    ChildColors._(Color(0xFFE0588A), Color(0xFFFFAFCB), Color(0xFF4B2233), Color(0xFFE886A9)),
    ChildColors._(Color(0xFF8A55D0), Color(0xFFD3BBF7), Color(0xFF35264D), Color(0xFFAE8AE2)),
    ChildColors._(Color(0xFF14908F), Color(0xFF90DEDC), Color(0xFF143B3B), Color(0xFF63BDBB)),
    ChildColors._(Color(0xFFCB6A12), Color(0xFFFFC48A), Color(0xFF472B11), Color(0xFFE09B57)),
  ];

  /// By the child's place in the parent's list. Starts again after the fifth.
  static ChildColors at(int index) {
    final all = AppColors.isDark ? _dark : _light;
    return all[index < 0 ? 0 : index % all.length];
  }
}
