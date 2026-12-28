import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/app_prefs.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/wizard_page.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/data/auth_models.dart';
import '../../l10n/l10n.dart';

/// Asks for the school code, then shows which school it is before going on.
class SchoolScreen extends ConsumerStatefulWidget {
  const SchoolScreen({super.key});

  @override
  ConsumerState<SchoolScreen> createState() => _SchoolScreenState();
}

class _SchoolScreenState extends ConsumerState<SchoolScreen> {
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  /// Set once the code was found. Null while the code is being typed.
  TenantInfo? _found;

  @override
  void initState() {
    super.initState();
    AppPrefs.lastSchoolCode.then((code) {
      if (code != null && mounted && _codeCtrl.text.isEmpty) _codeCtrl.text = code;
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    if (_loading) return;
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      setState(() => _error = context.l10n.enterSchoolCode);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await ref.read(authControllerProvider.notifier).resolveTenant(code);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
      _found = error == null ? ref.read(authControllerProvider).tenant : null;
    });
  }

  Future<void> _confirm() async {
    await AppPrefs.setLastSchoolCode(_codeCtrl.text.trim());
    if (mounted) context.go('/sign-in');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final found = _found, error = _error;
    if (found != null) {
      return WizardPage(
        step: 1,
        totalSteps: 2,
        onBack: () => setState(() => _found = null),
        actions: [
          ElevatedButton(onPressed: _confirm, child: Text(l10n.yesContinue)),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: () => setState(() => _found = null), child: Text(l10n.noChangeCode)),
        ],
        children: [
          WizardTitle(title: l10n.isThisYourSchool),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
            child: Column(
              children: [
                SchoolLogo(url: found.logoUrl, size: 112),
                const SizedBox(height: 14),
                Text(
                  found.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, height: 1.2, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return WizardPage(
      step: 1,
      totalSteps: 2,
      onBack: () => context.go('/welcome'),
      actions: [LoadingButton(label: l10n.findSchool, loading: _loading, onPressed: _find)],
      children: [
        WizardTitle(title: l10n.findYourSchool, subtitle: l10n.schoolCodeHelp),
        Text(l10n.schoolCode, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: _codeCtrl,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          onSubmitted: (_) => _find(),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 1),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(error, style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
            ),
          ),
        const SizedBox(height: 14),
        Text(l10n.schoolCodeOnce, style: TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }
}
