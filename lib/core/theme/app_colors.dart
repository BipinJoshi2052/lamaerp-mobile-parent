import 'package:flutter/material.dart';

/// Matches the LamaERP web portal's own auth palette exactly — see
/// frontend/platform/src/pages/auth/authStyles.ts (AUTH_BACKDROP_STYLE) in the main repo. Keeping
/// these in sync means the mobile app's splash/sign-in screens look like one product with the web
/// admin portal, not a reskin.
class AppColors {
  AppColors._();

  static const navyDeep = Color(0xFF1A2740);
  static const navyBase = Color(0xFF273759);
  static const navyLight = Color(0xFF3D5480);

  static const accent = Color(0xFFF5A623);
  static const accentDark = Color(0xFFD98E0F);

  static const success = Color(0xFF16A34A);
  static const successBg = Color(0xFFDCFCE7);
  static const danger = Color(0xFFDC2626);
  static const dangerBg = Color(0xFFFEE2E2);
  static const warning = Color(0xFFCA8A04);
  static const warningBg = Color(0xFFFEF3C7);
  static const info = Color(0xFF2563EB);
  static const infoBg = Color(0xFFDBEAFE);

  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF6B7280);
  static const textMuted = Color(0xFF9CA3AF);
  static const border = Color(0xFFE5E7EB);
  static const surfaceMuted = Color(0xFFF3F4F6);

  static const navyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyLight, navyBase, navyDeep],
    stops: [0.0, 0.55, 1.0],
  );

  /// Soft pastel backgrounds used for the quick-action tile icons on Home/Menu — each a toned-down
  /// version of a semantic color so the grid reads as organized categories, not a flat icon list.
  static const tileGreen = Color(0xFFD1FAE5);
  static const tileBlue = Color(0xFFDCEAFB);
  static const tilePurple = Color(0xFFEDE4FB);
  static const tileAmber = Color(0xFFFCEFD2);
  static const tileRed = Color(0xFFFBDADA);
  static const tileGray = Color(0xFFE5E7EB);
}
