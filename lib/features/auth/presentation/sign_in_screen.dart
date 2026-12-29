import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_kind.dart';
import '../../../core/storage/app_prefs.dart';
import '../../../core/storage/startup_prefs.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../core/widgets/wizard_page.dart';
import '../../../l10n/l10n.dart';
import '../application/auth_controller.dart';
import 'role_screen.dart';

/// Email (or username) and password, then a code for accounts with two-factor sign-in on. The
/// router moves on by itself once the account is signed in.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  /// Only an app that serves many schools has to ask which one. The staff app does so on a page before this one.
  final _asksForSchool = AppInfo.schoolCode == null && !AppInfo.isStaff;

  final _schoolCtrl = TextEditingController();
  final _loginCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _role = StartupPrefs.role ?? SignInRole.parent;

  /// Whose last login to remember.
  late final _loginKey = AppInfo.isStaff ? 'staff' : _role.name;
  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  /// Set once the password is accepted and a second code is needed (see AuthController).
  String? _pendingFactor;

  @override
  void initState() {
    super.initState();
    AppPrefs.lastLogin(_loginKey).then((login) {
      if (login != null && mounted && _loginCtrl.text.isEmpty) _loginCtrl.text = login;
    });
    if (_asksForSchool) {
      AppPrefs.lastSchoolCode.then((code) {
        if (code != null && mounted && _schoolCtrl.text.isEmpty) _schoolCtrl.text = code;
      });
    }
  }

  @override
  void dispose() {
    _schoolCtrl.dispose();
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (_pendingFactor == null) {
      context.go(AppInfo.isStaff ? '/school' : '/role');
    } else {
      setState(() {
        _pendingFactor = null;
        _error = null;
        _codeCtrl.clear();
        _passwordCtrl.clear();
      });
    }
  }

  Future<void> _submit({bool resendCode = false}) async {
    if (_loading) return;
    final l10n = context.l10n;
    final sendsCode = _pendingFactor != null && !resendCode;
    final school = _schoolCtrl.text.trim();
    final problem = _asksForSchool && school.isEmpty
        ? l10n.enterSchoolCode
        : _loginCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty
            ? l10n.enterLoginAndPassword
            : sendsCode && _codeCtrl.text.trim().isEmpty
                ? l10n.enterVerificationCode
                : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = ref.read(authControllerProvider.notifier);
      if (_asksForSchool) {
        final schoolError = await auth.resolveTenant(school);
        if (schoolError != null) {
          if (mounted) setState(() => _error = schoolError);
          return;
        }
        await AppPrefs.setLastSchoolCode(school);
      }
      final login = _loginCtrl.text.trim();
      final outcome = await auth.signInWithPassword(
        login,
        _passwordCtrl.text,
        otp: sendsCode ? _codeCtrl.text.trim() : null,
      );
      final needsCode = outcome == AuthController.pendingEmailCode || outcome == AuthController.pendingAuthenticatorCode;
      if (outcome == null || needsCode) {
        // The password was right, so the phone may offer to save it. Asked before the fields leave the screen.
        if (_pendingFactor == null) TextInput.finishAutofillContext();
        // Once signed in, it is remembered for the kind of account it turned out to be.
        final key = outcome == null && !AppInfo.isStaff ? (StartupPrefs.role ?? _role).name : _loginKey;
        await AppPrefs.setLastLogin(key, login);
      }
      if (outcome == null || !mounted) return;
      setState(() {
        if (needsCode) {
          _pendingFactor = outcome;
          _codeCtrl.clear();
        } else {
          _error = outcome;
        }
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asksForCode = _pendingFactor != null;
    final error = _error;
    return WizardPage(
      step: 2,
      totalSteps: AppInfo.isStaff ? 2 : signInStepCount(_role),
      onBack: _back,
      actions: [
        LoadingButton(label: asksForCode ? l10n.verifyAndSignIn : l10n.signIn, loading: _loading, onPressed: _submit),
      ],
      children: [
        ...asksForCode ? _codeFields(l10n) : _passwordFields(l10n),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(error, style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  List<Widget> _passwordFields(AppLocalizations l10n) {
    final isStudent = _role == SignInRole.student;
    return [
      if (AppInfo.isStaff) const _ChosenSchool() else const BrandHeader(),
      const SizedBox(height: 22),
      if (ref.watch(authControllerProvider.select((s) => s.wasSignedOut)))
        Container(
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.warningBg, borderRadius: BorderRadius.circular(16)),
          child: Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.wasSignedOut, style: TextStyle(height: 1.4, color: AppColors.warning))),
              ],
            ),
          ),
        ),
      WizardTitle(
        title: AppInfo.isStaff ? l10n.signIn : (isStudent ? l10n.signInAsStudent : l10n.signInAsParent),
        subtitle: AppInfo.isStaff ? l10n.staffSignInHint : (isStudent ? l10n.signInStudentHint : l10n.signInParentHint),
      ),
      AutofillGroup(
        // Leaving this page must not offer to save a password that was never accepted (see _submit).
        onDisposeAction: AutofillContextAction.cancel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_asksForSchool) ...[
              _Label(l10n.schoolCode),
              TextField(
                controller: _schoolCtrl,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
            ],
            _Label(l10n.emailOrUsername),
            TextField(
              controller: _loginCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.username, AutofillHints.email],
            ),
            const SizedBox(height: 16),
            _Label(l10n.password),
            TextField(
              controller: _passwordCtrl,
              obscureText: _hidePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                suffixIcon: IconButton(
                  tooltip: _hidePassword ? l10n.showPassword : l10n.hidePassword,
                  icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _hidePassword = !_hidePassword),
                ),
              ),
            ),
          ],
        ),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: _loading ? null : () => context.push('/forgot-password', extra: _loginCtrl.text.trim()),
          child: Text(l10n.forgotPasswordQuestion),
        ),
      ),
    ];
  }

  List<Widget> _codeFields(AppLocalizations l10n) {
    final byEmail = _pendingFactor == AuthController.pendingEmailCode;
    return [
      WizardTitle(
        title: byEmail ? l10n.codeTitle : l10n.verificationCode,
        subtitle: byEmail ? l10n.emailCodeHint : l10n.authenticatorCodeHint,
      ),
      _Label(l10n.codeLabel),
      TextField(
        controller: _codeCtrl,
        autofocus: true,
        // An authenticator's recovery codes contain letters.
        keyboardType: byEmail ? TextInputType.number : TextInputType.text,
        autocorrect: false,
        autofillHints: const [AutofillHints.oneTimeCode],
        onSubmitted: (_) => _submit(),
        style: byEmail ? const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: 12) : null,
      ),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          TextButton(onPressed: _loading ? null : _back, child: Text(l10n.useAnotherAccount)),
          if (byEmail)
            TextButton(onPressed: _loading ? null : () => _submit(resendCode: true), child: Text(l10n.resendCode)),
        ],
      ),
    ];
  }
}

/// The school picked on the page before, in the staff app. Its name isn't known yet when the app was
/// restarted without internet.
class _ChosenSchool extends ConsumerWidget {
  const _ChosenSchool();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final school = ref.watch(authControllerProvider.select((s) => s.tenant));
    return SoftCard(
      child: Row(
        children: [
          SchoolLogo(url: school?.logoUrl, size: 48),
          const SizedBox(width: 12),
          Expanded(child: Text(school?.name ?? '', style: const TextStyle(fontSize: 16, height: 1.25, fontWeight: FontWeight.w600))),
          TextButton(onPressed: () => context.go('/school'), child: Text(context.l10n.changeSchool)),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      );
}
