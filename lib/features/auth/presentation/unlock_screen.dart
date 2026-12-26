import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/brand.dart';
import '../../../core/security/app_lock.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../l10n/l10n.dart';
import '../application/auth_controller.dart';

/// Shown when the app is opened with the app lock on. The router moves on once it's unlocked.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  Future<void> _ask() async {
    if (_asking || !mounted) return;
    setState(() => _asking = true);
    await ref.read(appLockProvider.notifier).unlock(context.l10n.appLockReason);
    if (mounted) setState(() => _asking = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(gradient: AppColors.pageGradient),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              const BrandLogo(size: 104),
              const SizedBox(height: 20),
              const Text(Brand.appName, textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(l10n.appLocked, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _asking ? null : _ask,
                icon: const Icon(Icons.fingerprint_rounded),
                label: Text(l10n.unlock),
              ),
              const SizedBox(height: 8),
              // For someone who can't unlock: back to the password.
              TextButton(
                onPressed: _asking ? null : () => ref.read(authControllerProvider.notifier).signOut(),
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
