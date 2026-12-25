import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/storage/app_prefs.dart';
import '../../../core/storage/onboarding_flag.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';

class _Slide {
  final IconData icon;
  final Color iconBg;
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) subtitle;
  const _Slide(this.icon, this.iconBg, this.title, this.subtitle);
}

final _slides = [
  _Slide(Icons.fact_check, AppColors.tileGreen, (l) => l.onboardingTitle1, (l) => l.onboardingBody1),
  _Slide(Icons.menu_book, AppColors.tileBlue, (l) => l.onboardingTitle2, (l) => l.onboardingBody2),
  _Slide(Icons.family_restroom, AppColors.tilePurple, (l) => l.onboardingTitle3, (l) => l.onboardingBody3),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  Future<void> _finish() async {
    await AppPrefs.setOnboardingSeen();
    OnboardingFlag.seen = true;
    if (mounted) context.go('/sign-in');
  }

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
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final s = _slides[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: Container(
                              width: 72, height: 72,
                              decoration: BoxDecoration(color: s.iconBg, borderRadius: BorderRadius.circular(18)),
                              child: Icon(s.icon, color: AppColors.navyBase, size: 36),
                            ),
                          ),
                          const SizedBox(height: 40),
                          Text(s.title(context.l10n), textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, height: 1.2)),
                          const SizedBox(height: 16),
                          Text(s.subtitle(context.l10n), textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 15, height: 1.5)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _index ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _index ? AppColors.accent : Colors.white.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: _finish,
                      child: Text(context.l10n.skip, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 160,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: AppColors.navyDeep),
                        onPressed: () {
                          if (_index == _slides.length - 1) {
                            _finish();
                          } else {
                            _controller.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
                          }
                        },
                        child: Text(_index == _slides.length - 1 ? context.l10n.getStarted : context.l10n.next),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
