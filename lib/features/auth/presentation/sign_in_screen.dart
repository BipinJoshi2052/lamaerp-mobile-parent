import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/feature_flags.dart';
import '../../../core/network/api_config.dart';
import '../../../core/storage/app_prefs.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../l10n/l10n.dart';
import '../application/auth_controller.dart';

/// Single-screen sign-in: school code first, then (once resolved) email + password revealed in
/// place below it. Replaces the old two-step code→email-code-request / separate password-screen
/// flow — a password is the primary (only, for now) method; forcing an email code on every sign-in
/// wasn't worth the extra round-trip for most users. The email-code backend endpoints are still
/// there if this needs to come back as an alternate method later, just not wired into this screen.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _codeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _obscure = true;
  bool _resolved = false;
  bool _loading = false;
  String? _codeError;
  String? _signInError;
  // Set once the password is accepted and a second code is needed (see AuthController's constants).
  String? _pendingFactor;

  @override
  void initState() {
    super.initState();
    AppPrefs.lastSchoolCode.then((c) {
      if (c != null && mounted) _codeCtrl.text = c;
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final code = _codeCtrl.text.trim();
    setState(() => _codeError = code.isEmpty ? context.l10n.enterSchoolCode : null);
    if (_codeError != null) return;

    final notifier = ref.read(authControllerProvider.notifier);
    setState(() => _loading = true);
    try {
      final error = await notifier.resolveTenant(code);
      if (error != null) {
        if (mounted) setState(() => _codeError = error);
        return;
      }
      await AppPrefs.setLastSchoolCode(code);
      if (mounted) setState(() => _resolved = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _changeSchool() {
    setState(() {
      _resolved = false;
      _signInError = null;
      _pendingFactor = null;
      _otpCtrl.clear();
    });
  }

  void _useAnotherAccount() {
    setState(() {
      _pendingFactor = null;
      _signInError = null;
      _otpCtrl.clear();
      _passwordCtrl.clear();
    });
  }

  Future<void> _signIn({bool resendCode = false}) async {
    final submitCode = _pendingFactor != null && !resendCode;
    if (!_emailCtrl.text.contains('@') || _passwordCtrl.text.isEmpty) {
      setState(() => _signInError = context.l10n.enterEmailAndPassword);
      return;
    }
    if (submitCode && _otpCtrl.text.trim().isEmpty) {
      setState(() => _signInError = context.l10n.enterVerificationCode);
      return;
    }
    final notifier = ref.read(authControllerProvider.notifier);
    setState(() {
      _loading = true;
      _signInError = null;
    });
    try {
      final outcome = await notifier.signInWithPassword(
        _emailCtrl.text.trim(),
        _passwordCtrl.text,
        otp: submitCode ? _otpCtrl.text.trim() : null,
      );
      if (outcome == null || !mounted) return;
      if (outcome == AuthController.pendingEmailCode || outcome == AuthController.pendingAuthenticatorCode) {
        setState(() {
          _pendingFactor = outcome;
          _otpCtrl.clear();
        });
      } else {
        setState(() => _signInError = outcome);
      }
      // On success the router redirects to /home automatically.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tenant = ref.watch(authControllerProvider).tenant;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ref.watch(nepaliLanguageEnabledProvider))
                const Align(alignment: Alignment.centerRight, child: LanguagePicker()),
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(18)),
                child: tenant?.logoUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Image.network(ApiConfig.resolveUrl(tenant!.logoUrl!), fit: BoxFit.contain),
                        ),
                      )
                    : const Icon(Icons.bookmark, color: AppColors.navyBase, size: 30),
              ),
              const SizedBox(height: 20),
              Text(l10n.signIn, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(l10n.signInIntro,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.4)),
              const SizedBox(height: 28),

              Text(l10n.schoolCode, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _codeCtrl,
                enabled: !_resolved,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'SUNRISE',
                  prefixIcon: const Icon(Icons.public, size: 20),
                  errorText: _codeError,
                  suffixIcon: _resolved
                      ? const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                      : null,
                ),
              ),
              if (_resolved && tenant != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Expanded(child: Text(tenant.name, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
                      GestureDetector(
                        onTap: _loading ? null : _changeSchool,
                        child: Text(l10n.change, style: const TextStyle(color: AppColors.navyBase, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              if (!_resolved) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _continue,
                    child: _loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(Colors.white)))
                        : Text(l10n.continueButton),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 20),
                Text(l10n.email, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailCtrl,
                  enabled: _pendingFactor == null,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'example@gmail.com', prefixIcon: Icon(Icons.mail_outline, size: 20)),
                ),
                const SizedBox(height: 16),
                Text(l10n.password, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _passwordCtrl,
                  enabled: _pendingFactor == null,
                  obscureText: _obscure,
                  onSubmitted: (_) => _signIn(),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, size: 20),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                if (_pendingFactor != null) ...[
                  const SizedBox(height: 16),
                  Text(l10n.verificationCode, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    _pendingFactor == AuthController.pendingEmailCode
                        ? l10n.emailCodeHint
                        : l10n.authenticatorCodeHint,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _otpCtrl,
                    autofocus: true,
                    keyboardType: _pendingFactor == AuthController.pendingEmailCode ? TextInputType.number : TextInputType.text,
                    onSubmitted: (_) => _signIn(),
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.pin_outlined, size: 20)),
                  ),
                ],
                if (_signInError != null) ...[
                  const SizedBox(height: 10),
                  Text(_signInError!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                ],
                const SizedBox(height: 10),
                if (_pendingFactor == null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _loading ? null : () => context.push('/forgot-password', extra: _emailCtrl.text.trim()),
                      child: Text(l10n.forgotPasswordQuestion),
                    ),
                  )
                else
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      TextButton(onPressed: _loading ? null : _useAnotherAccount, child: Text(l10n.useAnotherAccount)),
                      if (_pendingFactor == AuthController.pendingEmailCode)
                        TextButton(onPressed: _loading ? null : () => _signIn(resendCode: true), child: Text(l10n.resendCode)),
                    ],
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _signIn,
                    child: _loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(Colors.white)))
                        : Text(_pendingFactor == null ? l10n.signIn : l10n.verifyAndSignIn),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
