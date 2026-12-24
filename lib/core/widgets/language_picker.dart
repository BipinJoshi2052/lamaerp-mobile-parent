import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../storage/app_prefs.dart';

/// Each language is written in its own script so it can be found from either one. Callers hide it
/// when nepaliLanguageEnabledProvider is false.
class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DropdownButton<AppLanguage>(
      value: ref.watch(appLanguageProvider),
      underline: const SizedBox.shrink(),
      items: const [
        DropdownMenuItem(value: AppLanguage.english, child: Text('English')),
        DropdownMenuItem(value: AppLanguage.nepali, child: Text('नेपाली')),
      ],
      onChanged: (v) {
        if (v != null) ref.read(savedLanguageProvider.notifier).set(v);
      },
    );
  }
}
