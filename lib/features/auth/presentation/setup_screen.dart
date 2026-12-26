import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/app_dates.dart';
import '../../../core/security/app_lock.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../core/widgets/error_retry.dart';
import '../../../core/widgets/wizard_page.dart';
import '../../../l10n/l10n.dart';
import '../../account/alert_topics.dart';
import '../../add_child/add_child_screen.dart';
import '../../home/application/home_providers.dart';
import '../../home/presentation/person_avatar.dart';
import '../application/auth_controller.dart';

enum _Page { children, alerts, welcome }

/// Shown once after an account's first sign-in on this phone: the parent checks their children,
/// sees the alerts, and is welcomed in.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  late final bool _isStudent = ref.read(isStudentProvider);
  late _Page _page = _isStudent ? _Page.alerts : _Page.children;
  Timer? _timer;

  int get _totalSteps => _isStudent ? 3 : 4;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _finish() {
    setState(() => _page = _Page.welcome);
    // Long enough to read, then the router opens Home.
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) ref.read(authControllerProvider.notifier).completeSetup();
    });
  }

  void _somethingIsWrong() {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.somethingWrong),
        content: Text(l10n.somethingWrongBody),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.ok))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => switch (_page) {
        _Page.children => _children(context.l10n),
        _Page.alerts => _alerts(context.l10n),
        _Page.welcome => _Welcome(name: ref.watch(authControllerProvider).user?.name ?? ''),
      };

  Widget _children(AppLocalizations l10n) {
    final async = ref.watch(myChildrenProvider);
    final children = async.maybeWhen(data: (c) => c, orElse: () => null);
    final found = children != null && children.isNotEmpty;
    return WizardPage(
      step: 3,
      totalSteps: _totalSteps,
      actions: [
        ElevatedButton(
          onPressed: async.isLoading ? null : () => setState(() => _page = _Page.alerts),
          child: Text(found ? (children.length == 1 ? l10n.yesMyChild : l10n.yesMyChildren) : l10n.continueButton),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AddChildScreen())),
          child: Text(l10n.addChild),
        ),
        if (found) TextButton(onPressed: _somethingIsWrong, child: Text(l10n.somethingWrong)),
      ],
      children: [
        WizardTitle(
          title: found
              ? (children.length == 1 ? l10n.foundOneChild : l10n.foundChildren(ref.watch(appDatesProvider).digits(children.length)))
              : l10n.yourChildren,
          subtitle: found ? l10n.foundChildrenBody : null,
        ),
        ...async.when(
          data: (list) => [
            if (list.isEmpty) SoftCard(child: Text(l10n.noChildrenLinkedHelp, style: const TextStyle(height: 1.4))),
            for (final child in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SoftCard(
                  child: Row(
                    children: [
                      ChildAvatar(child: child, radius: 28),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(child.studentName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                            if (child.classSection.isNotEmpty)
                              Text(child.classSection, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: AppColors.successBg, shape: BoxShape.circle),
                        child: Icon(Icons.check_rounded, size: 18, color: AppColors.success),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          loading: () => [const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))],
          error: (e, st) => [
            ErrorRetry(title: l10n.loadChildrenFailed, error: e, onRetry: () => ref.invalidate(myChildrenProvider)),
          ],
        ),
      ],
    );
  }

  Widget _alerts(AppLocalizations l10n) {
    return WizardPage(
      step: _totalSteps,
      totalSteps: _totalSteps,
      onBack: _isStudent ? null : () => setState(() => _page = _Page.children),
      actions: [ElevatedButton(onPressed: _finish, child: Text(l10n.openTheApp))],
      children: [
        WizardTitle(title: l10n.alertsTitle, subtitle: l10n.alertsBody),
        const SoftCard(padding: EdgeInsets.zero, child: AlertTopics()),
        if (ref.watch(canLockProvider).maybeWhen(data: (v) => v, orElse: () => false)) ...[
          const SizedBox(height: 14),
          const SoftCard(padding: EdgeInsets.zero, child: AppLockSwitch()),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Welcome extends StatelessWidget {
  final String name;
  const _Welcome({required this.name});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(gradient: AppColors.brandGradient),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const BrandLogo(size: 104),
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.welcomeName(name.trim().split(RegExp(r'\s+')).first),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 32, height: 1.2, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
