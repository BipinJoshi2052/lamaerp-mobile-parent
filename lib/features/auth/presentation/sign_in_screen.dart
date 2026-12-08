import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/storage/app_prefs.dart';
import '../../../core/theme/app_colors.dart';
import '../application/auth_controller.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _codeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String? _codeError;
  String? _emailError;
  String? _serverError;
  bool _loading = false;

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
    super.dispose();
  }

  bool _validate() {
    setState(() {
      _codeError = _codeCtrl.text.trim().isEmpty ? 'Enter your school code.' : null;
      _emailError = !_emailCtrl.text.contains('@') ? 'Enter a valid email address.' : null;
      _serverError = null;
    });
    return _codeError == null && _emailError == null;
  }

  Future<bool> _resolveTenant() async {
    final error = await ref.read(authControllerProvider.notifier).resolveTenant(_codeCtrl.text.trim());
    if (error != null) {
      setState(() => _codeError = error);
      return false;
    }
    await AppPrefs.setLastSchoolCode(_codeCtrl.text.trim());
    return true;
  }

  Future<void> _sendCode() async {
    if (!_validate()) return;
    setState(() => _loading = true);
    try {
      if (!await _resolveTenant()) return;
      final error = await ref.read(authControllerProvider.notifier).requestEmailCode(_emailCtrl.text.trim());
      if (error != null) {
        setState(() => _serverError = error);
        return;
      }
      if (mounted) context.push('/verify-email-code', extra: _emailCtrl.text.trim());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _goToPassword() async {
    setState(() {
      _codeError = _codeCtrl.text.trim().isEmpty ? 'Enter your school code.' : null;
      _serverError = null;
    });
    if (_codeError != null) return;
    setState(() => _loading = true);
    try {
      if (!await _resolveTenant()) return;
      if (mounted) context.push('/sign-in/password');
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
                    ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.network(tenant!.logoUrl!, fit: BoxFit.cover))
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
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'SUNRISE',
                  prefixIcon: const Icon(Icons.public, size: 20),
                  errorText: _codeError,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text('On your admission letter or ID card', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ),
              const SizedBox(height: 20),

              const Text('Email', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'example@gmail.com',
                  prefixIcon: const Icon(Icons.mail_outline, size: 20),
                  errorText: _emailError,
                ),
              ),
              if (_serverError != null) ...[
                const SizedBox(height: 10),
                Text(_serverError!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
              ],
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _sendCode,
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(Colors.white)))
                      : const Text('Send code'),
                ),
              ),
              const SizedBox(height: 18),
              Row(children: const [
                Expanded(child: Divider()),
                Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: TextStyle(color: AppColors.textMuted))),
                Expanded(child: Divider()),
              ]),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _loading ? null : _goToPassword,
                  child: const Text('Sign in with password'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
