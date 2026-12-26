import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/feature_flags.dart';
import '../../../core/storage/startup_prefs.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../core/widgets/cartoon_face.dart';
import '../../../core/widgets/wizard_page.dart';
import '../../../l10n/l10n.dart';

/// Steps shown on the progress line: account, sign in, children (parents only), alerts.
int signInStepCount(SignInRole role) => role == SignInRole.student ? 3 : 4;

class RoleScreen extends ConsumerStatefulWidget {
  const RoleScreen({super.key});

  @override
  ConsumerState<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends ConsumerState<RoleScreen> {
  SignInRole _role = StartupPrefs.role ?? SignInRole.parent;

  Future<void> _continue() async {
    await StartupPrefs.setRole(_role);
    if (mounted) context.go('/sign-in');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return WizardPage(
      step: 1,
      totalSteps: signInStepCount(_role),
      // Without a language to choose there is no screen before this one.
      onBack: ref.watch(nepaliLanguageEnabledProvider) ? () => context.go('/welcome') : null,
      actions: [ElevatedButton(onPressed: _continue, child: Text(l10n.continueButton))],
      children: [
        WizardTitle(title: l10n.roleTitle),
        _RoleCard(
          face: CartoonFace.mother,
          clothes: AppColors.primary,
          background: AppColors.primaryTint,
          title: l10n.roleParent,
          body: l10n.roleParentBody,
          selected: _role == SignInRole.parent,
          onTap: () => setState(() => _role = SignInRole.parent),
        ),
        const SizedBox(height: 14),
        _RoleCard(
          face: CartoonFace.boy,
          clothes: ChildColors.at(0).main,
          background: ChildColors.at(0).tint,
          title: l10n.roleStudent,
          body: l10n.roleStudentBody,
          selected: _role == SignInRole.student,
          onTap: () => setState(() => _role = SignInRole.student),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  final CartoonFace face;
  final Color clothes, background;
  final String title, body;
  final bool selected;
  final VoidCallback onTap;
  const _RoleCard({
    required this.face,
    required this.clothes,
    required this.background,
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: SoftCard(
        selected: selected,
        onTap: onTap,
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            ClipOval(child: CartoonFaceView(face: face, clothes: clothes, background: background, size: 72)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(body, style: const TextStyle(fontSize: 14, height: 1.35, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.primary : AppColors.fieldBorder,
            ),
          ],
        ),
      ),
    );
  }
}
