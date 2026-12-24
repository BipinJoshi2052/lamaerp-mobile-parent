import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../l10n/l10n.dart';
import '../application/auth_controller.dart';

/// Requests a reset link by email. The new password itself is chosen on the web portal page that
/// link opens.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  final String? initialEmail;
  const ForgotPasswordScreen({super.key, this.initialEmail});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final _emailCtrl = TextEditingController(text: widget.initialEmail);
  bool _loading = false;
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = context.l10n.enterEmail);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await ref.read(authControllerProvider.notifier).requestPasswordReset(email);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
      if (error == null) _sentTo = email;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sentTo = _sentTo;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.forgotPassword)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: sentTo != null
                ? [
                    Text(l10n.checkYourEmail, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(
                      l10n.resetLinkSent(sentTo),
                      style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.backToSignIn)),
                    ),
                  ]
                : [
                    Text(l10n.forgotPasswordIntro,
                        style: const TextStyle(color: AppColors.textSecondary, height: 1.4)),
                    const SizedBox(height: 20),
                    Text(l10n.email, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      onSubmitted: (_) => _loading ? null : _send(),
                      decoration: InputDecoration(
                        hintText: 'example@gmail.com',
                        prefixIcon: const Icon(Icons.mail_outline, size: 20),
                        errorText: _error,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: LoadingButton(label: l10n.sendResetLink, loading: _loading, onPressed: _send),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}
