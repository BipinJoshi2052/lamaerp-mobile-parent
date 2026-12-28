import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/phone_cache.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../application/auth_controller.dart';

/// Every "Sign out" button goes through here, so a slip of the finger doesn't sign anyone out.
/// [note] is said before the usual text.
Future<void> confirmSignOut(BuildContext context, WidgetRef ref, {String? note}) async {
  final l10n = context.l10n;
  // Read first: this page may be gone by the time the question is answered.
  final auth = ref.read(authControllerProvider.notifier);
  final sure = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.signOutQuestion),
      content: Text([?note, l10n.signOutBody].join('\n\n')),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.signOut),
        ),
      ],
    ),
  );
  if (sure != true) return;
  await auth.signOut();
  await PhoneCache.clear();
}
