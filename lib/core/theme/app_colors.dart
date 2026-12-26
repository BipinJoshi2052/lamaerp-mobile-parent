import 'package:flutter/material.dart';

import '../config/brand.dart';

/// Every colour in the app. The brand ones follow [Brand], so a new school only sets two colours.
class AppColors {
  AppColors._();

  static const primary = Brand.primary;
  static const accent = Brand.accent;
  static const onAccent = Brand.onAccent;

  static final primaryLight = Color.lerp(primary, Colors.white, 0.06)!;
  static final primaryDark = Color.lerp(primary, Colors.black, 0.4)!;

  /// Pale versions of the brand colour, from strongest to faintest.
  static final pageTop = _pale(0.42, 0.79);
  static final primaryTint = _pale(0.44, 0.90);
  static final page = _pale(0.20, 0.96);
  static final segment = _pale(0.26, 0.86);

  static final brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary, primaryDark],
    stops: const [0.0, 0.55, 1.0],
  );

  static final buttonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryLight, primary],
  );

  /// Behind the sign-in screens and page headers: brand colour at the top, fading into the page.
  static final pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [pageTop, primaryTint, page],
    stops: const [0.0, 0.18, 0.4],
  );

  static final shadow = primaryDark.withValues(alpha: 0.10);
  static final dockShadow = primaryDark.withValues(alpha: 0.24);

  /// Labels on [brandGradient].
  static const onHeroLabel = Color(0xFFFFE3AE);

  static const accentDark = Color(0xFFB5670A);

  static const success = Color(0xFF1F7A4D);
  static const successBg = Color(0xFFE3F4EA);
  static const danger = Color(0xFFD61F26);
  static const dangerBg = Color(0xFFFEE2E2);
  static const warning = Color(0xFF8A4704);
  static const warningBg = Color(0xFFFFE9C7);
  static const info = Color(0xFF1A5BA6);
  static const infoBg = Color(0xFFDCEBFC);

  static const textPrimary = Color(0xFF13211A);
  static const textSecondary = Color(0xFF4B5D53);
  static const textMuted = Color(0xFF63756B);
  static const border = Color(0xFFE3EBE6);
  static const fieldBorder = Color(0xFF76877D);

  /// Soft backgrounds behind small icons.
  static const tileGreen = Color(0xFFDDF3E6);
  static const tileBlue = Color(0xFFDCEBFC);
  static const tilePurple = Color(0xFFEEE4FB);
  static const tileAmber = Color(0xFFFFEBCB);
  static const tileRed = Color(0xFFFDE1EB);
  static const tileGray = Color(0xFFE6ECE8);

  static Color _pale(double saturation, double lightness) =>
      HSLColor.fromAHSL(1, HSLColor.fromColor(primary).hue, saturation, lightness).toColor();
}

/// One child's colour, the same on every page, so a parent can tell their children apart at a
/// glance. These don't follow the brand.
class ChildColors {
  /// [main] for clothes and strong marks, [text] for words, [tint] for backgrounds, [bar] for charts.
  final Color main, text, tint, bar;
  const ChildColors._(this.main, this.text, this.tint, this.bar);

  static const _all = [
    ChildColors._(Color(0xFF2374CE), Color(0xFF1A5BA6), Color(0xFFDCEBFC), Color(0xFF86B7EE)),
    ChildColors._(Color(0xFFE0588A), Color(0xFFB02C60), Color(0xFFFDE1EB), Color(0xFFF79ABA)),
    ChildColors._(Color(0xFF8A55D0), Color(0xFF6A38AE), Color(0xFFEEE4FB), Color(0xFFBD9CEB)),
    ChildColors._(Color(0xFF14908F), Color(0xFF0B6766), Color(0xFFD9F2F1), Color(0xFF7CCFCD)),
    ChildColors._(Color(0xFFCB6A12), Color(0xFF8F4608), Color(0xFFFFE8CF), Color(0xFFF0AE6C)),
  ];

  /// By the child's place in the parent's list. Starts again after the fifth.
  static ChildColors at(int index) => _all[index < 0 ? 0 : index % _all.length];
}
