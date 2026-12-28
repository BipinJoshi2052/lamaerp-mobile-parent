import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_kind.dart';
import '../../core/config/feature_flags.dart';
import '../../core/storage/startup_prefs.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/language_picker.dart';
import '../../core/widgets/wizard_page.dart';
import '../../l10n/l10n.dart';
import 'classroom_scene.dart';

/// The staff app's first screen. No school is known yet, so it carries no school's name.
class StaffWelcomeScreen extends ConsumerWidget {
  const StaffWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return WizardPage(
      fillHeight: true,
      actions: [
        ElevatedButton(
          onPressed: () async {
            await StartupPrefs.setWelcomeSeen();
            if (context.mounted) context.go('/school');
          },
          child: Text(l10n.getStarted),
        ),
      ],
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            const AppMark(size: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppInfo.name, style: const TextStyle(fontSize: 20, height: 1.2, fontWeight: FontWeight.w700)),
                  Text(l10n.staffAppNote, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        if (ref.watch(nepaliLanguageEnabledProvider)) const Align(alignment: Alignment.centerRight, child: LanguagePicker()),
        // The picture gets the room that is left over, as on the family app's first screen.
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 130),
            child: Stack(
              children: [Positioned.fill(child: Center(child: ClassroomScene(semanticLabel: l10n.classroomPicture)))],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.staffWelcomeTitle,
          style: const TextStyle(fontSize: 32, height: 1.2, fontWeight: FontWeight.w600, letterSpacing: -0.5),
        ),
        const SizedBox(height: 8),
        Text(l10n.staffWelcomeBody, style: TextStyle(fontSize: 16, height: 1.4, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
      ],
    );
  }
}
