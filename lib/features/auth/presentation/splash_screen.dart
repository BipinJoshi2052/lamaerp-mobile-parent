import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';

/// Page 1 of the design — shown only while AuthController.checkSession() is resolving
/// (AuthStatus.checking). The router redirects away the instant that finishes, so this never
/// needs its own "Get started" tap handler; it's a loading backdrop, not an interactive screen.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.navyGradient),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                child: const Icon(Icons.bookmark, color: AppColors.navyBase, size: 44),
              ),
              const SizedBox(height: 24),
              const Text('Lama School',
                  style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(context.l10n.splashTagline,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 15)),
              const Spacer(flex: 4),
              const SizedBox(
                height: 28,
                width: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(AppColors.accent)),
              ),
              const SizedBox(height: 40),
              Text(context.l10n.splashCredit,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12)),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
