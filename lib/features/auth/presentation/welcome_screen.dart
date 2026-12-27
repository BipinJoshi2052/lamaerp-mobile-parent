import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/storage/app_prefs.dart';
import '../../../core/storage/startup_prefs.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../core/widgets/school_scene.dart';
import '../../../core/widgets/wizard_page.dart';
import '../../../l10n/l10n.dart';

/// The first screen, where the language is chosen. Skipped when Nepali is switched off, since then
/// there is nothing to choose.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = ref.watch(appLanguageProvider);
    void choose(AppLanguage value) => ref.read(savedLanguageProvider.notifier).set(value);

    return WizardPage(
      fillHeight: true,
      actions: [
        ElevatedButton(
          onPressed: () async {
            await StartupPrefs.setWelcomeSeen();
            if (context.mounted) context.go('/role');
          },
          child: Text(l10n.getStarted),
        ),
      ],
      children: [
        const SizedBox(height: 8),
        const BrandHeader(),
        const SizedBox(height: 10),
        // The picture gets the room that is left, so the languages are in view without scrolling.
        // Being positioned, it doesn't ask for any height itself.
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 110),
            child: Stack(
              children: [Positioned.fill(child: Center(child: SchoolScene(semanticLabel: l10n.schoolPicture)))],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.welcomeTitle,
          style: const TextStyle(fontSize: 32, height: 1.2, fontWeight: FontWeight.w600, letterSpacing: -0.5),
        ),
        const SizedBox(height: 8),
        Text(l10n.welcomeBody, style: TextStyle(fontSize: 16, height: 1.4, color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        Text(l10n.chooseLanguage, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        // Each language is written in its own script, so it can be found from either one.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _LanguageCard(
                  name: 'English',
                  note: 'Dates in BS and AD',
                  selected: language == AppLanguage.english,
                  onTap: () => choose(AppLanguage.english),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LanguageCard(
                  name: 'नेपाली',
                  note: 'मिति वि.सं. र ई.सं. मा',
                  selected: language == AppLanguage.nepali,
                  onTap: () => choose(AppLanguage.nepali),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final String name, note;
  final bool selected;
  final VoidCallback onTap;
  const _LanguageCard({required this.name, required this.note, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: SoftCard(
        selected: selected,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(note, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
