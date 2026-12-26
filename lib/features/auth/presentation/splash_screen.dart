import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/config/brand.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../l10n/l10n.dart';

/// Shown only while AuthController.checkSession() is working out whether someone is signed in. The
/// router moves on by itself when that finishes.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(gradient: AppColors.pageGradient),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                const BrandLogo(size: 120),
                const SizedBox(height: 24),
                const Text(
                  Brand.appName,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, height: 1.2, fontWeight: FontWeight.w700),
                ),
                const Spacer(flex: 3),
                const SizedBox(height: 28, width: 28, child: CircularProgressIndicator(strokeWidth: 2.5)),
                const SizedBox(height: 36),
                Text(context.l10n.splashCredit, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
