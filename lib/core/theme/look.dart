import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../storage/app_prefs.dart';
import '../storage/startup_prefs.dart';
import '../widgets/page_frame.dart';

/// The person's choice of light or dark (Profile > Settings).
final lookProvider = StateNotifierProvider<LookNotifier, LookPref>((ref) => LookNotifier());

class LookNotifier extends StateNotifier<LookPref> {
  LookNotifier() : super(StartupPrefs.look);

  Future<void> set(LookPref look) async {
    state = look;
    await AppPrefs.setLook(look);
  }
}

class LookPicker extends ConsumerWidget {
  const LookPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ChoiceBar<LookPref>(
      options: [
        (LookPref.sameAsPhone, l10n.lookSameAsPhone),
        (LookPref.light, l10n.lookLight),
        (LookPref.dark, l10n.lookDark),
      ],
      value: ref.watch(lookProvider),
      onChanged: ref.read(lookProvider.notifier).set,
    );
  }
}
