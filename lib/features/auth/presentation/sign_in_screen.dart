import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_config.dart';
import '../../../core/storage/app_prefs.dart';
import '../../../core/theme/app_colors.dart';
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
  bool _obscure = true;
  bool _resolved = false;
  bool _loading = false;
  String? _codeError;
  String? _signInError;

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
    super.dispose();
  }

  Future<void> _continue() async {
    final code = _codeCtrl.text.trim();
    setState(() => _codeError = code.isEmpty ? 'Enter your school code.' : null);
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
    });
  }

  Future<void> _signIn() async {
    if (!_emailCtrl.text.contains('@') || _passwordCtrl.text.isEmpty) {
      setState(() => _signInError = 'Enter your email and password.');
      return;
    }
    final notifier = ref.read(authControllerProvider.notifier);
    setState(() {
      _loading = true;
      _signInError = null;
    });
    try {
      final error = await notifier.signInWithPassword(_emailCtrl.text.trim(), _passwordCtrl.text);
      if (error != null && mounted) setState(() => _signInError = error);
      // On success the router redirects to /home automatically.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tenant = ref.watch(authControllerProvider).tenant;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(18)),
                child: tenant?.logoUrl != null
                    ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.network(ApiConfig.resolveUrl(tenant!.logoUrl!), fit: BoxFit.cover))
                    : const Icon(Icons.bookmark, color: AppColors.navyBase, size: 30),
              ),
              const SizedBox(height: 20),
              const Text('Sign in', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Students, parents and teachers use the same app. We show the right screens for you.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.4)),
              const SizedBox(height: 28),

              const Text('School code', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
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
                        child: const Text('Change', style: TextStyle(color: AppColors.navyBase, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                    ],
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('On your admission letter or ID card', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ),

              if (!_resolved) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _continue,
                    child: _loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(Colors.white)))
                        : const Text('Continue'),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 20),
                const Text('Email', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'example@gmail.com', prefixIcon: Icon(Icons.mail_outline, size: 20)),
                ),
                const SizedBox(height: 16),
                const Text('Password', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _passwordCtrl,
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
                if (_signInError != null) ...[
                  const SizedBox(height: 10),
                  Text(_signInError!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                ],
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading ? null : () => context.push('/coming-soon/${Uri.encodeComponent('Forgot password')}'),
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _signIn,
                    child: _loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(Colors.white)))
                        : const Text('Sign in'),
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
